#
# Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#
# Author: Luke Millar

SHELL := /bin/bash
.ONESHELL:

# ---- EDF / Yocto build configuration -------------------------------------
VERSION        ?= 2026.2
EDF_BRANCH     ?= rel-v$(VERSION)
EDF_DIR        ?= $(HOME)/edf/$(EDF_BRANCH)
BUILD_DIR      ?= build
MACHINE        ?= xlnx-zynqmp-zcu102-rev1-1
BOARD_DTS      ?= zynqmp-zcu102-rev1.1

SDTGEN         ?= sdtgen
EDF_TMPDIR     ?= /tmp/$(USER)/edf-$(VERSION)-tmp
XSA            ?= $(CURDIR)/zcu102/design_1_wrapper.xsa
SYSROOT_DIR    ?= $(CURDIR)/sysroot
DEPLOY          = $(EDF_TMPDIR)/deploy/images/$(MACHINE)
# --------------------------------------------------------------------------

all: create_xsa sysroots unified_workspace

create_xsa:
	$(RM) -rf ./zcu102
	vivado -mode tcl -source create_xsa.tcl

# Build the EDF/Yocto Linux boot images (SD + QEMU) and the cross sysroot used by
# the Vitis Linux application. Replaces the old PetaLinux flow. The XSA must
# include the bitstream (see create_xsa.tcl / README "EDF Yocto Build").
sysroots:
	set -e
	# 1. Fetch the EDF source tree on first run (needs network; done once).
	if [ ! -e "$(EDF_DIR)/edf-init-build-env" ]; then
	  mkdir -p "$(EDF_DIR)"
	  cd "$(EDF_DIR)"
	  repo init -u https://github.com/Xilinx/yocto-manifests.git -b $(EDF_BRANCH) -m default-edf.xml
	  repo sync
	fi
	cd "$(EDF_DIR)"
	# 2. Build environment (changes cwd to $(BUILD_DIR)). Keep heavy dirs off NFS
	#    BEFORE parse-sdt (OpenEmbedded refuses a TMPDIR on NFS).
	source edf-init-build-env $(BUILD_DIR)
	if ! grep -q '^TMPDIR' conf/local.conf; then
	  echo 'TMPDIR = "$(EDF_TMPDIR)"' >> conf/local.conf
	  echo 'DL_DIR ?= "/tmp/$(USER)/edf-downloads"' >> conf/local.conf
	  echo 'SSTATE_DIR ?= "/tmp/$(USER)/edf-sstate"' >> conf/local.conf
	fi
	# 3-4. Generate the SDT and import it (skipped if the machine conf already exists).
	#      The default machine bootstraps the internal mconf build; the SD/QEMU image
	#      types are added only AFTER this so parsing does not fail on wic.qemu-sd.
	if [ ! -f conf/machine/$(MACHINE).conf ]; then
	  $(SDTGEN) -eval "set_dt_param -dir $$PWD/sdt_out -xsa $(XSA) -board_dts $(BOARD_DTS); generate_sdt"
	  gen-machine-conf parse-sdt --soc-family zynqmp --hw-description sdt_out/system-top.dts -l conf/local.conf
	fi
	# 5. Enable SD/QEMU image types (once) and set the ZCU102 SD1 boot mode for QEMU
	#    in the generated machine conf (it overrides local.conf).
	grep -q 'wic.qemu-sd' conf/local.conf || echo 'IMAGE_FSTYPES:append:pn-edf-linux-full-cmdline = " wic wic.qemu-sd tar.gz"' >> conf/local.conf
	sed -i 's/^DEFAULT_HW_BOOT_MODE = "3"/DEFAULT_HW_BOOT_MODE = "5"/' conf/machine/$(MACHINE).conf
	# 6. Build boot images + the cross SDK, then extract the sysroot locally.
	bitbake u-boot-xlnx xilinx-bootbin edf-linux-full-cmdline
	bitbake edf-linux-full-cmdline -c populate_sdk
	$(RM) -rf "$(SYSROOT_DIR)"
	# The SDK installer's relocate step fails if LD_LIBRARY_PATH is set (Vivado/Vitis env).
	unset LD_LIBRARY_PATH
	SDK=$$(printf '%s\n' $(EDF_TMPDIR)/deploy/sdk/*.sh | head -1); "$$SDK" -y -d "$(SYSROOT_DIR)"
	echo "Boot images: $(DEPLOY)"
	echo "Sysroot:     $(SYSROOT_DIR)/sysroots/cortexa72-cortexa53-amd-linux"

unified_workspace:
	$(RM) -rf ./unified_workspace
	vitis -s unified_workspace.py ./zcu102/design_1_wrapper.xsa

clean:
	$(RM) -rf ./zcu102 ./classic_workspace ./unified_workspace ./sysroot
