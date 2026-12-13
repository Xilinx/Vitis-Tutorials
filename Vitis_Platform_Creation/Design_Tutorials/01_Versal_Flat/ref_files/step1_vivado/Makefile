#/*
#Copyright (C) 2023-2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT
#*/

ROOT_DIR=$(realpath $(dir $(lastword $(MAKEFILE_LIST))))
ABS_BUILD_PATH=$(ROOT_DIR)/build
ABS_HW_PATH=$(ABS_BUILD_PATH)/vivado
BD_TCL=run.tcl
ABS_BD_TCL=$(ROOT_DIR)/$(BD_TCL)

# EDF boot-artifacts package.  run.tcl combines boot.bin-extracted/ from here
# with the board metadata in zocl_dtsi_extracted/ to build the boot-metadata
# archive (metadata.bma) that it embeds in the XSA.
YOCTO_ARTIFACTS ?=
EDF_BOOT_DIR=$(YOCTO_ARTIFACTS)/versal-vck190-multidomain_packagegroup-boot-artifacts

ifeq ($(strip $(YOCTO_ARTIFACTS)),)
# Only the goals that read the EDF artifacts need them; clean and help do not.
ifneq ($(filter-out clean ultraclean help,$(or $(MAKECMDGOALS),all)),)
$(error YOCTO_ARTIFACTS is not set; download the 2026.2 EDF artifacts and set it to their parent directory)
endif
endif

.PHONY: help

help:
	@echo "Makefile usage"
	@echo "make all 	## to generate hw platform and export XSA file"


all: hw 
sd_card :all
#petalinuximage

#generate the XSA file 
hw:
	mkdir -p $(ABS_HW_PATH)
	cd $(ABS_HW_PATH); vivado -mode batch -notrace -source $(ABS_BD_TCL) -tclargs $(EDF_BOOT_DIR)
#Generate petalinux image for validation

clean:
	$(RM) -r $(ABS_BUILD_PATH) vivado*.log vivado*.jou

ultraclean: clean