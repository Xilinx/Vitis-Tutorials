#!/bin/bash
#
# Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#
# Author: Faisal El-Shabani
unset LD_LIBRARY_PATH
source ${YOCTO_ARTIFACTS}/amd-cortexa78-mali-common_meta-edf-app-sdk/sdk/environment-setup-cortexa72-cortexa53-amd-linux
echo "sourced"
wic cp --sector-size=${WIC_SECTORSZ} ${EMBD_EXC}                                 ./${EDF_COMBINED}/${WIC_PARTITION}
echo "copied embedded_exec.sh"                                 
wic cp --sector-size=${WIC_SECTORSZ} ${APP_EXE}                                  ./${EDF_COMBINED}/${WIC_PARTITION}
echo "copied host.exe"                                                
wic cp --sector-size=${WIC_SECTORSZ} ${BUILD_DIR}/${XCLBIN}                      ./${EDF_COMBINED}/${WIC_PARTITION}
echo "copied xclbin"                                                  
wic cp --sector-size=${WIC_SECTORSZ} ${SD_CARD}/${DUT}.dtbo                      ./${EDF_COMBINED}/${WIC_PARTITION}
echo "copied dtbo"
wic cp --sector-size=${WIC_SECTORSZ} ${SD_CARD}/${DUT}.pdi                       ./${EDF_COMBINED}/${WIC_PARTITION}
echo "copied pdi"
wic cp --sector-size=${WIC_SECTORSZ} ${DATA_DIR}/sig_i.txt                       ./${EDF_COMBINED}/${WIC_PARTITION}
wic cp --sector-size=${WIC_SECTORSZ} ${DATA_DIR}/sig_o.txt                       ./${EDF_COMBINED}/${WIC_PARTITION}
echo "copied Stimulus IO files"

