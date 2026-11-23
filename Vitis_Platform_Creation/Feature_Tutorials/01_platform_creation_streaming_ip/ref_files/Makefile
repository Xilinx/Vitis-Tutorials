#/*
#Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT
#*/

ROOT_DIR=$(realpath $(dir $(lastword $(MAKEFILE_LIST))))
ABS_BUILD_PATH=$(ROOT_DIR)/build
ABS_HW_PATH=$(ABS_BUILD_PATH)/vivado
BD_TCL=run.tcl
ABS_BD_TCL=$(ROOT_DIR)/$(BD_TCL)
VERSION=2026.2

# EDF Yocto artifacts replace the legacy PetaLinux common image.  Set
# YOCTO_ARTIFACTS to the directory holding the downloaded EDF packages.
YOCTO_ARTIFACTS ?=
EDF_SDK=$(YOCTO_ARTIFACTS)/amd-cortexa72-common_meta-edf-app-sdk/sdk
SYSROOT=$(EDF_SDK)/sysroots/cortexa72-cortexa53-amd-linux

# EDF boot-artifacts package, containing boot.bin-extracted/ (bl31.elf,
# u-boot.elf, plmfw.elf, psmfw.elf, bootgen.bif, ...).  run.tcl combines it
# with the board metadata in zocl_dtsi_extracted/ to build a boot-metadata
# archive (metadata.bma) and embeds it in the XSA, exactly as the official
# platform sources do (boot_metadata.tcl), so that v++'s --package step can
# assemble BOOT.BIN for this application.
EDF_BOOT_DIR=$(YOCTO_ARTIFACTS)/versal-vck190-multidomain_packagegroup-boot-artifacts

# The extensible XSAs exported by run.tcl.  v++ consumes them directly (no
# Vitis platform component and no .xpfm): the hardware-emulation XSA for hw_emu
# builds and the hardware XSA for hw builds.
XSA_PATH=$(ROOT_DIR)/build/vivado
XSA_NAME=custom_hardware_platform
XSA=$(XSA_PATH)/$(XSA_NAME)_hw.xsa
EMU_XSA=$(XSA_PATH)/$(XSA_NAME)_hwemu.xsa

# Boot-metadata archive that run.tcl builds alongside the XSAs; v++ --package
# consumes it to assemble BOOT.bin.  Absolute, because it is handed down to the
# sub-make that runs in its own directory.
BMA=$(XSA_PATH)/metadata.bma
SDKTARGETSYSROOT ?= ${SYSROOT}

SRC=$(ROOT_DIR)/vadd
TARGET=hw_emu

EXECUTABLE = ./simple_vadd
EMCONFIG_DIR = $(TEMP_DIR)
.PHONY: help

all: check-common-image hw vadd_emu
sd_card: check-common-image hw vadd_hw

help:
	@echo "Makefile usage"
	@echo "make all YOCTO_ARTIFACTS=<path/to/yocto_artifacts/>      ## build the extensible XSAs with EDF boot components and run the vadd application in hardware emulation"
	@echo "make sd_card YOCTO_ARTIFACTS=<path/to/yocto_artifacts/>  ## build the extensible XSAs with EDF boot components and package the vadd application for the board"


#generate the extensible XSAs (hardware and hardware emulation) and the BMA
$(XSA): hw
hw:
	mkdir -p $(ABS_HW_PATH)
	cd $(ABS_HW_PATH); vivado -mode batch -notrace -source $(ABS_BD_TCL) -tclargs $(EDF_BOOT_DIR)


#target : check whether the EDF artifacts are ready
check-common-image:
ifeq ($(wildcard $(EDF_BOOT_DIR)/Image),)
	@echo "'YOCTO_ARTIFACTS' is not accessible, please download the EDF Yocto artifacts and set this flag to specify their path."
	@echo "Expected: $(EDF_BOOT_DIR)/Image"
	@make help
	@echo "exit ....." && exit 1
endif
ifeq ($(wildcard $(SYSROOT)/usr/include/xrt),)
	@echo "EDF application SDK sysroot not found."
	@echo "Expected: $(SYSROOT)"
	@make help
	@echo "exit ....." && exit 1
endif

# Stage the sample sources only when they are not already present.
# Re-copying on every invocation refreshes the source mtimes, which makes the
# kernel .xo and the linked XSA look stale and forces a full Vivado re-link on
# every retry -- expensive, and pure waste when the design has not changed.
# -a preserves timestamps so even the initial copy does not perturb them.
# The inner Makefile is always refreshed (cheap, and no build rule depends on
# it).  Use `make ultraclean` to force a clean re-stage.
cpCode:
	@mkdir -p $(SRC)
	@if [ ! -d $(SRC)/src ]; then \
		echo "Staging vadd sample sources into $(SRC)"; \
		cp -a $(XILINX_VITIS)/samples/vadd/* $(SRC)/; \
		cd $(SRC) && patch -p2 < ../code_modified.patch; \
	fi
	@cp makefile_vadd $(SRC)/Makefile

vadd_emu: cpCode $(XSA)
	$(MAKE) -C $(SRC) run TARGET=hw_emu HW_XSA=$(XSA) EMU_XSA=$(EMU_XSA) BMA=$(BMA) DEV_ARCH=versal HOST_ARCH=aarch64 YOCTO_ARTIFACTS=$(YOCTO_ARTIFACTS) SYSROOT=$(SYSROOT)/

# vadd_hw is a place-holder for manual build and test on hardware
vadd_hw: cpCode $(XSA)
	$(MAKE) -C $(SRC) sd_card TARGET=hw HW_XSA=$(XSA) EMU_XSA=$(EMU_XSA) BMA=$(BMA) DEV_ARCH=versal HOST_ARCH=aarch64 YOCTO_ARTIFACTS=$(YOCTO_ARTIFACTS) SYSROOT=$(SYSROOT)/


clean:
	-$(RM) -r vivado*.log vivado*.jou *.log system.dtb
	-$(RM) -r IDE*
	-$(MAKE) -C $(SRC) clean

ultraclean: clean
	$(RM) -rf $(ABS_BUILD_PATH) $(ROOT_DIR)/ws device-tree-xlnx logs tmp
	$(RM) -rf $(SRC)
