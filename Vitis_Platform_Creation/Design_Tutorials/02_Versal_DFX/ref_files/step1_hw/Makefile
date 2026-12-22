#/*
#Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT
#*/

# Step 1: build the DFX hardware with Vivado for BOARD (selected by the top Makefile).
include ../boards/$(BOARD)/board.mk

ABS_HW_PATH  = $(BUILD_DIR)/vivado
BMA          = $(ABS_HW_PATH)/metadata.bma
STATIC_XSA   = $(ABS_HW_PATH)/static.xsa
HW_EMU_XSA   = $(ABS_HW_PATH)/hw_emu.xsa
SCRIPTS      = $(ROOT_DIR)/step1_hw
VIVADO_ARGS  = -mode batch -notrace

.PHONY: all bma hw hw_emu xsa_all clean

all: xsa_all

# The static/RP XSAs and the hardware emulation XSA are independent Vivado runs
xsa_all: $(BMA)
	$(MAKE) -j2 $(STATIC_XSA) $(HW_EMU_XSA) BOARD=$(BOARD) BUILD_DIR=$(BUILD_DIR) ROOT_DIR=$(ROOT_DIR)

# Boot metadata archive: the board metadata + the EDF boot components (boot.bin-extracted)
bma: $(BMA)

$(BMA):
	mkdir -p $(ABS_HW_PATH)
	EDF_BOOT_BOARD=$(EDF_BOOT_BOARD) EDF_BOOT_COMP=$(EDF_BOOT_COMP) $(SCRIPTS)/bma_comp.sh $(BUILD_DIR)/bma_component
	rm -rf $(ABS_HW_PATH)/metadata_extracted
	cp -r $(ROOT_DIR)/boards/$(BOARD)/metadata_extracted $(ABS_HW_PATH)/metadata_extracted
	cp -r $(BUILD_DIR)/bma_component/soc-prebuilt-firmware/$(EDF_BOOT_BOARD) $(ABS_HW_PATH)/metadata_extracted/boot.bin-extracted
	find $(ABS_HW_PATH)/metadata_extracted \( -name '*.swp' -o -name '*.swo' -o -name '*~' \) -delete
	cd $(ABS_HW_PATH)/metadata_extracted && zip -qr ../metadata.bma .

hw: $(STATIC_XSA)
$(STATIC_XSA): $(BMA)
	mkdir -p $(ABS_HW_PATH)/static && cd $(ABS_HW_PATH)/static && vivado $(VIVADO_ARGS) -source $(SCRIPTS)/static.tcl -tclargs $(BOARD) $(ROOT_DIR)

hw_emu: $(HW_EMU_XSA)
$(HW_EMU_XSA):
	mkdir -p $(ABS_HW_PATH)/emu
	cd $(ABS_HW_PATH)/emu && vivado $(VIVADO_ARGS) -source $(SCRIPTS)/hw_emu.tcl -tclargs $(BOARD) $(ROOT_DIR)

clean:
	$(RM) -r $(ABS_HW_PATH) $(BUILD_DIR)/bma_component
