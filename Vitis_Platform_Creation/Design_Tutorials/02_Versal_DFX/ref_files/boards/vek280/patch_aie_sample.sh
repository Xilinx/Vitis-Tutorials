#!/bin/sh
#/*
#Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT
#*/
# The AIE-ML sample host code allocates buffers without a bank group.  Query the
# group id of the PL kernel and use it for the buffer objects.
# Usage: patch_aie_sample.sh <sample-dir>
H=$1/src/host.cpp
sed -i 's|auto xclbin_uuid = device.load_xclbin(xclbinFilename);|auto xclbin_uuid = device.load_xclbin(xclbinFilename);\n    auto kernel = xrt::kernel(device, xclbin_uuid, "mm2s_8_128");\n    auto bank_grp_arg0 = kernel.group_id(0);|' $H
for b in pl_bramA_size_in_bytes pl_bramB_size_in_bytes pl_bramC1_size_in_bytes pl_bramC2_size_in_bytes; do
  sed -i "s|xrt::bo(device, $b, 0, 0)|xrt::bo(device, $b, bank_grp_arg0)|g" $H
done
sed -i 's|int host_ref_32b\[OUTPUT_SIZEC\];|int host_ref_32b[OUTPUT_SIZEC] = {0};|; s|int host_ref_16b\[OUTPUT_SIZEC\];|int host_ref_16b[OUTPUT_SIZEC] = {0};|' $H
