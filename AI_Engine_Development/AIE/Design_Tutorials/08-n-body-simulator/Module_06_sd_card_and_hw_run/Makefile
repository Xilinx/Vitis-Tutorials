#Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT

help::
	@echo "Makefile Usage:"
	@echo "  make all TARGET=<hw_emu|hw>"
	@echo "       Command runs make sd_card"
	@echo "       Default TARGET=hw"
	@echo ""
	@echo "  make sd_card TARGET=<hw_emu|hw>"
	@echo "       Command runs v++ compiler -p to create the xclbin"
	@echo "       Default TARGET=hw"
	@echo ""
	@echo "  make run"
	@echo "       Command launches hardware emulation"
	@echo ""
	@echo "  make clean "
	@echo "      Command to remove the generated files."
	@echo ""

# =========================================================
# PROJECT DIRECTORIES
# =========================================================
RELATIVE_PROJECT_DIR := ../
PROJECT_DIR	:= $(shell readlink -f $(RELATIVE_PROJECT_DIR))

#Design Directory
DESIGN_DIR := $(PROJECT_DIR)

AIE_APP_DIR := $(DESIGN_DIR)/Module_02_aie
XSA_DIR := $(DESIGN_DIR)/Module_04_full_system_design
HOST_SW_DIR := $(DESIGN_DIR)/Module_05_host_sw
SD_CARD_DIR := $(DESIGN_DIR)/Module_06_sd_card_and_hw_run
DATA_DIR := $(DESIGN_DIR)/data

# =========================================================
# TARGET SELECTION
# TARGET=hw (default)
# TARGET=hw_emu
# =========================================================
TARGET ?=hw

# =========================================================
# BUILD DIRECTORIES
# =========================================================
BUILD_DIR := $(SD_CARD_DIR)/build.$(TARGET)
XSA_OUTPUT_DIR := $(XSA_DIR)/build.$(TARGET)
MAKEFILE_DIR         := $(patsubst %/,%,$(dir $(abspath $(lastword $(MAKEFILE_LIST)))))
EMBEDDED_PACKAGE_OUT := $(MAKEFILE_DIR)/build.$(TARGET)
EMBEDDED_EXEC_SCRIPT := $(MAKEFILE_DIR)/run_script.sh

# =========================================================
# EDF / YOCTO ARTIFACTS
# =========================================================
EDF_SDK          := $(YOCTO_ARTIFACTS)/amd-cortexa72-common_meta-edf-app-sdk/sdk
QEMU_IMAGES      := amd-cortexa72-common_vck190_qemu_prebuilt
QEMU_FLASH_BIN   := qemu-qspi.bin
BOARD_BOOT_BIN   := BOOT-versal-vck190-multidomain.bin
BOARD_PREBUILT   := versal-vck190-multidomain_edf-platform-disk-image
BOARD_WIC_HW     := edf-platform-disk-image-amd-cortexa72-common+versal-vck190-multidomain.rootfs.wic

ifeq ($(TARGET),hw_emu)
EDF_COMBINED     := $(BUILD_DIR)/edf_qemu_images
WIC_FILE         := edf-platform-disk-image-amd-cortexa72-common.rootfs.wic.qemu-sd
else
EDF_COMBINED     := $(BUILD_DIR)/edf_sd_card_images
WIC_FILE         := $(BOARD_WIC_HW)
endif
VPP_BOOT_BIN     = $(BUILD_DIR)/BOOT.bin
QEMU_DEFAULT_BIN = $(EDF_COMBINED)/$(BOARD_BOOT_BIN)
WIC_PARTITION      := $(WIC_FILE):2
WIC_BOOT_PARTITION := $(WIC_FILE):1

# ################ TARGET: make host ################
host:
	$(MAKE) host -C $(HOST_SW_DIR)

# ################ TARGET: make xsa ################
xsa:
	$(MAKE) xsa -C $(XSA_DIR)

# ################ TARGET: make all ################
all: sd_card

# ################ TARGET: make sd_card ################
sd_card: host xsa $(BUILD_DIR)/a.xclbin

$(BUILD_DIR)/a.xclbin: $(XSA_OUTPUT_DIR)/hpc.xsa $(AIE_APP_DIR)/build/libadf.a
	mkdir -p $(BUILD_DIR); \
	cd $(BUILD_DIR); \
	v++ -t $(TARGET) \
	--platform $(PLATFORM) \
	--package.defer_aie_run \
	-p $(XSA_OUTPUT_DIR)/hpc.xsa $(AIE_APP_DIR)/build/libadf.a \
	-o a.xclbin
	@echo "### ***** xclbin generation done! ***** ###"

# =========================================================
# EDF WIC-BASED PACKAGING TARGETS
# =========================================================
qemu_combined:
	rm -rf $(EDF_COMBINED)
	mkdir -p $(EDF_COMBINED)
	cp -Lf $(YOCTO_ARTIFACTS)/$(QEMU_IMAGES)/combined.qemuboot.conf $(EDF_COMBINED)/
	cp -Lf $(YOCTO_ARTIFACTS)/$(QEMU_IMAGES)/$(QEMU_FLASH_BIN) $(EDF_COMBINED)/
	cp -Lf $(YOCTO_ARTIFACTS)/$(QEMU_IMAGES)/$(WIC_FILE) $(EDF_COMBINED)/
	cp -rLf $(YOCTO_ARTIFACTS)/$(QEMU_IMAGES)/qemu-hw-devicetrees $(EDF_COMBINED)/

sd_card_combined:
	rm -rf $(EDF_COMBINED)
	mkdir -p $(EDF_COMBINED)
	xz -dc $(YOCTO_ARTIFACTS)/$(BOARD_PREBUILT)/edf-platform-disk-image-amd-cortexa72-common*multidomain*.wic.xz > $(EDF_COMBINED)/$(WIC_FILE)

copy_bin:
	rm -f $(QEMU_DEFAULT_BIN)
	cp $(VPP_BOOT_BIN) $(QEMU_DEFAULT_BIN)
	rm -f $(EDF_COMBINED)/boot.bin
	ln -sf $(BOARD_BOOT_BIN) $(EDF_COMBINED)/boot.bin

insert_image:
	bash -c '\
	unset LD_LIBRARY_PATH; \
	source $(EDF_SDK)/environment-setup-cortexa72-cortexa53-amd-linux; \
	wic cp --sector-size=512 $(EDF_COMBINED)/boot.bin $(EDF_COMBINED)/$(WIC_BOOT_PARTITION); \
	wic cp --sector-size=512 $(HOST_SW_DIR)/build.$(TARGET)/ps_app.exe $(EDF_COMBINED)/$(WIC_PARTITION); \
	wic cp --sector-size=512 $(HOST_SW_DIR)/build.$(TARGET)/ps_app_animate.exe $(EDF_COMBINED)/$(WIC_PARTITION); \
	wic cp --sector-size=512 $(DATA_DIR)/m2s_i.txt $(EDF_COMBINED)/$(WIC_PARTITION); \
	wic cp --sector-size=512 $(DATA_DIR)/input_j.txt $(EDF_COMBINED)/$(WIC_PARTITION); \
	wic cp --sector-size=512 $(DATA_DIR)/s2m_golden_i_k0.txt $(EDF_COMBINED)/$(WIC_PARTITION); \
	wic cp --sector-size=512 $(DATA_DIR)/s2m_golden_i_k1.txt $(EDF_COMBINED)/$(WIC_PARTITION); \
	wic cp --sector-size=512 $(DATA_DIR)/s2m_golden_i_k2.txt $(EDF_COMBINED)/$(WIC_PARTITION); \
	wic cp --sector-size=512 $(DATA_DIR)/s2m_golden_i_k3.txt $(EDF_COMBINED)/$(WIC_PARTITION); \
	wic cp --sector-size=512 $(BUILD_DIR)/a.xclbin $(EDF_COMBINED)/$(WIC_PARTITION); \
	wic cp --sector-size=512 $(EMBEDDED_EXEC_SCRIPT) $(EDF_COMBINED)/$(WIC_PARTITION); \
	echo "Images inserted into $(WIC_FILE)"'

run_hw_emu:
	cd $(BUILD_DIR); \
	./launch_hw_emu.sh \
	  -qemu-config $(EDF_COMBINED)/combined.qemuboot.conf \
	  -login "amd-edf" -password "amd-edf" \
	  -run-app "mount /dev/mmcblk0p2 /media; cd /media; ./run_script.sh"

# ################ TARGET: make run ################
run: sd_card
ifeq ($(TARGET),hw_emu)
	$(MAKE) qemu_combined copy_bin insert_image run_hw_emu
else
	@echo "Hardware build complete. Use SD card to run on hardware."
endif

# ################ TARGET: make run_test ################
run_test:
ifeq ($(TARGET),hw)
	@echo "Run on hardware board - follow instructions in README.md"
endif

# ################ TARGET: make clean ################
clean:
	rm -rf $(BUILD_DIR)
	rm -rf *~
