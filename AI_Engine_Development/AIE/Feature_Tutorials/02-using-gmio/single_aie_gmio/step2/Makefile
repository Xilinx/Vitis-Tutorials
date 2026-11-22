
#Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT

TARGET   = hw
ARCH = aie

ifeq ($(ARCH), aie)
	PLATFORM ?= ${XILINX_VITIS}/base_platforms/vck190_base/vck190_base.xpfm
else ifeq ($(ARCH), aie-ml)
	PLATFORM ?= ${XILINX_VITIS}/base_platforms/vek280_base/vek280_base.xpfm
else
$(error ARCH is not supported)
endif

MODE	 = linux

GRAPH    = aie/graph.cpp
LIBADF  = libadf.a
AIE_CMPL_CMD = v++ -c --mode aie --platform=${PLATFORM} --include="./aie" --work_dir=./Work ${GRAPH} 2>&1 | tee log.txt
AIE_SIM_CMD = aiesimulator --pkg-dir=./Work --dump-vcd foo

##########################################################################################################################################################
### DO NOT MODIFY BELOW THIS LINE UNLESS NECESSARY
################################################################################################################################################

LDCLFLAGS=

.PHONY: aie aiesim clean

aie: ${LIBADF}
${LIBADF}: aie/*
	${AIE_CMPL_CMD}

aiesim: ${LIBADF}
	${AIE_SIM_CMD}

clean:
	rm -rf _x v++_* ${XOS} ${OS} ${LIBADF} *.o.* *.o *.xpe *.xo.* \
	       *.xclbin* *.xsa *.log *.jou xnwOut Work Map_Report.csv \
	       ilpProblem* sol.db drivers .Xil aiesimu* x86simu*
