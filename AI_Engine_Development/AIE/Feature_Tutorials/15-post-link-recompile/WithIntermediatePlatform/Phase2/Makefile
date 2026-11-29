#
# Copyright Advanced Micro Devices, Inc.
# SPDX-License-Identifier: MIT



# EDF (Yocto) artifacts: the application SDK (sysroot and cross-compiler) and the
# VCK190 QEMU prebuilt images. YOCTO_ARTIFACTS points to the directory that holds them.
YOCTO_ARTIFACTS ?=
EDF_SDK := $(YOCTO_ARTIFACTS)/amd-cortexa72-common_meta-edf-app-sdk/sdk
SYSROOT ?= $(EDF_SDK)/sysroots/cortexa72-cortexa53-amd-linux
SDKTARGETSYSROOT ?= ${SYSROOT}
CXX := $(EDF_SDK)/sysroots/x86_64-amdedfsdk-linux/usr/bin/aarch64-amd-linux/aarch64-amd-linux-g++

# EDF QEMU images, copied into $(EDF_COMBINED) and updated with this design's
# BOOT.bin and application files before emulation
QEMU_IMAGES := amd-cortexa72-common_vck190_qemu_prebuilt
EDF_COMBINED := edf_qemu_images
WIC_FILE := edf-platform-disk-image-amd-cortexa72-common.rootfs.wic.qemu-sd
BOARD_BOOT_BIN := BOOT-versal-vck190-multidomain.bin
VPP_BOOT_BIN := BOOT.bin

# Makefile input options
TARGET ?= hw_emu
PFM_NAME ?= vck190_base

#Directories
FILES_DIR ?= ../../Files
DATA_DIR := $(FILES_DIR)/data
PLATFORM_DIR := ${XILINX_VITIS}/base_platforms
AIE2:= $(FILES_DIR)/AIE2
PL:=$(FILES_DIR)/PL
HwLink:=$(FILES_DIR)/HwLink
PS:=$(FILES_DIR)/PS

# Initial Base PLATFORM
BASE_PLATFORM := ${PLATFORM_DIR}/$(PFM_NAME)/$(PFM_NAME).xpfm

# Phase1 Generated platform
PFM := Phase1_container
XCLBIN := ../Phase1/$(PFM).xclbin
XSA    := ../Phase1/$(PFM).xsa


# File names and locations
GRAPH2 := ${AIE2}/src/graph.cpp

GRAPH2_O := libadf2.a

KERNEL := s2mm.cpp mm2s.cpp polar_clip.cpp
KERNEL_XO := s2mm.xo mm2s.xo polar_clip.xo
CONFIG_FILE := system.cfg


# Command-line options
VPP := v++
AIECC := aiecompiler

AIE_INCLUDE_FLAGS := --include "$(XILINX_VITIS)/aietools/include" --include "${AIE2}/src" --include "${AIE2}/data" --include "${AIE2}/src/aie_kernels"
AIE_FLAGS := --target hw $(AIE_INCLUDE_FLAGS) --aie.pl-freq 200
AIE_FLAGS += --platform $(XSA)
AIE_FLAGS +=  --aie.Xpreproc=-DDATA_DIR=$(DATA_DIR)


.ONESHELL:
# With .ONESHELL each recipe is one shell script: -e makes any failing line fail the target
.SHELLFLAGS := -ec
.PHONY: clean all aie2 host package2 run_emu prepare_emu qemu_combined copy_bin insert_image sd_card

phase2: aie2 host package2 run_emu

###
# Guarding Checks. Do not modify.
###
check_defined = \
	$(strip $(foreach 1,$1, \
		$(call __check_defined,$1,$(strip $(value 2)))))

__check_defined = \
	$(if $(value $1),, \
		$(error Undefined $1$(if $2, ($2))))

guard-YOCTO_ARTIFACTS:
	$(call check_defined, YOCTO_ARTIFACTS, Set to the directory holding the EDF artifacts (see README))


########################################################
# This step Creates the new platform

# xsct_create_pfm has 4 parameters
# Platform name
# Directory of the xsa and xclbin
#  Generic Versal sw  directory
#  VCK190 specific sw  directory
# pfm:
# 		xsct xsct_create_pfm.tcl ${PFM} ../Phase1 ${VERSAL_SW} ${PLATFORM_SW}


########################################################
# This step compiles the AI Engine graph
# to create the file libadf.a



check_aiesim:
	../../check_op 1 $(DATA_DIR)/s2mm_ref.txt $(DATA_DIR)/DataOut1.txt


aie2: $(GRAPH2_O)

aiesim2: $(GRAPH2_O)
	rm -f $(DATA_DIR)/DataOut1.txt
	aiesimulator --pkg-dir=./Work2
	make check_aiesim

$(GRAPH2_O): $(GRAPH2)
	v++ --compile --mode aie  $(AIE_FLAGS)  --aie.output-archive $(GRAPH2_O) --aie.workdir ./Work2 $(GRAPH2)
	@echo "COMPLETE: libadf2.a created."

########################################################


########################################################
# The host application is then compiledto be used
# either in hw/sw_emu or directly hw

GCC_FLAGS := -Wall -c \
			 -std=c++17 \
			 -Wno-int-to-pointer-cast \
			 --sysroot=$(SDKTARGETSYSROOT)


GCC_INCLUDES :=  -I./ -I${AIE2}/src \
				-I$(XILINX_VITIS)/aietools/include \
				-I$(XILINX_VITIS)/include \
				-I${PS}/src \
				-I$(SDKTARGETSYSROOT)/usr/include/xrt \
				-I$(SDKTARGETSYSROOT)/usr/include



ifeq ($(TARGET),sw_emu)
	GCC_LIB := -lxaiengine -ladf_api_xrt -lxrt_coreutil -L$(SDKTARGETSYSROOT)/usr/lib -L${XILINX_VITIS}/aietools/lib/aarch64.o  --sysroot=${SDKTARGETSYSROOT}
else
	GCC_LIB := -lxaiengine -ladf_api_xrt -lxrt_core -lxrt_coreutil -L$(SDKTARGETSYSROOT)/usr/lib -L${XILINX_VITIS}/aietools/lib/aarch64.o  --sysroot=${SDKTARGETSYSROOT}
endif


host: guard-YOCTO_ARTIFACTS
	$(CXX) $(GCC_FLAGS) $(GCC_INCLUDES) -o main.o $(PS)/src/host.cpp
	$(CXX) *.o $(GCC_LIB) -std=c++17 -o host.exe

# $(CXX) $(GCC_FLAGS) $(GCC_INCLUDES) -o aie_control_xrt.o Work2/ps/c_rts/aie_control_xrt.cpp

########################################################

##################################################################################################
# Depending on the TARGET, it'll either generate the PDI for hw_emu or hw.

package2:
	v++ -p -t ${TARGET} \
		-f ${BASE_PLATFORM} \
		--package.defer_aie_run \
		$(XSA) libadf2.a \
		-o a.xclbin
ifeq (${TARGET},hw)
	$(MAKE) sd_card
endif

########################################################

##################################################################################################
# Runs Hw emulation
run_emu:
ifeq (${TARGET},hw_emu)
	$(MAKE) prepare_emu
	./launch_hw_emu.sh -qemu-config $(EDF_COMBINED)/combined.qemuboot.conf \
		-login amd-edf -password amd-edf \
		-run-app "mount /dev/mmcblk0p2 /media; cd /media; ./embedded_exec.sh"
else
	@echo "Hardware build, no emulation executed."
endif

# Copy the EDF QEMU images, then put this design's BOOT.bin, application
# and xclbin into the QEMU SD card image.
prepare_emu: qemu_combined copy_bin insert_image

qemu_combined: guard-YOCTO_ARTIFACTS
	rm -rf $(EDF_COMBINED)
	mkdir -p $(EDF_COMBINED)
	cp -Lf $(YOCTO_ARTIFACTS)/$(QEMU_IMAGES)/combined.qemuboot.conf $(EDF_COMBINED)/
	cp -Lf $(YOCTO_ARTIFACTS)/$(QEMU_IMAGES)/qemu-qspi.bin $(EDF_COMBINED)/
	cp -Lf --sparse=always $(YOCTO_ARTIFACTS)/$(QEMU_IMAGES)/$(WIC_FILE) $(EDF_COMBINED)/
	cp -rLf $(YOCTO_ARTIFACTS)/$(QEMU_IMAGES)/qemu-hw-devicetrees $(EDF_COMBINED)/

copy_bin:
	cp -f $(VPP_BOOT_BIN) $(EDF_COMBINED)/$(BOARD_BOOT_BIN)
	ln -sf $(BOARD_BOOT_BIN) $(EDF_COMBINED)/boot.bin

insert_image: guard-YOCTO_ARTIFACTS
	bash -c '\
	unset LD_LIBRARY_PATH; \
	source $(EDF_SDK)/environment-setup-cortexa72-cortexa53-amd-linux; \
	set -e; \
	wic cp --sector-size=512 $(EDF_COMBINED)/boot.bin $(EDF_COMBINED)/$(WIC_FILE):1; \
	wic cp --sector-size=512 ${FILES_DIR}/embedded_exec.sh $(EDF_COMBINED)/$(WIC_FILE):2; \
	wic cp --sector-size=512 host.exe $(EDF_COMBINED)/$(WIC_FILE):2; \
	wic cp --sector-size=512 a.xclbin $(EDF_COMBINED)/$(WIC_FILE):2'
	@echo "COMPLETE: design files inserted into $(WIC_FILE)."

########################################################




# For TARGET=hw: write this design into the VCK190 EDF platform disk image (sd_card.img)
BOARD_WIC_XZ := $(YOCTO_ARTIFACTS)/versal-vck190-multidomain_edf-platform-disk-image/edf-platform-disk-image-amd-cortexa72-common+versal-vck190-multidomain.rootfs.wic.xz

sd_card: guard-YOCTO_ARTIFACTS
	xz -dc $(BOARD_WIC_XZ) > sd_card.img
	bash -c '\
	unset LD_LIBRARY_PATH; \
	source $(EDF_SDK)/environment-setup-cortexa72-cortexa53-amd-linux; \
	set -e; \
	wic cp --sector-size=512 $(VPP_BOOT_BIN) sd_card.img:1; \
	wic cp --sector-size=512 ${FILES_DIR}/embedded_exec.sh sd_card.img:2; \
	wic cp --sector-size=512 host.exe sd_card.img:2; \
	wic cp --sector-size=512 a.xclbin sd_card.img:2'
	@echo "COMPLETE: sd_card.img created."

clean:
	rm -rf _x v++* $(KERNEL_XO) $(GRAPH_O) $(GRAPH2_O) *.o *.compile_summary* *.xpe xnwOut *.xclbin* *.log *.xsa
	rm -rf Work Work2 *.db *.csv *$(PFM)* *.jou .Xil .AIE_SIM_CMD_LINE_OPTIONS
	rm -rf aiesimulator_output pl_sample*
	rm -rf *.bin *.BIN cfg emu_qemu_scripts launch* *.txt *.sh
	rm -rf sd_card aiesim *.wcfg *.wdb *.bif *.exe *.img  sim temp
	rm -rf .crashReporter baremetal_metadata_package.cpp $(EDF_COMBINED)
