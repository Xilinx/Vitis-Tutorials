#/*
#Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT
#*/

# ---------------------------------------------------------------------------
# Common DFX tutorial for the VCK190 and VEK280 boards.
#
#   make all BOARD=vck190      # XSAs + hardware emulation of both RMs
#   make all BOARD=vek280
#   make sd_card BOARD=<board> # XSAs + hardware build and SD card images
#
# The board selects boards/<BOARD>/ (board.mk, board.tcl, boot metadata, and
# the AI Engine example makefile) -- no other file changes between boards.
# ---------------------------------------------------------------------------

ROOT_DIR       := $(realpath $(dir $(lastword $(MAKEFILE_LIST))))
BOARD ?=
BOARDS := $(patsubst boards/%,%,$(wildcard boards/*))

.PHONY: help all sd_card step1 step2 step2_hw clean ultraclean check-board

help:
	@echo "Makefile usage"
	@echo "make all BOARD=<board> [EDF_BOOT_COMP=<dir>]      ## build the XSAs and run the applications in hardware emulation"
	@echo "make sd_card BOARD=<board> [EDF_BOOT_COMP=<dir>]  ## build the XSAs and the SD card images for the board"
	@echo "make clean BOARD=<board>"
	@echo "BOARD is one of: $(BOARDS)"
	@echo "EDF_BOOT_COMP (optional): directory with your own EDF boot components; by default soc-prebuilt-firmware is cloned"

check-board:
ifeq ($(filter $(BOARD),$(BOARDS)),)
	@echo "ERROR: BOARD='$(BOARD)' is not supported. Use BOARD=<one of: $(BOARDS)>"; exit 1
endif

ifneq ($(BOARD),)
include boards/$(BOARD)/board.mk
endif

BUILD_DIR      := $(ROOT_DIR)/build/$(BOARD)
XSA_DIR        := $(BUILD_DIR)/vivado
STATIC_XSA     := $(XSA_DIR)/static.xsa
RP_XSA         := $(XSA_DIR)/rp.xsa
HW_EMU_XSA     := $(XSA_DIR)/hw_emu.xsa

COMMON_ARGS = BOARD=$(BOARD) BUILD_DIR=$(BUILD_DIR) ROOT_DIR=$(ROOT_DIR)

all: check-board step1 step2
sd_card: check-board step1 step2_hw

# Step 1: Vivado -- static, RP and hardware emulation XSAs, plus the boot metadata archive
step1: check-board $(STATIC_XSA)

$(STATIC_XSA):
	$(MAKE) -C step1_hw all $(COMMON_ARGS) EDF_BOOT_COMP=$(EDF_BOOT_COMP)

# Step 2: build and run a PL (vadd) and an AI Engine application as two RMs.
# The applications are built from the XSAs of step 1 and packaged with the
# boot metadata archive (BMA); no Vitis platform (.xpfm) is needed.  YOCTO_ARTIFACTS points to the EDF artifacts.
step2: check-board $(STATIC_XSA)
	$(MAKE) -C step2_validate all $(COMMON_ARGS) YOCTO_ARTIFACTS=$(YOCTO_ARTIFACTS)

step2_hw: check-board $(STATIC_XSA)
	$(MAKE) -C step2_validate sd_card $(COMMON_ARGS) YOCTO_ARTIFACTS=$(YOCTO_ARTIFACTS)

clean: check-board
	$(RM) -r $(BUILD_DIR)

ultraclean:
	$(RM) -r $(ROOT_DIR)/build
