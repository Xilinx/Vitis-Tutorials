#
# Copyright (C) 2023-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#
# Author: Mark Rollins

ECHO                               = @echo
export TARGET                      ?= hw

RELEASE=2026.2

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

all:	ifft

ifft:
	$(MAKE) all -C aie/ifft64k
	$(MAKE) all -C hls/ifft_dma_src
	$(MAKE) all -C hls/ifft_transpose
	$(MAKE) all -C hls/ifft_dma_snk
	$(MAKE) all -C ps_apps
	$(MAKE) all -C vitis

clean:
	$(MAKE) clean -C aie/ifft64k
	$(MAKE) clean -C hls/ifft_dma_src
	$(MAKE) clean -C hls/ifft_transpose
	$(MAKE) clean -C hls/ifft_dma_snk
	$(MAKE) clean -C ps_apps
	$(MAKE) clean -C vitis
	@/bin/rm -rf .crashReporter*


