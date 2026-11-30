#!/bin/bash
#
# Copyright (C) 2025-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#
# Author: Mark Rollins

export XILINX_XRT=/usr
export XCL_EMULATION_MODE=hw_emu

echo "Current contents of /media:"
ls /media/*

# zocl binds after the DRM render node appears; opening the device earlier fails.
for i in $(seq 1 60); do
	ls /dev/dri/renderD* 2>/dev/null && break
	sleep 1
done
if ! ls /dev/dri/renderD* 2>/dev/null; then
	echo "ERROR: DRM device not ready after 60s"
	exit 1
fi
sleep 10

./host.exe device8.xclbin
return_code=$?

if [ $return_code -ne 0 ]; then
	echo "ERROR: Embedded host run failed, RC=$return_code"
fi
echo "INFO: Embedded host run completed."