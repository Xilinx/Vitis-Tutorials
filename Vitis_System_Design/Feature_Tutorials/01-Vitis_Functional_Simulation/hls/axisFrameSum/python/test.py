#
# Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#

import vfs
import varray as va
import numpy as np

myHlsKernel = vfs.hlsKernel(input_files = "../src/kernels.cpp",
                            part = "xcvc1902-vsva2197-2MP-e-S",
                            hls_function = "frame_sum")

# The AxisConfig column shows the AXI4-Stream configuration each port expects
print(myHlsKernel.getInputSpec())
print(myHlsKernel.getOutputSpec())

# An axis varray carries TLAST/TKEEP/TSTRB alongside the data.
# Three frames: [1 2 3], [4 5 6 7], [8]
din = va.array(np.arange(1, 9), va.uint32, axis = va.axis_config())
din.axis.tlast[2] = True
din.axis.tlast[6] = True
din.axis.tlast[7] = True
print(din.axis)

dout = myHlsKernel.run(din)
print(dout.axis)

# The running sum restarts at every frame and TLAST is preserved
assert(np.all(np.asarray(dout) == [1, 3, 6, 4, 9, 15, 22, 8]))
assert(np.all(np.asarray(dout.axis.tlast) == np.asarray(din.axis.tlast)))

print('Test Passed')
