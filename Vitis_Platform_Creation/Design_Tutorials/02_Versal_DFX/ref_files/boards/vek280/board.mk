#/*
#Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT
#*/

# Board-specific settings for the common DFX tutorial (BOARD=vek280).
BOARD_NAME       = vek280
BOARD_PART_NAME  = vek280
# Prebuilt EDF boot components (soc-prebuilt-firmware) folder for this board
EDF_BOOT_BOARD   = vek280-versal
# AI Engine example from the Vitis installation used in step 3
AIE_SAMPLE       = aie_system_examples/aie-ml_sys_design
AIE_MAKEFILE     = makefile_aieml
AIE_RUN_SCRIPT   = run_aieml.sh
AIE_EXE          = aieml_system
AIE_XCLBIN       = krnl_aieml.xclbin
