#
# Copyright (C) 2024-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#

TARGET       ?= hw
LIBNAME      ?= ../aie_src/libadf.a
PF_STDNAME   ?= base_pfm_vck190
EXTENSIBLE_XSA ?= platform/custom_pfm_vck190/custom_platform_vck190.xsa

XO_NAME   = ../demo_ip/demo_ip.xo
FIXED_XSA = $(PF_STDNAME).xsa
BUILD_DIR = build_$(TARGET)
SOURCES   = system.cfg $(XO_NAME) $(LIBNAME) ../$(EXTENSIBLE_XSA)
THIS_XSA  = $(BUILD_DIR)/$(FIXED_XSA)

.PHONY: all clean cleanall

all:	$(BUILD_DIR) $(THIS_XSA) t_sw_platform

$(BUILD_DIR):	$(SOURCES)
	/bin/rm -rf $(BUILD_DIR)
	mkdir $(BUILD_DIR)

$(THIS_XSA):	$(SOURCES)
	cd $(BUILD_DIR) && \
	v++ --link --debug --save-temps \
	    --target $(TARGET) \
	    --platform ../../$(EXTENSIBLE_XSA) \
	    --config ../system.cfg \
	    --output $(FIXED_XSA) \
	    ../$(XO_NAME) \
	    ../$(LIBNAME)

t_sw_platform:	$(THIS_XSA)
	mkdir workspace
	vitis -s vitis_platform.py

clean:
		/bin/rm -rf $(BUILD_DIR) workspace

cleanall:	clean
