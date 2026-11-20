#!/bin/bash

#Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT

# =======================================================
# Set Platform, Vitis and Yocto EDF Artifacts
# =======================================================
export PLATFORM_REPO_PATHS=<YOUR-2026.2-PLATFORM-DIRECTORY>
export XILINX_VITIS=<YOUR-2026.2-VITIS-DIRECTORY>/2026.2
export YOCTO_ARTIFACTS=<YOUR-YOCTO-EDF-ARTIFACTS-DIRECTORY>

# ====================================================
# Source Vitis
# ====================================================
source $XILINX_VITIS/settings64.sh

# =========================================================
# Platform Selection...
# =========================================================
tgt_plat=vek280_base
export PLATFORM=$PLATFORM_REPO_PATHS/$tgt_plat/$tgt_plat.xpfm

# ==========================================================
# Validating Tool Installation
# ==========================================================
echo ""
echo "Aiecompiler:"
which aiecompiler
echo ""
echo "Vivado:"
which vivado
echo ""
echo "Vitis:"
which vitis
echo ""
echo "Vitis HLS:"
which vitis_hls
echo ""
