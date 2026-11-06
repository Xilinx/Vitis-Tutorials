%
% Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
% SPDX-License-Identifier: MIT
%
% VFS testbench for the packet-switched filterbank of the AIE-ML Channelizer tutorial:
%   HLS packet_sender (128-bit) -> AIE TDM FIR (64-bit PLIO, packet switched) -> HLS packet_receiver (128-bit)
% All design sources are used unchanged from the Channelizer tutorial.

CHANNELIZER = fullfile(pwd, "../../../../../../AI_Engine_Development/AIE-ML/Design_Tutorials/07-Channelizer-Using-Vitis-Libraries");
DSPLIB_ROOT = getenv("DSPLIB_ROOT");
PART = 'xcve2802-vsvh1760-2MP-e-S';

NCHAN = 4096;       % TDM FIR channels
NTRANSFORMS = 4;    % Samples per channel
TAPS_PER_CHAN = 36;

%% 1. AI Engine graph: DSP Library TDM FIR wrapped in pkt_switch_graph
firbank = vfs.aieGraph(input_file = CHANNELIZER + "/aie/tdm_fir/firbank_app.cpp",...
                       part = PART,...
                       include_paths = {CHANNELIZER + "/aie/tdm_fir",...
                                        DSPLIB_ROOT + "/L2/include/aie",...
                                        DSPLIB_ROOT + "/L1/include/aie",...
                                        DSPLIB_ROOT + "/L1/include/vss/common",...
                                        DSPLIB_ROOT + "/L1/src/aie"});

% All PLIOs are pktstream ports on a 64-bit interface
firbank.getInputSpec()
firbank.getOutputSpec()

% Packet IDs assigned by the AIE compiler
disp(firbank.getPacketIds());

% The x86sim compile also writes them to packet_ids_c.h, which both HLS kernels include
d = dir("vfs_work/firbank_app_*/vfsBuildDir/packet_ids_c.h");
[~, newest] = max([d.datenum]);
packet_ids_dir = d(newest).folder;

%% 2. HLS kernels
packet_sender = vfs.hlsKernel(input_files = CHANNELIZER + "/hls/packet_sender/packet_sender.cpp",...
                              part = PART,...
                              hls_function = "packet_sender_wrapper",...
                              include_paths = {CHANNELIZER + "/hls/packet_sender", packet_ids_dir});

packet_receiver = vfs.hlsKernel(input_files = CHANNELIZER + "/hls/packet_receiver/packet_receiver.cpp",...
                                part = PART,...
                                hls_function = "packet_receiver_wrapper",...
                                include_paths = {CHANNELIZER + "/hls/packet_receiver", packet_ids_dir});

% The sender emits 128-bit AXI4-Stream packets; the receiver takes plain 128-bit words
packet_sender.getOutputSpec()
packet_receiver.getInputSpec()

%% 3. Stimulus: cint16 samples, even samples on stream 0, odd on stream 1,
%     four samples per 128-bit word
rng(1);
scale = sqrt(0.5) * 10^(-15/20) * 2^15;
sig = scale * complex(randn(1, NCHAN*NTRANSFORMS), randn(1, NCHAN*NTRANSFORMS));
sig = complex(max(min(round(real(sig)), 2^15-1), -2^15), max(min(round(imag(sig)), 2^15-1), -2^15));

x = reshape(sig, NCHAN, NTRANSFORMS);       % x(channel, transform)

%% 4. Simulate: sender -> width conversion -> TDM FIR -> width conversion -> receiver
% x86sim runs the 32 TDM FIR kernels concurrently without cycle timing, so if several
% transforms are in flight, a packet of the next transform can overtake one of the current
% transform on a PLIO. The receiver expects all packets of one transform before the next,
% so run one transform at a time. The AIE graph keeps its filter state between run() calls.
sig_o = cell(1, 8);
for t = 1:NTRANSFORMS
    sig_i = cell(1, 2);
    for p = 1:2
        % Reinterpret the cint16 samples as the sender's 128-bit words, 4 samples per word
        sig_i{p} = typecast(varray.cint16(x(p:2:end, t)), "fi(0,128,0)");
    end
    pkt_128 = packet_sender.run(sig_i);

    % In hardware, v++ inserts an AXI4-Stream data width converter at each 128/64-bit
    % boundary. In VFS, convert_axis_width models it, including TKEEP and TLAST.
    pkt_64 = cell(size(pkt_128));
    for p = 1:numel(pkt_128)
        pkt_64{p} = varray.convert_axis_width(pkt_128{p}, 64);
    end
    fir_64 = firbank.run(pkt_64);

    % The receiver input is a plain 128-bit stream, so pass only the TDATA words
    recv_in = cell(size(fir_64));
    for p = 1:numel(fir_64)
        fir_128 = varray.convert_axis_width(fir_64{p}, 128);
        recv_in{p} = fir_128.axis.tdata(1:fir_128.num_beats);
    end
    out = packet_receiver.run(recv_in);
    for n = 1:8
        sig_o{n} = [sig_o{n}, typecast(out{n}.bytes(:).', 'int32')];
    end
end

%% 5. Compare against a per-channel FIR reference
txt = string(fileread(CHANNELIZER + "/aie/tdm_fir/firbank_init_taps.h"));
taps = double(split(extractBetween(txt, "{", "}"), ",")).';
taps = reshape(taps, NCHAN, TAPS_PER_CHAN);                        % taps(channel, tap)

ref = zeros(NCHAN, NTRANSFORMS);
for c = 1:NCHAN
    ref(c, :) = filter(taps(c, :), 1, x(c, :));
end
ref = round(real(ref) / 2^15) + 1i*round(imag(ref) / 2^15);

% Receiver output port n carries channels n, n+8, n+16, ... as two cint32 samples per word
max_err = 0;
for n = 1:8
    w = double(sig_o{n});
    out = reshape(complex(w(1:2:end), w(2:2:end)), [], NTRANSFORMS);
    d = out - ref(n:8:end, :);
    err = max(abs([real(d(:)); imag(d(:))]));
    fprintf("Receiver port %d: max error %g\n", n-1, err);
    max_err = max(max_err, err);
end

assert(max_err == 0)

disp('Test Passed')
