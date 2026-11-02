#
# Copyright (C) 2023, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#
# Author: Mark Rollins

ECHO                               = @echo
export TARGET                      ?= hw

RELEASE=2026.2

# Platform Selection...
VERSAL_VITIS_PLATFORM      = vek280_base
VITIS_PLATFORM_DIR         = ${PLATFORM_REPO_PATHS}/${VERSAL_VITIS_PLATFORM}
export VITIS_PLATFORM_XPFM = ${VITIS_PLATFORM_DIR}/${VERSAL_VITIS_PLATFORM}.xpfm

export PLATFORM         = ${VITIS_PLATFORM_XPFM}
export SYSROOT          = ${YOCTO_ARTIFACTS}/amd-cortexa72-common_meta-edf-app-sdk/sdk/sysroots/cortexa72-cortexa53-amd-linux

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

all:	pfa1008

pfa1008:
	$(MAKE) all -C aie/pfa1008
	$(MAKE) all -C hls/pfa1008_dma_src
	$(MAKE) all -C hls/pfa1008_permute_i
	$(MAKE) all -C hls/pfa1008_permute_o
	$(MAKE) all -C hls/pfa1008_dma_snk
	$(MAKE) all -C ps_apps/hw_emu
	$(MAKE) all -C vitis

clean:
	$(MAKE) clean -C aie/pfa1008
	$(MAKE) clean -C aie/dft7
	$(MAKE) clean -C aie/dft9
	$(MAKE) clean -C aie/dft16
	$(MAKE) clean -C aie/transpose0
	$(MAKE) clean -C aie/transpose1
	$(MAKE) clean -C hls/pfa1008_dma_src
	$(MAKE) clean -C hls/pfa1008_permute_i
	$(MAKE) clean -C hls/pfa1008_permute_o
	$(MAKE) clean -C hls/pfa1008_dma_snk
	$(MAKE) clean -C ps_apps/hw_emu
	$(MAKE) clean -C vitis
	@/bin/rm -rf .crashReporter*


