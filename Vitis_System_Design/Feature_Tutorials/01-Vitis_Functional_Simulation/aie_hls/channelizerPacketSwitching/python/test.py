#
# Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#
# VFS testbench for the packet-switched filterbank of the AIE-ML Channelizer tutorial:
#   HLS packet_sender (128-bit) -> AIE TDM FIR (64-bit PLIO, packet switched) -> HLS packet_receiver (128-bit)
# All design sources are used unchanged from the Channelizer tutorial.

import os
import glob
import vfs
import varray as va
import numpy as np
from scipy.signal import lfilter

CHANNELIZER = os.path.abspath("../../../../../../AI_Engine_Development/AIE-ML/Design_Tutorials/"
                              "07-Channelizer-Using-Vitis-Libraries")
DSPLIB_ROOT = os.environ["DSPLIB_ROOT"]
PART = "xcve2802-vsvh1760-2MP-e-S"

NCHAN = 4096        # TDM FIR channels
NTRANSFORMS = 4     # Samples per channel
TAPS_PER_CHAN = 36

#####################################################################
# 1. AI Engine graph: DSP Library TDM FIR wrapped in pkt_switch_graph
#####################################################################
firbank = vfs.aieGraph(input_file = CHANNELIZER + "/aie/tdm_fir/firbank_app.cpp",
                       part = PART,
                       include_paths = [CHANNELIZER + "/aie/tdm_fir",
                                        DSPLIB_ROOT + "/L2/include/aie",
                                        DSPLIB_ROOT + "/L1/include/aie",
                                        DSPLIB_ROOT + "/L1/include/vss/common",
                                        DSPLIB_ROOT + "/L1/src/aie"])

# All PLIOs are pktstream ports on a 64-bit interface
print(firbank.getInputSpec())
print(firbank.getOutputSpec())

# Packet IDs assigned by the AIE compiler
print(firbank.getPacketIds())

# The x86sim compile also writes them to packet_ids_c.h, which both HLS kernels include
packet_ids_dir = max(glob.glob("vfs_work/firbank_app_*/vfsBuildDir"), key = os.path.getmtime)

#####################################################################
# 2. HLS kernels
#####################################################################
packet_sender = vfs.hlsKernel(input_files = CHANNELIZER + "/hls/packet_sender/packet_sender.cpp",
                              part = PART,
                              hls_function = "packet_sender_wrapper",
                              include_paths = [CHANNELIZER + "/hls/packet_sender", packet_ids_dir])

packet_receiver = vfs.hlsKernel(input_files = CHANNELIZER + "/hls/packet_receiver/packet_receiver.cpp",
                                part = PART,
                                hls_function = "packet_receiver_wrapper",
                                include_paths = [CHANNELIZER + "/hls/packet_receiver", packet_ids_dir])

# The sender emits 128-bit AXI4-Stream packets; the receiver takes plain 128-bit words
print(packet_sender.getOutputSpec())
print(packet_receiver.getInputSpec())

#####################################################################
# 3. Stimulus: cint16 samples, even samples on stream 0, odd on stream 1,
#    four samples per 128-bit word
#####################################################################
rng = np.random.default_rng(1)
scale = np.sqrt(0.5) * 10**(-15/20) * 2**15
sig = scale * (rng.standard_normal(NCHAN*NTRANSFORMS) + 1j*rng.standard_normal(NCHAN*NTRANSFORMS))
sig = np.clip(np.round(sig.real), -2**15, 2**15-1) + 1j*np.clip(np.round(sig.imag), -2**15, 2**15-1)

x = sig.reshape(NTRANSFORMS, NCHAN)

#####################################################################
# 4. Simulate: sender -> width conversion -> TDM FIR -> width conversion -> receiver
#####################################################################
# x86sim runs the 32 TDM FIR kernels concurrently without cycle timing, so if several
# transforms are in flight, a packet of the next transform can overtake one of the current
# transform on a PLIO. The receiver expects all packets of one transform before the next,
# so run one transform at a time. The AIE graph keeps its filter state between run() calls.
sig_o = [[] for _ in range(8)]
for t in range(NTRANSFORMS):
    # Reinterpret the cint16 samples as the sender's 128-bit words, 4 samples per word
    sig_i = [va.array(x[t, p::2], va.cint16).view(va.fi(0, 128, 0)) for p in range(2)]
    pkt_128 = packet_sender.run(sig_i)

    # In hardware, v++ inserts an AXI4-Stream data width converter at each 128/64-bit
    # boundary. In VFS, convert_axis_width models it, including TKEEP and TLAST.
    pkt_64 = [va.convert_axis_width(a, 64) for a in pkt_128]
    fir_64 = firbank.run(pkt_64)
    fir_128 = [va.convert_axis_width(a, 128) for a in fir_64]

    # The receiver input is a plain 128-bit stream, so pass only the TDATA words
    recv_in = [a.axis.tdata[:] for a in fir_128]
    for n, out in enumerate(packet_receiver.run(recv_in)):
        sig_o[n].append(np.frombuffer(out.bytes, np.int32))

#####################################################################
# 5. Compare against a per-channel FIR reference
#####################################################################
with open(CHANNELIZER + "/aie/tdm_fir/firbank_init_taps.h") as f:
    taps = np.array(f.read().split("{")[1].split("}")[0].split(","), dtype = np.float64)
taps = taps.reshape(TAPS_PER_CHAN, NCHAN).T

ref = np.array([lfilter(taps[c], 1, x[:, c]) for c in range(NCHAN)]).T / 2**15
ref = np.round(ref.real) + 1j*np.round(ref.imag)

# Receiver output port n carries channels n, n+8, n+16, ... as two cint32 samples per word
max_err = 0
for n in range(8):
    w = np.concatenate(sig_o[n])
    out = (w[0::2] + 1j*w[1::2]).reshape(NTRANSFORMS, -1)
    err = np.max(np.abs(np.concatenate([(out - ref[:, n::8]).real.ravel(), (out - ref[:, n::8]).imag.ravel()])))
    print(f"Receiver port {n}: max error {err}")
    max_err = max(max_err, err)

assert(max_err == 0)

print('Test Passed')
