#!/bin/bash
#Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT

echo ""
date
echo ""
SECONDS=0

export XILINX_XRT=/usr

# Wait for ZOCL DRM device readiness
for i in $(seq 1 60); do
    ls /dev/dri/renderD* 2>/dev/null && break
    sleep 1
done
if ! ls /dev/dri/renderD* >/dev/null 2>&1; then
    echo "ERROR: DRM device not ready after 60s"
    exit 1
fi

# Executing the elf...
./lenet_aie_xrt.elf a.xclbin

return_code=$?

if [ $return_code -ne 0 ]; then
        echo "ERROR: Embedded host run failed, RC=$return_code"
else
        echo "INFO: TEST PASSED, RC=0"
fi

duration=$SECONDS

echo ""
echo "$(($duration / 60)) minutes and $(($duration % 60)) seconds elapsed."
echo ""
date
echo ""
echo "INFO: Embedded host run completed."
echo ""

exit $return_code
