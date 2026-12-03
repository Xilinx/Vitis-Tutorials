#
# Copyright (C) 2023-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: X11
#

ECHO            := @echo

PLATFORM_CUSTOM       ?= vck190_thin
PART                  ?= xcvc1902-vsva2197-2MP-e-S
FREQHZ                ?= 125000000

XSA               := ../../../vivado/build/xsa_platform/${PLATFORM_CUSTOM}.xsa

KERNEL          := polar_clip
KERNEL_TOP      := ./src/${KERNEL}.cpp
KERNEL_SRC      := ./src/*
XO              := ../xo_hw/${KERNEL}.xo

.PHONY: clean all help

help::
	$(ECHO) "Makefile Usage:"
	$(ECHO) "  make all"
	$(ECHO) "      Command to generate the hls-vadd-kernel used in this design"
	$(ECHO) ""
	$(ECHO) "  make clean"
	$(ECHO) "      Command to remove all the generated files."

all: ${XO}

${XO}: ${KERNEL_SRC}
	v++ --compile --mode hls\
		--part ${PART} \
		--freqhz   ${FREQHZ} \
		--hls.syn.top   ${KERNEL} \
		--hls.syn.file  ${KERNEL_TOP} \
		--hls.package.ip.name   ${KERNEL} \
		--hls.package.output.file   $(addprefix ../../, ${XO}) \
		--config hls.cfg \
		${KERNEL_TOP}

clean:
	rm -f $(XO)* *.log
	rm -rf .Xil _x/ .crashReporter $(KERNEL)

