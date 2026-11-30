#
# Copyright (C) 2024-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#
# Author: Richard Buz

ECHO                               = @echo

export TARGET                      = hw_emu

RELEASE=2026.2
BOARD=vck190

VERSAL_VITIS_PLATFORM      = ${BOARD}_base
VITIS_PLATFORM_DIR         = ${PLATFORM_REPO_PATHS}/${VERSAL_VITIS_PLATFORM}
export VITIS_PLATFORM_XPFM = ${VITIS_PLATFORM_DIR}/${VERSAL_VITIS_PLATFORM}.xpfm

export PLATFORM         = ${VITIS_PLATFORM_XPFM}
export SYSROOT          = ${YOCTO_ARTIFACTS}/amd-cortexa72-common_meta-edf-app-sdk/sdk/sysroots/cortexa72-cortexa53-amd-linux

##############
# Build Flow #
##############
.PHONY: clean help labA labB

help::
	$(ECHO) "Makefile Usage:"
	$(ECHO) "  make all"
	$(ECHO) "      Command to compile and simulate this design"
	$(ECHO) ""
	$(ECHO) "  make clean"
	$(ECHO) "      Command to remove all the generated files."

all:	labA labB

labA:
	$(MAKE) all -C labA/

labB:
	$(MAKE) all -C labB/

clean:
	$(MAKE) clean -C labA/
	$(MAKE) clean -C labB/
	@/bin/rm -rf .crashReporter*

