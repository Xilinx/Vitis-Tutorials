#!/bin/bash

#/*
#Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT
#*/

# Runs both reconfigurable modules (RMs) on the board, one after the other.
# Each application loads its own partial xclbin, so the second application
# swaps the reconfigurable partition while the static design keeps running.
# @AIE_EXE@ and @AIE_XCLBIN@ are filled in by "make dfx_package".

export LD_LIBRARY_PATH=/mnt:/tmp:$LD_LIBRARY_PATH
export XILINX_VITIS=/mnt
export PATH=$PATH:/sbin
export XILINX_XRT=/usr

echo "INFO: Waiting for the zocl DRM device to be ready"
for i in $(seq 1 60); do
    ls /dev/dri/by-path/platform*zyxclmm_drm-render >/dev/null 2>&1 && break
    sleep 1
done

echo "INFO: RM1 - load krnl_vadd.xclbin and run vadd"
./simple_vadd -x krnl_vadd.xclbin -d 0 || { echo "ERROR: RM1 (vadd) failed"; exit 1; }

echo "INFO: RM2 - swap the partition with @AIE_XCLBIN@ and run the AI Engine example"
./@AIE_EXE@ @AIE_XCLBIN@ || { echo "ERROR: RM2 (AI Engine) failed"; exit 1; }

echo "INFO: Both reconfigurable modules ran successfully"
