#/*
#Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT
#*/

# Board-specific Vivado settings for the DFX platform (BOARD=vck190).
set BOARD_PART_FILTER   "vck190"
set BOARD_PART_NAME     "xilinx.com:vck190:part0:*"
set DEVICE_PART         "xcvc1902-vsva2197-2MP-e-S"
# CED template options of the Versal DFX extensible platform
set DFX_CED_OPTIONS     { Clock_Options.VALUE {clk_out1 625 0 true clk_out2 100.000 1 false} Include_AIE.VALUE true IRQS.VALUE 32 }
# CED template used for the hardware emulation XSA
set EMU_CED_TEMPLATE    "xilinx.com:design:base_ext_platform:1.0"
