#/*
#Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT
#*/

# Board-specific Vivado settings for the DFX platform (BOARD=vek280).
set BOARD_PART_FILTER   "vek280"
set BOARD_PART_NAME     "xilinx.com:vek280:part0:*"
set DEVICE_PART         "xcve2802-vsvh1760-2MP-e-S"
# CED template options of the Versal DFX extensible platform
set DFX_CED_OPTIONS     { Clock_Options.VALUE {clk_out1 625.000 0 true clk_out2 250.000 1 false} Include_AIE.VALUE true Include_DDR.VALUE true IRQS.VALUE 63 Include_LPDDR.VALUE true }
# CED template used for the hardware emulation XSA
set EMU_CED_TEMPLATE    "xilinx.com:design:base_ext_platform:1.0"
