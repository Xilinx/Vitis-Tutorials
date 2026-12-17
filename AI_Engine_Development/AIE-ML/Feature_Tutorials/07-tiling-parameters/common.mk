# Copyright (C) 2025-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT



# PLATFORM

ARCH ?= aie-ml
TARGET ?= hw_emu

# EDF SDK configuration
EDF_SDK := $(YOCTO_ARTIFACTS)/amd-cortexa72-common_meta-edf-app-sdk/sdk
SYSROOT := $(EDF_SDK)/sysroots/cortexa72-cortexa53-amd-linux
CXX := $(EDF_SDK)/sysroots/x86_64-amdedfsdk-linux/usr/bin/aarch64-amd-linux/aarch64-amd-linux-g++
SDKTARGETSYSROOT := $(SYSROOT)

# Platform and board-specific EDF paths
ifeq ($(ARCH), aie)
PLATFORM ?= ${XILINX_VITIS}/base_platforms/vck190_base/vck190_base.xpfm
QEMU_IMAGES     := amd-cortexa72-common_vck190_qemu_prebuilt
QEMU_FLASH_BIN  := qemu-qspi.bin
BOARD_PREBUILT  := versal-vck190-multidomain_edf-platform-disk-image
BOARD_BOOT_BIN  := BOOT-versal-vck190-multidomain.bin
BOARD_WIC_HW    := edf-platform-disk-image-amd-cortexa72-common+versal-vck190-multidomain.rootfs.wic
$(info "ARCH set for AI Engine Architecture   (ARCH = $(ARCH))")
else ifeq ($(ARCH), aie-ml)
PLATFORM ?= ${XILINX_VITIS}/base_platforms/vek280_base/vek280_base.xpfm
QEMU_IMAGES     := amd-cortexa72-common_vek280_qemu_prebuilt
QEMU_FLASH_BIN  := qemu-ospi.bin
BOARD_PREBUILT  := versal-vek280-multidomain_edf-platform-disk-image
BOARD_BOOT_BIN  := BOOT-versal-vek280-multidomain.bin
BOARD_WIC_HW    := edf-platform-disk-image-amd-cortexa72-common+versal-vek280-multidomain.rootfs.wic
$(info "ARCH set for AI Engine ML Architecture   (ARCH = $(ARCH))")
else
$(error "ARCH should be either aie for AI Engine or aie-ml for AI Engine ML   (ARCH = $(ARCH))")
endif

# EDF QEMU/WIC configuration
ifeq ($(TARGET),hw_emu)
EDF_COMBINED     := edf_qemu_images
WIC_FILE         := edf-platform-disk-image-amd-cortexa72-common.rootfs.wic.qemu-sd
else
EDF_COMBINED     := edf_sd_card_images
WIC_FILE         := $(BOARD_WIC_HW)
endif
VPP_BOOT_BIN     = BOOT.bin
QEMU_DEFAULT_BIN = $(EDF_COMBINED)/$(BOARD_BOOT_BIN)
WIC_PARTITION      := $(WIC_FILE):2
WIC_BOOT_PARTITION := $(WIC_FILE):1

export PLATFORM

# Tutorial Section  memtile | doc | memmodule | extbuf
SECTION ?= extbuf

export SECTION

# Other simulation related variables
ifeq ($(SECTION), memtile)
NIterations_Data ?= 2
FrameSize ?= 8
Dim0 ?= $(FrameSize) 
Dim1 ?= $(FrameSize)
Dim2 ?= 4
Dim3 ?= 4
else ifeq ($(SECTION), doc)
NIterations_Data ?= 2
FrameSize ?= 256
Dim0 ?= $(FrameSize) 
Dim1 ?= 4
Dim2 ?= 2
Dim3 ?= 2
else ifeq ($(SECTION), memmodule)
NIterations_Data ?= 2
FrameSize ?= 8
Dim0 ?= $(FrameSize) 
Dim1 ?= $(FrameSize)
Dim2 ?= 4
Dim3 ?= 4
else ifeq ($(SECTION), extbuf)
NIterations_Data ?= 2
FrameSize ?= 8
Dim0 ?= $(FrameSize) 
Dim1 ?= $(FrameSize)
Dim2 ?= 4
Dim3 ?= 4
else
$(error "SECTION should be either memtile | doc | memmodule | extbuf   (SECTION = $(SECTION))")
endif

Dimensions := $(Dim0) $(Dim1) $(Dim2) $(Dim3)

# Some Basic computations
Base := $(shell echo "10^((l($(FrameSize))/l(10))+0.999)" | bc -l)  # Next power of 10 for the number base

# Each frame is a 2D image: Dim0xDim1
# Number of iterations should consume all data Dim2xDim3
MaxIterations := $(shell echo "$(NIterations_Data)*$(Dim2)*$(Dim3)*2" | bc -l)
export NIterations_Data FrameSize Dim0 Dim1 Dim2 Dim3 Dimensions Base MaxIterations


export TARGET

$(info "===============================================================")
$(info "             Tutorial Parameters")
$(info "===============================================================")
$(info "")
$(info "Tutorial Section: $(SECTION)")
$(info "Platform: $(PLATFORM)")
$(info "NIterations (Data):   $(NIterations_Data)")
$(info "MaxIterations     : $(MaxIterations)")
$(info "Sizes: $(Dimensions)")
$(info "Base: $(Base)")
$(info "")
$(info "===============================================================")
