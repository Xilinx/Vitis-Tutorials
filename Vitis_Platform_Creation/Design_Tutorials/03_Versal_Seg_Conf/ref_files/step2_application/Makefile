#/*
#Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT
#*/

# Step 2: compile, link, package and run the AI Engine + PL application
# directly from the extensible XSAs of Step 1.  No Vitis platform (.xpfm) is
# created: v++ and aiecompiler take the XSA that matches the target (the
# hardware emulation XSA for hw_emu, the hardware XSA for hw).
#
#   make run_emu               hardware emulation in QEMU
#   make run_hw                files to copy to the board (hw_run/)
#
# The makefile is normally started from ref_files/Makefile, which passes the
# XSAs, the boot metadata archive and YOCTO_ARTIFACTS.

STEP_DIR  := $(realpath $(dir $(lastword $(MAKEFILE_LIST))))
ROOT_DIR  ?= $(realpath $(STEP_DIR)/..)
BOARD     ?= vek385
BUILD_DIR ?= $(ROOT_DIR)/build/$(BOARD)
BOARD_DIR := $(ROOT_DIR)/boards/$(BOARD)
include $(BOARD_DIR)/board.mk
VIVADO_DIR ?= $(BUILD_DIR)/vivado
TARGET    ?= hw_emu
YOCTO_ARTIFACTS ?=

HW_XSA     ?= $(VIVADO_DIR)/$(BOARD)_hw.xsa
EMU_XSA    ?= $(VIVADO_DIR)/$(BOARD)_hw_emu.xsa
BMA        ?= $(VIVADO_DIR)/metadata.bma

# The XSA must match the target: a hardware XSA is rejected for a
# hw_emu build ("[v++ 60-2453] This platform does not support the 'hw_emu' target").
ifeq ($(TARGET),hw_emu)
TARGET_XSA := $(EMU_XSA)
else
TARGET_XSA := $(HW_XSA)
endif

# Every target builds in its own folder so that hw_emu and hw do not share
# intermediate files.
OUT_DIR   := $(BUILD_DIR)/app_$(TARGET)
LINK_OUT  := $(OUT_DIR)/sys_gm2aie_$(TARGET).xsa
XCLBIN    := $(OUT_DIR)/gm2aie.xclbin
PKG_DIR   := $(OUT_DIR)/package
AIE_WORKDIR := $(OUT_DIR)/_aie
EXECUTABLE  := $(OUT_DIR)/application
GRAPH_XO  := $(OUT_DIR)/libsdf.a
S2MM_XO   := $(OUT_DIR)/s2mm.xo
EMCONFIG  := $(OUT_DIR)/emconfig.json
AIESIM_OPTIONS := $(OUT_DIR)/aiesim_options.txt

# ---------------------------------------------------------------------------
# EDF artifacts (see the Prerequisites in README.md)
# ---------------------------------------------------------------------------
SYSROOT := $(YOCTO_ARTIFACTS)/$(EDF_SDK)/sdk/sysroots/cortexa72-cortexa53-amd-linux
DISK_IMAGES := $(EDF_DISK)
QEMU_IMAGES := $(EDF_QEMU)
QEMU_COMBINED := $(OUT_DIR)/edf_qemu_images
COMBINED := combined
WIC_PARTITION := $(WIC_FILE):2

# ---------------------------------------------------------------------------
# Tools and flags
# ---------------------------------------------------------------------------
XCXX := v++
XAIE := aiecompiler
CXX  := $(XILINX_VITIS)/gnu/aarch64/lin/aarch64-linux/bin/aarch64-linux-gnu-g++

GRAPH_FLAGS := --nodot-graph=true -log-level=5 -v \
	-include="$(STEP_DIR)/src" -include="$(STEP_DIR)/src/kernels" -include="$(STEP_DIR)" \
	-include="$(XILINX_VITIS_AIETOOLS)/include" -workdir "$(AIE_WORKDIR)" \
	--output-archive=$(GRAPH_XO)
LINK_FLAGS := --config $(STEP_DIR)/cfg/binary_container_1-link.cfg
# --package.defer_aie_run: the application starts the graph, not the PDI
PKG_FLAGS  := --package.defer_aie_run --config $(STEP_DIR)/cfg/package.cfg --package.out_dir $(PKG_DIR) --package.bma $(BMA)

GCC_FLAGS := -Wall -c -std=c++17 -Wno-int-to-pointer-cast --sysroot=$(SYSROOT)
GCC_INCLUDES := -I$(SYSROOT)/usr/include/xrt -I$(SYSROOT)/usr/include \
	-I$(STEP_DIR)/src -I$(STEP_DIR)/host_src -I$(STEP_DIR) \
	-I$(XILINX_VITIS)/aietools/include -I$(XILINX_VITIS)/include
GCC_LIB := -Wall -std=c++17 -L$(SYSROOT)/usr/lib --sysroot=$(SYSROOT) \
	-L$(XILINX_VITIS)/aietools/lib/aarch64.o -ladf_api_xrt -lxrt_coreutil -lpthread -lrt -ldl -luuid

SHELL := /bin/bash

.PHONY: all build package host emconfig aiesim_options run_emu run_hw check-yocto qemu_combined insert_image start_emu clean

all: run_emu

check-yocto:
	@test -d "$(YOCTO_ARTIFACTS)" || { echo "ERROR: set YOCTO_ARTIFACTS to the EDF Yocto artifacts directory (see the Prerequisites in README.md)"; exit 1; }
	@for d in $(EDF_SDK)/sdk/sysroots/cortexa72-cortexa53-amd-linux $(DISK_IMAGES) $(QEMU_IMAGES); do \
		test -e "$(YOCTO_ARTIFACTS)/$$d" || { echo "ERROR: $(YOCTO_ARTIFACTS)/$$d not found. Download the EDF artifacts and install the sysroot (see the Prerequisites in README.md)"; exit 1; }; \
	done

# ---------------------------------------------------------------------------
# Kernels: AI Engine graph, PL kernel, link
# ---------------------------------------------------------------------------
build: $(LINK_OUT)

$(GRAPH_XO): $(STEP_DIR)/src/graph.cpp $(TARGET_XSA)
	@mkdir -p $(OUT_DIR)
	cd $(OUT_DIR) && $(XAIE) --platform $(TARGET_XSA) $(GRAPH_FLAGS) $<

$(S2MM_XO): $(STEP_DIR)/pl_kernel/s2mm.cpp $(TARGET_XSA)
	@mkdir -p $(OUT_DIR)/_x
	cd $(OUT_DIR) && $(XCXX) -t $(TARGET) --platform $(TARGET_XSA) --temp_dir $(OUT_DIR)/_x -c -k s2mm --config $(STEP_DIR)/cfg/s2mm.cfg -o $@ $<

$(LINK_OUT): $(GRAPH_XO) $(S2MM_XO)
	cd $(OUT_DIR) && $(XCXX) -t $(TARGET) --platform $(TARGET_XSA) --temp_dir $(OUT_DIR)/_x -l -o $@ $^ $(LINK_FLAGS)

# ---------------------------------------------------------------------------
# Package: xclbin, PDI, device tree overlay and BOOT.bin from the linked XSA
# ---------------------------------------------------------------------------
package: $(XCLBIN)

# -f packages against the linked (fixed) XSA; the BMA supplies the boot components
# and the board metadata, so no rootfs, bl31 or u-boot options are passed.
$(XCLBIN): $(LINK_OUT) $(GRAPH_XO) $(BMA)
	rm -rf $(PKG_DIR)
	cd $(OUT_DIR) && $(XCXX) $(PKG_FLAGS) -s -f $(LINK_OUT) $(GRAPH_XO) -t $(TARGET) -p -o $@

# ---------------------------------------------------------------------------
# Host application (cross compiled against the EDF sysroot)
# ---------------------------------------------------------------------------
host: $(EXECUTABLE)

$(EXECUTABLE): $(STEP_DIR)/host_src/host.cpp $(XCLBIN)
	cd $(OUT_DIR) && $(CXX) $< $(GCC_FLAGS) $(GCC_INCLUDES) -o application.o
	cd $(OUT_DIR) && $(CXX) $(AIE_WORKDIR)/ps/c_rts/aie_control_xrt.cpp $(GCC_FLAGS) $(GCC_INCLUDES) -o aie_control_xrt.o
	cd $(OUT_DIR) && $(CXX) application.o aie_control_xrt.o $(GCC_LIB) -o $@

# ---------------------------------------------------------------------------
# Hardware: the segmented configuration files for the board
# ---------------------------------------------------------------------------
run_hw: check-yocto
	$(MAKE) package host TARGET=hw
	mkdir -p $(BUILD_DIR)/hw_run
	cp -f $(BUILD_DIR)/app_hw/package/BOOT.bin $(BUILD_DIR)/app_hw/package/gm2aie.pdi $(BUILD_DIR)/app_hw/package/gm2aie.dtbo $(BUILD_DIR)/app_hw/gm2aie.xclbin $(BUILD_DIR)/app_hw/application $(STEP_DIR)/embedded_exec.sh $(BUILD_DIR)/hw_run/
	@echo "INFO: Copy $(BUILD_DIR)/hw_run to the board and run ./embedded_exec.sh"

# ---------------------------------------------------------------------------
# Hardware emulation in QEMU with the EDF root file system
# ---------------------------------------------------------------------------
# emconfig.json tells XRT in emulation which device it talks to
emconfig: $(EMCONFIG)
$(EMCONFIG): $(LINK_OUT)
	cd $(OUT_DIR) && emconfigutil --platform $(LINK_OUT) --od $(OUT_DIR) --nd 1

# Point the AI Engine simulator at the aiecompiler work directory
aiesim_options: $(AIESIM_OPTIONS)
$(AIESIM_OPTIONS): $(GRAPH_XO)
	echo "AIE_PKG_DIR=$(AIE_WORKDIR)" > $@

qemu_combined:
	rm -rf $(QEMU_COMBINED)
	mkdir -p $(QEMU_COMBINED)/$(COMBINED)
	cp -prf $(YOCTO_ARTIFACTS)/$(DISK_IMAGES)/* $(QEMU_COMBINED)/$(COMBINED)/
	cp -prf $(YOCTO_ARTIFACTS)/$(QEMU_IMAGES)/* $(QEMU_COMBINED)/$(COMBINED)/
	# VRK160: its device tree comes from the v++ BOOT.bin (zocl memory regions), so replace the prebuilt one
	if [ -n "$(SWAP_BOOT_BIN)" ]; then \
		rm -f $(QEMU_COMBINED)/$(COMBINED)/$(SWAP_BOOT_BIN); \
		cp $(PKG_DIR)/BOOT.bin $(QEMU_COMBINED)/$(COMBINED)/$(SWAP_BOOT_BIN); \
		dd if=$(PKG_DIR)/BOOT.bin of=$(QEMU_COMBINED)/$(COMBINED)/qemu-ospi.bin conv=notrunc; \
	fi

insert_image:
	@bash -c '\
	unset LD_LIBRARY_PATH; \
	source $(XILINX_VITIS)/data/emulation/qemu/comp/qemu_edf/environment-setup-x86_64-amdedfsdk-linux; \
	W=$(QEMU_COMBINED)/$(COMBINED)/$(WIC_PARTITION); \
	wic cp --sector-size=$(WIC_SECTOR_SIZE) $(STEP_DIR)/run_app_hw_emu.sh $$W; \
	wic cp --sector-size=$(WIC_SECTOR_SIZE) $(EXECUTABLE) $$W; \
	wic cp --sector-size=$(WIC_SECTOR_SIZE) $(XCLBIN) $$W; \
	wic cp --sector-size=$(WIC_SECTOR_SIZE) $(PKG_DIR)/gm2aie.dtbo $$W; \
	wic cp --sector-size=$(WIC_SECTOR_SIZE) $(PKG_DIR)/gm2aie.pdi $$W; \
	wic cp --sector-size=$(WIC_SECTOR_SIZE) $(EMCONFIG) $$W'

run_emu: check-yocto
	$(MAKE) package emconfig aiesim_options host TARGET=hw_emu
	$(MAKE) qemu_combined insert_image start_emu TARGET=hw_emu

start_emu:
	$(PKG_DIR)/launch_hw_emu.sh \
		-qemu-config $(QEMU_COMBINED)/$(COMBINED)/$(COMBINED).qemuboot.conf \
		-login "amd-edf" -password "amd-edf" \
		-aie-sim-options $(AIESIM_OPTIONS) \
		-run-app "mount $(SD_ROOT_PART) /media; cd /media; ./run_app_hw_emu.sh" | tee $(OUT_DIR)/embedded_run.log; exit $${PIPESTATUS[0]}

clean:
	$(RM) -r $(BUILD_DIR)/app_hw_emu $(BUILD_DIR)/app_hw $(BUILD_DIR)/hw_run
