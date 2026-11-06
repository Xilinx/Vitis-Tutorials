#
# Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#

import vfs
import varray as va
import numpy as np

#####################################################################
# Part 1: AXI4-Stream with side channels (TUSER, TID, TDEST, TLAST)
#####################################################################
router = vfs.hlsKernel(input_files = "../src/kernels.cpp",
                       part = "xcvc1902-vsva2197-2MP-e-S",
                       hls_function = "axis_router")
print(router.getInputSpec())

# Side-channel widths must match hls::axis<ap_int<32>, 8, 5, 6>
din = va.array(np.arange(1, 9), va.int32,
               axis = va.axis_config(tuser_width = 8, tid_width = 5, tdest_width = 6))
din.axis.tdest[:] = [0, 1, 1, 0, 1, 0, 0, 1]
din.axis.tid[:]   = [3, 3, 7, 7, 3, 3, 7, 7]
din.axis.tuser[:] = [10, 20, 30, 40, 50, 60, 70, 80]
din.axis.tlast[7] = True
print(din.axis)

out0, out1 = router.run(din)

# Beats with TDEST[0]==0 go to out0, the rest to out1; TUSER is incremented
assert(np.all(np.asarray(out0) == [1, 4, 6, 7]))
assert(np.all(np.asarray(out1) == [2, 3, 5, 8]))
assert(np.all(np.asarray(out0.axis.tid) == [3, 7, 3, 7]))
assert(np.all(np.asarray(out1.axis.tid) == [3, 7, 3, 7]))
assert(np.all(np.asarray(out0.axis.tuser) == [11, 41, 61, 71]))
assert(np.all(np.asarray(out1.axis.tuser) == [21, 31, 51, 81]))
assert(np.asarray(out1.axis.tlast)[-1])

#####################################################################
# Part 2: Customized AXI4-Stream (TDATA + TLAST only) with
#         two int32 elements packed in every 64-bit beat
#####################################################################
swap = vfs.hlsKernel(input_files = "../src/kernels.cpp",
                     part = "xcvc1902-vsva2197-2MP-e-S",
                     hls_function = "swap_pairs")
print(swap.getInputSpec())

# Only TDATA and TLAST are enabled, matching the customized port
pairs = va.array(np.arange(1, 9), va.int32,
                 axis = va.axis_config(tdata_width = 64, enable_tkeep = False, enable_tstrb = False))
print('Elements per beat:', pairs.elements_per_beat, ' Beats:', pairs.num_beats)
pairs.axis.tlast[-1] = True
print(pairs.axis.tdata)

swapped = swap.run(pairs)

# Reinterpret each 64-bit beat as two int32 values to check the swap
words = np.array([int(v) for v in np.asarray(swapped)], np.uint64).view(np.int32)
assert(np.all(words == [2, 1, 4, 3, 6, 5, 8, 7]))
assert(np.all(np.asarray(swapped.axis.tlast) == [False, False, False, True]))

print('Test Passed')
