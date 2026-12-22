#/*
#Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT
#*/

# Board-specific settings for the common DFX tutorial (BOARD=vck190).
BOARD_NAME       = vck190
BOARD_PART_NAME  = vck190
# Prebuilt EDF boot components (soc-prebuilt-firmware) folder for this board
EDF_BOOT_BOARD   = vck190-versal
# AI Engine example from the Vitis installation used in step 3
AIE_SAMPLE       = aie_system_examples/aie_sys_design
AIE_MAKEFILE     = makefile_aie
AIE_RUN_SCRIPT   = run_aie.sh
AIE_EXE          = aie_adder
AIE_XCLBIN       = krnl_adder.xclbin
