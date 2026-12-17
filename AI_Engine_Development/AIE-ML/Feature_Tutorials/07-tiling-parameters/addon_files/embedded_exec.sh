#!/bin/bash
#
#Copyright (C) 2025-2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT
#

export XILINX_XRT=/usr

if [ "$XCL_EMULATION_MODE" != "hw_emu" ]; then
  export XILINX_VAIML_PARTITION=/lib/firmware/amd/1rp
fi

TIMEOUT=120
DRM_DEV=/dev/dri/renderD128
echo "Waiting for DRM device $DRM_DEV ..."
elapsed=0
while [ ! -e "$DRM_DEV" ]; do
  sleep 1
  elapsed=$((elapsed + 1))
  if [ $elapsed -ge $TIMEOUT ]; then
    echo "ERROR: $DRM_DEV did not appear within ${TIMEOUT}s"
    exit 1
  fi
done
echo "DRM device ready after ${elapsed}s"

./host.exe a.xclbin 2
exit_code=$?
if [ $exit_code -ne 0 ]; then
  echo "ERROR: host.exe exited with code $exit_code"
fi
exit $exit_code
