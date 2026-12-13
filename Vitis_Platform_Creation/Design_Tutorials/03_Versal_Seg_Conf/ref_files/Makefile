#/*
#Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT
#*/

# ---------------------------------------------------------------------------
# Segmented configuration tutorial for the VEK385 and VRK160 boards.
#
#   make all     BOARD=<vek385|vrk160> YOCTO_ARTIFACTS=<dir>  # Step 1 + hardware emulation of the application
#   make sd_card BOARD=<vek385|vrk160> YOCTO_ARTIFACTS=<dir>  # Step 1 + hardware build and files for the board
#
# Step 1 builds the boot metadata archive and the extensible XSAs.  Step 2
# builds the application directly from the XSAs (no Vitis platform).
# ---------------------------------------------------------------------------

ROOT_DIR  := $(realpath $(dir $(lastword $(MAKEFILE_LIST))))
BOARD     ?= vek385
BUILD_DIR := $(ROOT_DIR)/build/$(BOARD)
VIVADO_DIR := $(BUILD_DIR)/vivado
HW_XSA    := $(VIVADO_DIR)/$(BOARD)_hw.xsa
EMU_XSA   := $(VIVADO_DIR)/$(BOARD)_hw_emu.xsa

ifeq ($(wildcard $(ROOT_DIR)/boards/$(BOARD)/board.mk),)
$(error BOARD=$(BOARD) is not supported: use vek385 or vrk160)
endif

YOCTO_ARTIFACTS ?=
include $(ROOT_DIR)/boards/$(BOARD)/board.mk
ZBOARD ?= zboard
COMMON_ARGS = BOARD=$(BOARD) ROOT_DIR=$(ROOT_DIR) BUILD_DIR=$(BUILD_DIR) YOCTO_ARTIFACTS=$(YOCTO_ARTIFACTS)

.PHONY: help all sd_card run_test step1 step2 step2_hw clean ultraclean

help:
	@echo "Makefile usage"
	@echo "make all BOARD=<vek385|vrk160> YOCTO_ARTIFACTS=<dir> [EDF_BOOT_COMP=<dir>]      ## build the XSAs and run the application in hardware emulation"
	@echo "make sd_card BOARD=<vek385|vrk160> YOCTO_ARTIFACTS=<dir> [EDF_BOOT_COMP=<dir>]  ## build the XSAs and the files to run on the board"
	@echo "make run_test BOARD=<vek385|vrk160> YOCTO_ARTIFACTS=<dir> [ZBOARD=<path>]  ## run the files of sd_card on a board of the board farm (zboard)"
	@echo "make step1                                                ## only the BMA and the XSAs"
	@echo "make clean"
	@echo "EDF_BOOT_COMP (optional): directory with your own EDF boot components; by default soc-prebuilt-firmware is cloned"

all: step1 step2
sd_card: step1 step2_hw

# Step 1: Vivado -- boot metadata archive and the extensible XSAs
step1: $(HW_XSA) $(EMU_XSA)

$(HW_XSA) $(EMU_XSA):
	$(MAKE) -C step1_hw all $(COMMON_ARGS) EDF_BOOT_COMP=$(EDF_BOOT_COMP)

# Step 2: v++ / aiecompiler from the XSAs, then run in hardware emulation
step2: $(HW_XSA) $(EMU_XSA)
	$(MAKE) -C step2_application run_emu $(COMMON_ARGS)

step2_hw: $(HW_XSA) $(EMU_XSA)
	$(MAKE) -C step2_application run_hw $(COMMON_ARGS)

# Run the files that sd_card collected on a board (board farm, zboard):
# BOOT.bin goes to the OSPI flash, the EDF image to the boot media, then embedded_exec.sh runs on the board.
run_test:
	cd $(BUILD_DIR)/hw_run && $(ZBOARD) run-test -e embedded_exec.sh -i $(YOCTO_ARTIFACTS)/$(HW_WIC_IMAGE) -m ospi_sd --ospi_path BOOT.bin --sync-output 2>&1 | tee embedded_run.log; exit $${PIPESTATUS[0]}

clean:
	$(RM) -r $(BUILD_DIR)

ultraclean: clean
