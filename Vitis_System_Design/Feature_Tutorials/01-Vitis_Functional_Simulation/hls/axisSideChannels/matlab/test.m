%
% Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
% SPDX-License-Identifier: MIT
%

%% Part 1: AXI4-Stream with side channels (TUSER, TID, TDEST, TLAST)
router = vfs.hlsKernel(input_files = "../src/kernels.cpp",...
                       part = 'xcvc1902-vsva2197-2MP-e-S',...
                       hls_function = "axis_router");
router.getInputSpec()

% Side-channel widths must match hls::axis<ap_int<32>, 8, 5, 6>
din = varray.int32(int32(1:8),...
                   axis = varray.axis_config(tuser_width = 8, tid_width = 5, tdest_width = 6));
din.axis.tdest(:) = [0 1 1 0 1 0 0 1];
din.axis.tid(:)   = [3 3 7 7 3 3 7 7];
din.axis.tuser(:) = [10 20 30 40 50 60 70 80];
din.axis.tlast(8) = true;
disp(din.axis);

[out0, out1] = router.run(din);

% Beats with TDEST[0]==0 go to out0, the rest to out1; TUSER is incremented
assert(isequal(int32(out0(:)), int32([1; 4; 6; 7])))
assert(isequal(int32(out1(:)), int32([2; 3; 5; 8])))
assert(isequal(double(out0.axis.tid(:)), [3; 7; 3; 7]))
assert(isequal(double(out1.axis.tid(:)), [3; 7; 3; 7]))
assert(isequal(double(out0.axis.tuser(:)), [11; 41; 61; 71]))
assert(isequal(double(out1.axis.tuser(:)), [21; 31; 51; 81]))
assert(logical(out1.axis.tlast(end)))

%% Part 2: Customized AXI4-Stream (TDATA + TLAST only) with
%          two int32 elements packed in every 64-bit beat
swap = vfs.hlsKernel(input_files = "../src/kernels.cpp",...
                     part = 'xcvc1902-vsva2197-2MP-e-S',...
                     hls_function = "swap_pairs");
swap.getInputSpec()

% Only TDATA and TLAST are enabled, matching the customized port
pairs = varray.int32(int32(1:8),...
                     axis = varray.axis_config(tdata_width = 64, enable_tkeep = false, enable_tstrb = false));
fprintf('Elements per beat: %d  Beats: %d\n', pairs.elements_per_beat, pairs.num_beats);
pairs.axis.tlast(end) = true;
disp(pairs.axis.tdata);

swapped = swap.run(pairs);

% Reinterpret each 64-bit beat as two int32 values to check the swap
words = typecast(uint64(swapped(:)).', 'int32');
assert(isequal(words(:), int32([2; 1; 4; 3; 6; 5; 8; 7])))
assert(isequal(logical(swapped.axis.tlast(:)), [false; false; false; true]))

disp('Test Passed')
