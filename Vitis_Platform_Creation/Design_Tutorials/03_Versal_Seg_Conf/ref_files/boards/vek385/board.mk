#/*
#Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT
#*/

# Board-specific settings of the segmented configuration tutorial (BOARD=vek385).

# Prebuilt EDF boot components (soc-prebuilt-firmware) folder of the board
EDF_BOOT_BOARD  = vek385-versal_2ve_2vm

# EDF Yocto artifacts (folders inside YOCTO_ARTIFACTS)
EDF_SDK         = amd-cortexa78-mali-common_meta-edf-app-sdk
EDF_DISK        = amd-cortexa78-mali-common_edf-platform-disk-image
EDF_QEMU        = amd-cortexa78-mali-common_vek385revb_qemu_prebuilt
WIC_FILE        = edf-platform-disk-image-amd-cortexa78-mali-common.rootfs.wic.ufs
WIC_SECTOR_SIZE = 4096
# Image written to the SD card of the board
HW_WIC_IMAGE    = amd-cortexa78-mali-common_edf-platform-disk-image/edf-platform-disk-image-amd-cortexa78-mali-common.rootfs.wic
SD_ROOT_PART=/dev/sda2
