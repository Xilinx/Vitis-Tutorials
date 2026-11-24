#Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT

# =======================================================
# Set Vitis and Yocto/EDF Artifacts
# =======================================================
export XILINX_VITIS=<YOUR-2026.2-VITIS-DIRECTORY>/2026.2
export YOCTO_ARTIFACTS=<YOUR-YOCTO-ARTIFACTS-DIRECTORY>

# ====================================================
# Source Vitis
# ====================================================
source $XILINX_VITIS/settings64.sh

# ====================================================
# Source EDF SDK environment (sets SDKTARGETSYSROOT, CXX, etc.)
# ====================================================
source $YOCTO_ARTIFACTS/amd-cortexa72-common_meta-edf-app-sdk/sdk/environment-setup-cortexa72-cortexa53-amd-linux

# =========================================================
# Platform Selection
# =========================================================
export PLATFORM=${XILINX_VITIS}/base_platforms/vck190_base/vck190_base.xpfm

# ========================================================
# Set DSP Library for Vitis
# ========================================================
export DSPLIB_VITIS=<Path to Vitis Libs - Directory>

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
echo ""
echo "DSPLIBS"
echo "$DSPLIB_VITIS"
echo ""
