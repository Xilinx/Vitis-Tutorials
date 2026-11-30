#!/bin/bash
# Copyright (C) 2024-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#
# Author: Gabe Dominguez
set -e
unset LD_LIBRARY_PATH
source ${YOCTO_ARTIFACTS}/amd-cortexa72-common_meta-edf-app-sdk/sdk/environment-setup-cortexa72-cortexa53-amd-linux
echo "sourced"
wic cp --sector-size=512 ${SD_CARD}/BOOT.bin                          ./${EDF_COMBINED}/${WIC_BOOT_PARTITION}
echo "copied boot.bin into partition 1 (EFI)"
wic cp --sector-size=512 embedded_exec.sh                             ./${EDF_COMBINED}/${WIC_PARTITION}
echo "copied embedded_exec.sh"
wic cp --sector-size=512 ${PS_EXE}                                    ./${EDF_COMBINED}/${WIC_PARTITION}
echo "copied host.exe"
wic cp --sector-size=512 ${SD_CARD}/${XCLBIN}                         ./${EDF_COMBINED}/${WIC_PARTITION}
echo "copied xclbin"
for f in ${STIMULUS_IO}; do
	wic cp --sector-size=512 ${f}                                      ./${EDF_COMBINED}/${WIC_PARTITION}
	echo "copied $(basename ${f})"
done
