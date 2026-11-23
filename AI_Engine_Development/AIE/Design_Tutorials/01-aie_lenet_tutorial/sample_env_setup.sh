#!/bin/bash

#Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT

# =======================================================
# Set Vitis and EDF Yocto Artifacts
# =======================================================
export XILINX_VITIS=<YOUR-2026.2-VITIS-DIRECTORY>/2026.2
export YOCTO_ARTIFACTS=<YOUR-YOCTO-ARTIFACTS-DIRECTORY>

# ====================================================
# Source Vitis
# ====================================================
source $XILINX_VITIS/settings64.sh

# =========================================================
# Platform Selection...
# =========================================================
export PLATFORM=$XILINX_VITIS/base_platforms/vck190_base/vck190_base.xpfm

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
