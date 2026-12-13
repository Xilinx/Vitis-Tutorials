#/*
#Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT
#*/

# Step 1: build the boot metadata archive (BMA) and the extensible hardware
# XSAs (hardware and hardware emulation) for the selected board.

ROOT_DIR     ?= $(realpath $(dir $(lastword $(MAKEFILE_LIST)))/..)
BOARD        ?= vek385
BUILD_DIR    ?= $(ROOT_DIR)/build/$(BOARD)
BOARD_DIR    := $(ROOT_DIR)/boards/$(BOARD)
include $(BOARD_DIR)/board.mk

ABS_HW_PATH   = $(BUILD_DIR)/vivado
SCRIPTS       = $(ROOT_DIR)/step1_hw
BMA           = $(ABS_HW_PATH)/metadata.bma
HW_XSA        = $(ABS_HW_PATH)/$(BOARD)_hw.xsa
HW_EMU_XSA    = $(ABS_HW_PATH)/$(BOARD)_hw_emu.xsa
VIVADO_ARGS   = -mode batch -notrace

.PHONY: all bma hw hw_emu clean

all: $(HW_XSA) $(HW_EMU_XSA)

bma: $(BMA)
hw: $(HW_XSA)
hw_emu: $(HW_EMU_XSA)

# The BMA holds the board metadata (device tree sources) and the boot components.
# Hardware and hardware emulation use the same archive.
$(BMA):
	mkdir -p $(ABS_HW_PATH)
	EDF_BOOT_BOARD=$(EDF_BOOT_BOARD) EDF_BOOT_COMP=$(EDF_BOOT_COMP) $(SCRIPTS)/bma_comp.sh $(BUILD_DIR)/bma_component
	rm -rf $(ABS_HW_PATH)/metadata_extracted
	cp -r $(BOARD_DIR)/metadata_extracted $(ABS_HW_PATH)/metadata_extracted
	cp -r $(BUILD_DIR)/bma_component/soc-prebuilt-firmware/$(EDF_BOOT_BOARD) $(ABS_HW_PATH)/metadata_extracted/boot.bin-extracted
	find $(ABS_HW_PATH)/metadata_extracted \( -name '*.swp' -o -name '*.swo' -o -name '*~' \) -delete
	cd $(ABS_HW_PATH)/metadata_extracted && zip -qr ../metadata.bma .

$(HW_XSA): $(BMA)
	mkdir -p $(ABS_HW_PATH)/hw && cd $(ABS_HW_PATH)/hw && vivado $(VIVADO_ARGS) -source $(SCRIPTS)/hw.tcl -tclargs hw $(BMA) $(BOARD_DIR) $@

$(HW_EMU_XSA): $(BMA)
	mkdir -p $(ABS_HW_PATH)/emu && cd $(ABS_HW_PATH)/emu && vivado $(VIVADO_ARGS) -source $(SCRIPTS)/hw.tcl -tclargs hw_emu $(BMA) $(BOARD_DIR) $@

clean:
	$(RM) -r $(ABS_HW_PATH) $(BUILD_DIR)/bma_component
