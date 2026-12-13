#!/bin/bash

#/*
#Copyright (C) 2023-2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT
#*/

export LD_LIBRARY_PATH=/mnt:/tmp:$LD_LIBRARY_PATH
export XCL_EMULATION_MODE=hw_emu
export XILINX_VITIS=/mnt
export PATH=$PATH:/sbin
export XILINX_XRT=/usr

# The EDF boot image carries the zocl device-tree node, so zocl probes during
# boot and registers the DRM render node. Under emulation that probe takes a
# noticeable amount of wall-clock time, so wait for the node before starting
# the application; otherwise XRT reports "No such device with index '0'".
echo "INFO: Waiting for the zocl DRM device to be ready"
for i in $(seq 1 60); do
    ls /dev/dri/by-path/platform*zyxclmm_drm-render >/dev/null 2>&1 && break
    sleep 1
done
if ! ls /dev/dri/by-path/platform*zyxclmm_drm-render >/dev/null 2>&1; then
    echo "ERROR: DRM device not ready after 60s"
    exit 1
fi

./simple_vadd -x krnl_vadd.xclbin -d 0
return_code=$?
if [ $return_code -ne 0 ]; then
    echo "ERROR: host run failed, RC=$return_code"
fi
echo "INFO: host run completed."
