#!/bin/bash
#
# Copyright Advanced Micro Devices, Inc.
# SPDX-License-Identifier: MIT

export XILINX_XRT=/usr

# Wait for the ZOCL DRM device before starting the application
for i in $(seq 1 60); do
    ls /dev/dri/renderD* >/dev/null 2>&1 && break
    sleep 1
done
if ! ls /dev/dri/renderD* >/dev/null 2>&1; then
    echo "ERROR: DRM device not ready after 60s"
    exit 1
fi

./host.exe a.xclbin
