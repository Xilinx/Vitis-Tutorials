#
# Copyright (C) 2024-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#

TARGET       ?= hw
PF_STDNAME   ?= base_pfm_vck190

LIBNAME      = ../aie_src/libadf.a
BUILD_DIR    = build_$(TARGET)
FIXED_XSA    = ../link/$(BUILD_DIR)/$(PF_STDNAME).xsa
SD_CARD      = $(BUILD_DIR)/a.xclbin
MAIN_ELF     = ../host/$(BUILD_DIR)/main.elf
SOURCES      = $(LIBNAME) $(FIXED_XSA) $(MAIN_ELF)

.PHONY:		all clean cleanall

all:	$(BUILD_DIR) $(SD_CARD)

$(BUILD_DIR):	$(SOURCES)
	/bin/rm -rf $(BUILD_DIR)
	mkdir $(BUILD_DIR)

$(SD_CARD):	$(SOURCES)
	cd $(BUILD_DIR) && \
	v++ --package --debug \
	    --target $(TARGET) \
	    --platform ../$(FIXED_XSA) \
	    --package.domain aie_runtime \
	    --package.generate_sdcard \
	    --package.image_format fat32 \
	    --package.ps_elf ../$(MAIN_ELF),a72-0 \
	    ../$(LIBNAME)
	@echo "*********************************************************************************"
	@echo "  Done! VCK190 boot image '$(BUILD_DIR)/BOOT.BIN' is available for testing."
	@echo "*********************************************************************************"

clean:
	/bin/rm -rf $(BUILD_DIR) _x .Xil *.log a.xclbin xcd.log v++.package_summary

cleanall:	clean
