#/*
#Copyright (C) 2023-2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT
#*/

ROOT_DIR=$(realpath $(dir $(lastword $(MAKEFILE_LIST))))

XSA=$(ROOT_DIR)/step1_vivado/build/vivado/custom_hardware_platform_hw.xsa
EMU_XSA=$(ROOT_DIR)/step1_vivado/build/vivado/custom_hardware_platform_hwemu.xsa
VERSION				?=2026.2

# Boot metadata archive that step 1 builds alongside the XSA; v++ --package
# consumes it to assemble BOOT.bin.  Absolute, because it is handed down to
# sub-makes that run in their own directories -- a path relative to ref_files/
# would not resolve there.
BMA=$(dir $(XSA))metadata.bma

# EDF Yocto artifacts replace the legacy PetaLinux common image.  Set
# YOCTO_ARTIFACTS to the directory holding the downloaded EDF packages.
YOCTO_ARTIFACTS ?=
EDF_SDK=$(YOCTO_ARTIFACTS)/amd-cortexa72-common_meta-edf-app-sdk/sdk
SYSROOT=$(EDF_SDK)/sysroots/cortexa72-cortexa53-amd-linux
EDF_BOOT_DIR=$(YOCTO_ARTIFACTS)/versal-vck190-multidomain_packagegroup-boot-artifacts

.PHONY: help

help:
	@echo "Makefile usage"
	@echo "make all YOCTO_ARTIFACTS=<path/to/yocto_artifacts/>      ## build the platform with EDF software components and run the applications in hardware emulation"
	@echo "make sd_card YOCTO_ARTIFACTS=<path/to/yocto_artifacts/>  ## build the platform with EDF software components and package the applications for the board"


all: check-edf step1 step2 step3_hwemu
sd_card: check-edf step1 step2 step3_hw

# Check that the EDF boot artifacts and application SDK are available.
check-edf:
ifeq ($(wildcard $(EDF_BOOT_DIR)/boot.bin-extracted),)
	@echo "'YOCTO_ARTIFACTS' is not accessible, please download the EDF Yocto artifacts and set this flag to specify their path."
	@echo "Expected: $(EDF_BOOT_DIR)/boot.bin-extracted and $(SYSROOT)/usr/include/xrt"
	@make help
	@echo "exit ....." && exit 1
endif
ifeq ($(wildcard $(SYSROOT)/usr/include/xrt),)
	@echo "EDF application SDK sysroot not found."
	@echo "Expected: $(SYSROOT)"
	@make help
	@echo "exit ....." && exit 1
endif

# Step 1: Generate XSA with Vivado
step1: $(XSA)

$(XSA):
	$(MAKE) -C step1_vivado all YOCTO_ARTIFACTS=$(YOCTO_ARTIFACTS)


# Step 2: Check the EDF software components (artifacts and sysroot).  No Vitis
# platform or XPFM is created: step 3 builds the applications directly from the
# extensible XSAs exported by step 1.
step2: check-edf

# Step 3: Validate Design
step3_hwemu: $(XSA)
	$(MAKE) -C step3_application all YOCTO_ARTIFACTS=$(YOCTO_ARTIFACTS) HW_XSA=$(XSA) EMU_XSA=$(EMU_XSA) BMA=$(BMA)
step3_hw: $(XSA)
	$(MAKE) -C step3_application sd_card YOCTO_ARTIFACTS=$(YOCTO_ARTIFACTS) HW_XSA=$(XSA) EMU_XSA=$(EMU_XSA) BMA=$(BMA)

clean:
	$(MAKE) -C step1_vivado clean
	$(MAKE) -C step3_application clean
ultraclean:clean
	$(MAKE) -C step3_application ultraclean
