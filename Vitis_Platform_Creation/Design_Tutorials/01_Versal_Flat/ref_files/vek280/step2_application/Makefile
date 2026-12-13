#/*
#Copyright (C) 2023, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT
#*/

ROOT_DIR=$(realpath $(dir $(lastword $(MAKEFILE_LIST))))

# PL kernel clock for the AI Engine-ML sample.  The sample requests 312.5 MHz,
# but its mm2s_8_128 data mover only reaches about 240-250 MHz (HLS estimated
# Fmax 241.6 MHz; the hw link misses timing by 0.77 ns), so run it from the
# 156.25 MHz clock that the part-based platform provides.
PL_FREQ_HZ ?= 156250000

# The extensible XSAs exported by step 1.  v++ and aiecompiler consume them
# directly (no Vitis platform or .xpfm): the hardware-emulation XSA for hw_emu
# builds and the hardware XSA for hw builds.  ?= so the top-level Makefile can
# pass its own absolute paths down.
HW_XSA  ?= $(ROOT_DIR)/../step1_vivado/build/vivado/custom_hardware_platform_hw.xsa
EMU_XSA ?= $(ROOT_DIR)/../step1_vivado/build/vivado/custom_hardware_platform_hwemu.xsa
VERSION=2026.2

# EDF Yocto artifacts replace the legacy PetaLinux common image.
YOCTO_ARTIFACTS ?=
EDF_SDK=$(YOCTO_ARTIFACTS)/amd-cortexa72-common_meta-edf-app-sdk/sdk
SYSROOT=$(EDF_SDK)/sysroots/cortexa72-cortexa53-amd-linux

# Boot metadata archive from step 1.  ?= so the top-level Makefile can pass
# its own absolute path down; this default only applies when step 2 is built
# on its own.
BMA ?= $(ROOT_DIR)/../step1_vivado/build/vivado/metadata.bma

VADD_WORK=$(ROOT_DIR)/vadd_work
AIE_WORK=$(ROOT_DIR)/aieml_work
.PHONY: help  

help:
	@echo "Makefile usage"
	@echo "make all 	## Generate and package application related files"

all: vadd_emu  aieml_emu
sd_card:vadd_hw aieml_hw

#Copy code from local vitis installer
# Stage the sample sources only when they are not already present.
# Re-copying on every invocation refreshes the source mtimes, which makes the
# kernel .xo and the linked XSA look stale and forces a full re-link on every
# retry.  -a preserves timestamps so even the initial copy does not perturb
# them.  Use `make ultraclean` to force a clean re-stage.
cpAieCode:
	@mkdir -p $(AIE_WORK)
	@if [ ! -d $(AIE_WORK)/src ]; then \
		echo "Staging AIE sample sources into $(AIE_WORK)"; \
		cp -a $(XILINX_VITIS)/samples/aie_system_examples/aie-ml_sys_design/* $(AIE_WORK)/; \
	fi
	@cp makefile_aieml $(AIE_WORK)/Makefile
	@sed -i 's/^defaultFreqHz=.*/defaultFreqHz=$(PL_FREQ_HZ)/' $(AIE_WORK)/system.cfg

cpVaddCode:
	@mkdir -p $(VADD_WORK)
	@if [ ! -d $(VADD_WORK)/src ]; then \
		echo "Staging vadd sample sources into $(VADD_WORK)"; \
		cp -a $(XILINX_VITIS)/samples/vadd/* $(VADD_WORK)/; \
	fi
	@cp makefile_vadd $(VADD_WORK)/Makefile




vadd_emu: cpVaddCode
	$(MAKE) -C $(VADD_WORK) run TARGET=hw_emu HW_XSA=$(HW_XSA) EMU_XSA=$(EMU_XSA) DEV_ARCH=versal HOST_ARCH=aarch64 YOCTO_ARTIFACTS=$(YOCTO_ARTIFACTS) SYSROOT=$(SYSROOT)/ BMA=$(BMA)

# vadd_hw is a place-holder for manual build and test on hardware
vadd_hw: cpVaddCode
	$(MAKE) -C $(VADD_WORK) sd_card TARGET=hw HW_XSA=$(HW_XSA) EMU_XSA=$(EMU_XSA) DEV_ARCH=versal HOST_ARCH=aarch64 YOCTO_ARTIFACTS=$(YOCTO_ARTIFACTS) SYSROOT=$(SYSROOT)/ BMA=$(BMA)
aieml_emu: cpAieCode
	$(MAKE) -C $(AIE_WORK) run TARGET=hw_emu HW_XSA=$(HW_XSA) EMU_XSA=$(EMU_XSA) DEV_ARCH=versal HOST_ARCH=aarch64 YOCTO_ARTIFACTS=$(YOCTO_ARTIFACTS) SYSROOT=$(SYSROOT)/ BMA=$(BMA)

aieml_hw: cpAieCode
	$(MAKE) -C $(AIE_WORK) sd_card TARGET=hw HW_XSA=$(HW_XSA) EMU_XSA=$(EMU_XSA) DEV_ARCH=versal HOST_ARCH=aarch64 YOCTO_ARTIFACTS=$(YOCTO_ARTIFACTS) SYSROOT=$(SYSROOT)/ BMA=$(BMA)


clean:
	$(MAKE) -C $(VADD_WORK) clean
	$(MAKE) -C $(AIE_WORK) clean

ultraclean:
	rm -rf logs 
	rm -rf $(VADD_WORK) $(AIE_WORK)
	rm -rf $(VADD_WORK) $(VADD_WORK)