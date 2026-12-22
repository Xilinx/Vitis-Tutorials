#/*
#Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT
#*/

# Step 2: build and run the vadd and AI Engine examples against the XSAs of step 1.
# v++ and aiecompiler take the XSAs directly (no .xpfm): the hardware emulation
# XSA for hw_emu builds and the abstract shell XSA of the reconfigurable partition for hw builds.  The final package step
# uses the boot metadata archive (BMA) of step 1 together with the EDF artifacts.
STEP_DIR := $(realpath $(dir $(lastword $(MAKEFILE_LIST))))
BOARD    ?= vck190
include $(STEP_DIR)/../boards/$(BOARD)/board.mk

BUILD_DIR ?= $(STEP_DIR)/../build/$(BOARD)
# The hardware link takes the abstract shell XSA of the reconfigurable partition;
# static.xsa is a non-accelerated platform and v++ rejects it (v++ 60-1606).
HW_XSA    ?= $(BUILD_DIR)/vivado/rp_abstract.xsa
STATIC_XSA ?= $(BUILD_DIR)/vivado/static.xsa
EMU_XSA   ?= $(BUILD_DIR)/vivado/hw_emu.xsa
BMA       ?= $(BUILD_DIR)/vivado/metadata.bma

YOCTO_ARTIFACTS ?=
SYSROOT := $(YOCTO_ARTIFACTS)/amd-cortexa72-common_meta-edf-app-sdk/sdk/sysroots/cortexa72-cortexa53-amd-linux

VADD_WORK := $(BUILD_DIR)/vadd_work
AIE_WORK  := $(BUILD_DIR)/aie_work
SUB_ARGS   = DEV_ARCH=versal HOST_ARCH=aarch64 BOARD=$(BOARD) HW_XSA=$(HW_XSA) STATIC_XSA=$(STATIC_XSA) EMU_XSA=$(EMU_XSA) \
             BMA=$(BMA) YOCTO_ARTIFACTS=$(YOCTO_ARTIFACTS) SYSROOT=$(SYSROOT)/

.PHONY: dfx_package stage_makefiles all sd_card vadd_emu vadd_hw aie_emu aie_hw check-yocto clean

all: check-yocto vadd_emu aie_emu
sd_card: check-yocto dfx_package

check-yocto:
	@test -d "$(YOCTO_ARTIFACTS)" || { echo "ERROR: set YOCTO_ARTIFACTS to the EDF Yocto artifacts directory (see the Prerequisites in README.md)"; exit 1; }
	@for d in amd-cortexa72-common_meta-edf-app-sdk/sdk/sysroots/cortexa72-cortexa53-amd-linux amd-cortexa72-common_edf-platform-disk-image amd-cortexa72-common_$(BOARD)_qemu_prebuilt; do \
		test -e "$(YOCTO_ARTIFACTS)/$$d" || { echo "ERROR: $(YOCTO_ARTIFACTS)/$$d not found. Download the EDF artifacts and install the sysroot (see the Prerequisites in README.md)"; exit 1; }; \
	done

# Stage the sample sources once; re-copying would refresh mtimes and force full rebuilds
$(VADD_WORK)/.staged:
	mkdir -p $(VADD_WORK)
	cp -a $(XILINX_VITIS)/samples/vadd/* $(VADD_WORK)/
	cp $(STEP_DIR)/run_vadd.sh $(VADD_WORK)/run_vadd.sh
	touch $@

$(AIE_WORK)/.staged:
	mkdir -p $(AIE_WORK)
	cp -a $(XILINX_VITIS)/samples/$(AIE_SAMPLE)/* $(AIE_WORK)/
	cp $(STEP_DIR)/$(AIE_RUN_SCRIPT) $(AIE_WORK)/$(AIE_RUN_SCRIPT)
	@if [ -x $(STEP_DIR)/../boards/$(BOARD)/patch_aie_sample.sh ]; then $(STEP_DIR)/../boards/$(BOARD)/patch_aie_sample.sh $(AIE_WORK); fi
	touch $@

# The makefiles are refreshed on every run (cheap); the staged sources are not
stage_makefiles: $(VADD_WORK)/.staged $(AIE_WORK)/.staged
	cp $(STEP_DIR)/makefile_vadd $(VADD_WORK)/Makefile
	cp $(STEP_DIR)/$(AIE_MAKEFILE) $(AIE_WORK)/Makefile

vadd_emu: stage_makefiles
	$(MAKE) -C $(VADD_WORK) run TARGET=hw_emu $(SUB_ARGS)
vadd_hw: stage_makefiles
	$(MAKE) -C $(VADD_WORK) sd_card TARGET=hw $(SUB_ARGS)
aie_emu: stage_makefiles
	$(MAKE) -C $(AIE_WORK) run TARGET=hw_emu $(SUB_ARGS)
aie_hw: stage_makefiles
	$(MAKE) -C $(AIE_WORK) sd_card TARGET=hw $(SUB_ARGS)

# Board image for the DFX swap: BOOT.bin of the static design plus the partial
# xclbin, overlay and host application of each reconfigurable module.
SD_DIR := $(BUILD_DIR)/sd_card
dfx_package: vadd_hw aie_hw
	$(RM) -r $(SD_DIR) && mkdir -p $(SD_DIR)
	cp $(VADD_WORK)/package.hw/BOOT.bin $(SD_DIR)/
	cp $(VADD_WORK)/build_dir.hw/krnl_vadd.xclbin $(VADD_WORK)/package.hw/krnl_vadd.dtbo $(VADD_WORK)/simple_vadd $(SD_DIR)/
	cp $(AIE_WORK)/build_dir.hw/$(AIE_XCLBIN) $(AIE_WORK)/package.hw/*.dtbo $(AIE_WORK)/build_dir.hw/$(AIE_EXE) $(SD_DIR)/
	@if [ -d $(AIE_WORK)/data ]; then cp -r $(AIE_WORK)/data $(SD_DIR)/; fi
	sed 's/@AIE_EXE@/$(AIE_EXE)/g; s/@AIE_XCLBIN@/$(AIE_XCLBIN)/g' $(STEP_DIR)/run_dfx_swap.sh > $(SD_DIR)/run_dfx_swap.sh
	chmod +x $(SD_DIR)/run_dfx_swap.sh
	@echo "INFO: Copy $(SD_DIR) to the board and run ./run_dfx_swap.sh"

clean:
	$(RM) -r $(VADD_WORK) $(AIE_WORK)
