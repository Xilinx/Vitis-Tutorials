#/*
#Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT
#*/

# Board-specific settings of the segmented configuration tutorial (BOARD=vrk160).

# Prebuilt EDF boot components (soc-prebuilt-firmware) folder of the board
EDF_BOOT_BOARD  = vrk160-versal

# EDF Yocto artifacts (folders inside YOCTO_ARTIFACTS)
EDF_SDK         = amd-cortexa72-common_meta-edf-app-sdk
EDF_DISK        = amd-cortexa72-common_edf-platform-disk-image
EDF_QEMU        = amd-cortexa72-common_vrk160_qemu_prebuilt
WIC_FILE        = edf-platform-disk-image-amd-cortexa72-common.rootfs.wic.qemu-sd
WIC_SECTOR_SIZE = 512
HW_WIC_IMAGE    = amd-cortexa72-common_edf-platform-disk-image/edf-platform-disk-image-amd-cortexa72-common.rootfs.wic
SD_ROOT_PART=/dev/mmcblk0p2
SWAP_BOOT_BIN=BOOT-versal-vrk160-multidomain.bin
