#
# Copyright (C) 2024-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#
# Author: Richard Buz

ECHO                               = @echo

export TARGET                      = hw_emu

RELEASE=2026.2
BOARD=vck190

# Platform Selection (EDF platform naming: <board>_base)
VERSAL_VITIS_PLATFORM      = ${BOARD}_base
VITIS_PLATFORM_DIR         = ${PLATFORM_REPO_PATHS}/${VERSAL_VITIS_PLATFORM}
export VITIS_PLATFORM_XPFM = ${VITIS_PLATFORM_DIR}/${VERSAL_VITIS_PLATFORM}.xpfm
export PLATFORM            = ${VITIS_PLATFORM_XPFM}

##############
# Build Flow #
##############
.PHONY: clean help

help::
	$(ECHO) "Makefile Usage:"
	$(ECHO) "  make all"
	$(ECHO) "      Command to compile and simulate this design"
	$(ECHO) ""
	$(ECHO) "  make clean"
	$(ECHO) "      Command to remove all the generated files."

all:	bilinear_interp

bilinear_interp:
	$(MAKE) all -C aie/

clean:
	$(MAKE) clean -C aie/
	@/bin/rm -rf .crashReporter*

