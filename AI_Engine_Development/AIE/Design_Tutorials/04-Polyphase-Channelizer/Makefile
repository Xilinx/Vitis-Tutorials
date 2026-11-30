#
# Copyright (C) 2023-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#
# Author: Mark Rollins

ECHO                               = @echo

export TARGET                      = hw

RELEASE=2026.2

TOP_DIR                   ?= $(shell readlink -f .)
export VERSAL_VITIS_PLATFORM = vck190_base
export VITIS_PLATFORM_DIR    = ${PLATFORM_REPO_PATHS}/${VERSAL_VITIS_PLATFORM}
export SYSROOT             = ${YOCTO_ARTIFACTS}/amd-cortexa72-common_meta-edf-app-sdk/sdk/sysroots/cortexa72-cortexa53-amd-linux

##############
# Build Flow #
##############
.PHONY: clean help

help::
	$(ECHO) "Makefile Usage:"
	$(ECHO) "  make all"
	$(ECHO) "      Command to generate everything for this design"
	$(ECHO) ""
	$(ECHO) "  make clean"
	$(ECHO) "      Command to remove all the generated files."

all:	channelizer

channelizer:
	$(MAKE) all -C aie/m16_ssr8
	$(MAKE) all -C hls/m16_ssr8_permute_fb_i
	$(MAKE) all -C hls/m16_ssr8_permute_fb_o
	$(MAKE) all -C hls/m16_ssr8_cyclic_shift
	$(MAKE) all -C hls/dma_stream_src
	$(MAKE) all -C hls/dma_stream_snk
	$(MAKE) all -C ps_apps/hw_emu
	$(MAKE) all -C vitis/final

power:
	$(MAKE) vivado_xpe -C vitis/final
	$(MAKE) vitis_xpe -C aie/m16_ssr8

clean:
	$(MAKE) clean -C aie/m16_ssr8
	$(MAKE) clean -C aie/m16_ssr8_dft
	$(MAKE) clean -C aie/m16_ssr8_filterbank
	$(MAKE) clean -C hls/m16_ssr8_permute_fb_i
	$(MAKE) clean -C hls/m16_ssr8_permute_fb_o
	$(MAKE) clean -C hls/m16_ssr8_cyclic_shift
	$(MAKE) clean -C hls/dma_stream_src
	$(MAKE) clean -C hls/dma_stream_snk
	$(MAKE) clean -C ps_apps/hw_emu
	$(MAKE) clean -C vitis/final
	@/bin/rm -rf .crashReporter*


