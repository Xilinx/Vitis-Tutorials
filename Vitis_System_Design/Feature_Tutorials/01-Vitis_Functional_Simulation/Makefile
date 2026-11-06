#
# Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#

EXAMPLES := varray \
	aie/GraphMultiplyByComplex aie/bfloat16 aie/FIRasyncRTP aie/firComplex aie/multiplyWithPreproc aie/gmio \
	hls/SumOfFour hls/array_pointer_data_type hls/arrayOfHlsStreams hls/kernel_invert hls/complexArguments \
	hls/apfixArgument hls/apintArguments hls/floatArguments hls/axisFrameSum hls/axisSideChannels \
	aie_hls/64kifft aie_hls/channelizerPacketSwitching

.PHONY: run_python run_matlab clean

run_python:
	@for ex in $(EXAMPLES); do \
		echo "=== $$ex (Python)"; \
		(cd $$ex/python && MPLBACKEND=Agg python3 test.py) || exit 1; \
	done

run_matlab:
	@for ex in $(EXAMPLES); do \
		echo "=== $$ex (MATLAB)"; \
		(cd $$ex/matlab && matlab -batch test) || exit 1; \
	done

clean:
	find . -type d -name "vfs_work" -exec rm -rf {} +
	find . -type d -name ".Xil" -exec rm -rf {} +
	find . -type d -name "__pycache__" -exec rm -rf {} +
	find . -name "AIECompiler.log" -delete
	find . -name "run_example.log" -delete
