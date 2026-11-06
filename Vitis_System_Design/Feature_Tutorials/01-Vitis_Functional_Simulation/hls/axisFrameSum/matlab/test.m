%
% Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
% SPDX-License-Identifier: MIT
%

%%
myHlsKernel = vfs.hlsKernel(input_files = "../src/kernels.cpp",...
                            part = 'xcvc1902-vsva2197-2MP-e-S',...
                            hls_function = "frame_sum");

% The AxisConfig column shows the AXI4-Stream configuration each port expects
myHlsKernel.getInputSpec()
myHlsKernel.getOutputSpec()

% An axis varray carries TLAST/TKEEP/TSTRB alongside the data.
% Three frames: [1 2 3], [4 5 6 7], [8]
din = varray.uint32(uint32(1:8), axis = varray.axis_config());
din.axis.tlast(3) = true;
din.axis.tlast(7) = true;
din.axis.tlast(8) = true;
disp(din.axis);

dout = myHlsKernel.run(din);
disp(dout.axis);

% The running sum restarts at every frame and TLAST is preserved
assert(isequal(uint32(dout(:)), uint32([1; 3; 6; 4; 9; 15; 22; 8])))
assert(isequal(logical(dout.axis.tlast(:)), logical(din.axis.tlast(:))))

disp('Test Passed')
