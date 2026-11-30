#
# Copyright (C) 2024-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#

TCL_SOURCE := create_initial_platform.tcl
XSA := custom_pfm_vck190/custom_platform_vck190.xsa

.PHONY: all xsa

all:	xsa

xsa:	$(XSA)

$(XSA):	$(TCL_SOURCE)
	vivado -mode batch -notrace -source $(TCL_SOURCE)
	@echo "------------------------------------------------------------"
	@echo " Created $(XSA)"
	@echo "------------------------------------------------------------"

clean:
	/bin/rm -rf vivado* build .Xil *dynamic* *.log *.xpe .crash* custom_pfm_vck190 base_pfm_vck190
	/bin/rm -rf pspmc.hwdef vivado.* .crash* workspace

cleanall:	clean

