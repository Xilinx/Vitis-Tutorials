#
#Copyright (C) 2025-2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT
#


#################################################################################
##     Get Version Number
#################################################################################
TOOLV := $(shell basename  $(XILINX_VITIS))
ifeq ($(TOOLV), Vitis)
DIRNAME := $(shell dirname $(XILINX_VITIS))
TOOLV := $(shell basename $(DIRNAME))
endif
export TOOLV

$(info "Tool Version:  $(TOOLV)")
$(info "")


#################################################################################
##     Directories
#################################################################################
ROOTDIR ?= $(PWD)

AIE_DIR := $(ROOTDIR)/aie
KERNELS_DIR := $(ROOTDIR)/pl_kernels
HOST_DIR := $(ROOTDIR)/sw
ADDON_DIR := $(ROOTDIR)/addon_files
UTILS_DIR := $(ROOTDIR)/Utils

export ROOTDIR AIE_DIR KERNELS_DIR HOST_DIR ADDON_DIR UTILS_DIR

#################################################################################
## Project Parameters
#################################################################################


# hw_emu|hw
TARGET ?= hw

# Platform
ARCH ?= aie

# Design Type
MULTIRATE ?= false

export TARGET ARCH MULTIRATE

# Allow tracing in hw: true/false
ENABLE_TRACE ?= true

# Trace channel  gmio/plio
TRACE_CHANNEL ?= plio

# Allow profiling in hw: true/false
ENABLE_PROFILE ?= true


export ENABLE_TRACE TRACE_CHANNEL ENABLE_PROFILE 



#################################################################################
## AI Engine Design and PL Parameters
#################################################################################

# Default number of Antennas
NAntenna ?= 4
export NAntenna

#Default Number of iterations
NIterations ?= 16
export NIterations

# Width of the PLIOs
PLIOW ?= 128
export PLIOW

# Width of the Data
DATAW ?= 16
export DATAW

# PL Frequency (PL kernels)
FREQ_HZ ?= 312500000
export FREQ_HZ

# AI Engine Design Parameters
FRAME_LENGTH ?= 256
MARGIN_LENGTH ?= 16
export FRAME_LENGTH MARGIN_LENGTH

# PL internal array size
ARRAY_SIZE ?= 512
export ARRAY_SIZE


#################################################################################
## EDF SDK configuration
#################################################################################

EDF_SDK := $(YOCTO_ARTIFACTS)/amd-cortexa72-common_meta-edf-app-sdk/sdk
SYSROOT := $(EDF_SDK)/sysroots/cortexa72-cortexa53-amd-linux
CXX := $(EDF_SDK)/sysroots/x86_64-amdedfsdk-linux/usr/bin/aarch64-amd-linux/aarch64-amd-linux-g++
SDKTARGETSYSROOT := $(SYSROOT)

export SYSROOT CXX SDKTARGETSYSROOT

#################################################################################
## Platform selection
#################################################################################

ifeq ($(ARCH), aie)
PLATFORM ?= ${XILINX_VITIS}/base_platforms/vck190_base/vck190_base.xpfm
BOARD_PREBUILT  := versal-vck190-multidomain_edf-platform-disk-image
BOARD_BOOT_BIN  := BOOT-versal-vck190-multidomain.bin
BOARD_WIC_HW    := edf-platform-disk-image-amd-cortexa72-common+versal-vck190-multidomain.rootfs.wic
$(info "ARCH set for AI Engine Architecture   (ARCH = $(ARCH))")
else ifeq ($(ARCH), aie-ml)
PLATFORM ?= ${XILINX_VITIS}/base_platforms/vek280_base/vek280_base.xpfm
BOARD_PREBUILT  := versal-vek280-multidomain_edf-platform-disk-image
BOARD_BOOT_BIN  := BOOT-versal-vek280-multidomain.bin
BOARD_WIC_HW    := edf-platform-disk-image-amd-cortexa72-common+versal-vek280-multidomain.rootfs.wic
$(info "ARCH set for AI Engine ML Architecture   (ARCH = $(ARCH))")
else
$(error "ARCH should be either aie for AI Engine or aie-ml for AI Engine ML   (ARCH = $(ARCH))")
endif


PNAME := aie_pl_${TARGET}

EDF_COMBINED     := edf_sd_card_images
WIC_FILE         := $(BOARD_WIC_HW)
VPP_BOOT_BIN     = BOOT.bin
QEMU_DEFAULT_BIN = $(EDF_COMBINED)/$(BOARD_BOOT_BIN)
WIC_PARTITION      := $(WIC_FILE):2
WIC_BOOT_PARTITION := $(WIC_FILE):1

export PLATFORM PNAME
