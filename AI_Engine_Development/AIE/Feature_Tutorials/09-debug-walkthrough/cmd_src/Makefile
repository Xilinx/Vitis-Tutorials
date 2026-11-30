#
# Copyright Advanced Micro Devices, Inc.
# SPDX-License-Identifier: MIT

F_PROJ_ROOT ?= $(shell bash -c 'export MK_PATH=$(MK_PATH); echo $${MK_PATH%/AI_Engine_Development/*}')

# EDF (Yocto) artifacts: the application SDK (sysroot and cross-compiler), the
# VCK190 QEMU prebuilt images and the VCK190 platform disk image.
# YOCTO_ARTIFACTS points to the directory that holds them.
YOCTO_ARTIFACTS ?=
EDF_SDK := $(YOCTO_ARTIFACTS)/amd-cortexa72-common_meta-edf-app-sdk/sdk
SYSROOT ?= $(EDF_SDK)/sysroots/cortexa72-cortexa53-amd-linux
SDKTARGETSYSROOT ?= ${SYSROOT}
CXX := $(EDF_SDK)/sysroots/x86_64-amdedfsdk-linux/usr/bin/aarch64-amd-linux/aarch64-amd-linux-g++

# EDF QEMU images, copied into sw/$(EDF_COMBINED) and updated with this design's
# BOOT.bin and application files before emulation
QEMU_IMAGES := amd-cortexa72-common_vck190_qemu_prebuilt
EDF_COMBINED := edf_qemu_images
WIC_FILE := edf-platform-disk-image-amd-cortexa72-common.rootfs.wic.qemu-sd
BOARD_BOOT_BIN := BOOT-versal-vck190-multidomain.bin
VPP_BOOT_BIN := BOOT.bin
# For TARGET=hw: the VCK190 platform disk image that sd_card writes this design into
BOARD_WIC_XZ := $(YOCTO_ARTIFACTS)/versal-vck190-multidomain_edf-platform-disk-image/edf-platform-disk-image-amd-cortexa72-common+versal-vck190-multidomain.rootfs.wic.xz

# Makefile input options
TARGET := hw_emu
PFM := tutorial

# File names and locations
GRAPH := aie/graph.cpp
GRAPH_O := libadf.a

KERNEL := s2mm.cpp mm2s.cpp
KERNEL_XO := pl_kernels/s2mm.xo pl_kernels/mm2s.xo

CONFIG_FILE := system.cfg
EMCONFIG_FILE = emconfig.json

EXECUTABLE = host.exe

PACKAGE_OUT = ./package.$(TARGET)

BASE_PLATFORM ?= ${XILINX_VITIS}/base_platforms/vck190_base/vck190_base.xpfm

# Command-line options
VPP := v++
AIECC := v++ -c --mode aie
AIESIM := aiesimulator
X86SIM := x86simulator
SW_EMU_CMD := ./host_ps_on_x86 a.xclbin
HW_EMU_CMD := ./launch_hw_emu.sh -aie-sim-options ../aiesimulator_output/aiesim_options.txt -add-env AIE_COMPILER_WORKDIR=../Work \
	-qemu-config $(EDF_COMBINED)/combined.qemuboot.conf -login amd-edf -password amd-edf

AIE_INCLUDE_FLAGS := --include "$(XILINX_VITIS)/aietools/include" --include "./aie" --include "./data" --include "./aie/kernels" --include "./"
AIE_FLAGS := $(AIE_INCLUDE_FLAGS) --platform $(BASE_PLATFORM) --work_dir ./Work

AIE_FLAGS += --target hw

VPP_XO_FLAGS := -c --mode hls --platform $(BASE_PLATFORM)

VPP_LINK_FLAGS := -l -t $(TARGET) --platform $(BASE_PLATFORM) $(KERNEL_XO) $(GRAPH_O)  --save-temps -g --config $(CONFIG_FILE) -o $(PFM).xsa
VPP_FLAGS := $(VPP_LINK_FLAGS)

GCC_FLAGS := -Wall -c -g \
	     -std=c++17 \
	     --sysroot=$(SDKTARGETSYSROOT)


GCC_INCLUDES += -I$(SDKTARGETSYSROOT)/usr/include/xrt -I$(SDKTARGETSYSROOT)/usr/include

GCC_LIB := -lxrt_coreutil
GCC_LIB += --sysroot=${SDKTARGETSYSROOT}	

LDCLFLAGS := $(GCC_LIB)

.ONESHELL:
# With .ONESHELL each recipe is one shell script: -e makes any failing line fail the target
.SHELLFLAGS := -ec
.PHONY: clean all kernels aie sim xsa host package run_emu sd_card prepare_emu qemu_combined copy_bin insert_image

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

###

all: kernels aie sim xsa host package
sd_card: all

######################################################
# This step compiles the HLS C kernels and creates the *.xo's 
# which is used as the output and from the *.cpp files.
# Note : hw_emu and hw targets use the Unified CLI command to 
# compile HLS kernels


kernels:
	$(VPP) $(VPP_XO_FLAGS) --config pl_kernels/s2mm.cfg
	$(VPP) $(VPP_XO_FLAGS) --config pl_kernels/mm2s.cfg

aie: $(GRAPH_O)

#AIE or X86 Simulation
sim: $(GRAPH_O)
	$(AIESIM)  --dump-vcd=tutorial --pkg-dir=./Work

#AIE or X86 compilation
$(GRAPH_O): $(GRAPH)
	$(AIECC) $(AIE_FLAGS) $(GRAPH)
	
#####################################################

########################################################
# Once the kernels and graph are generated, you can build
# the hardware part of the design. This creates an xsa
# that will be used to run the design on the platform.
xsa: $(GRAPH_O) $(KERNEL_XO)
	$(VPP) $(VPP_LINK_FLAGS) || (echo "task: [xsa] failed error code: $$?"; exit 1)
	@echo "COMPLETE: .xsa created."
########################################################

############################################################################################################################
# For sw emulation, hw emulation and hardware, compile the PS code and generate the host.exe. This is needed for creating the sd_card.
host: guard-YOCTO_ARTIFACTS
	cd ./sw 
	$(CXX) $(GCC_FLAGS) $(GCC_INCLUDES) -o host.o host.cpp
	$(CXX) *.o $(GCC_LIB) -std=c++17 -o ${EXECUTABLE}
	@echo "COMPLETE: Host application created."
############################################################################################################################

##################################################################################################
package:
	cd ./sw
	v++ -p -t ${TARGET} \
		-f ${BASE_PLATFORM} \
		--package.defer_aie_run \
		../tutorial.xsa ../libadf.a \
		-o a.xclbin
	@echo "COMPLETE: ${TARGET} package created."
ifeq (${TARGET},hw)
# For TARGET=hw: write this design into the VCK190 EDF platform disk image (sw/sd_card.img)
	xz -dc $(BOARD_WIC_XZ) > sd_card.img
	bash -c '\
	unset LD_LIBRARY_PATH; \
	source $(EDF_SDK)/environment-setup-cortexa72-cortexa53-amd-linux; \
	set -e; \
	wic cp --sector-size=512 $(VPP_BOOT_BIN) sd_card.img:1; \
	wic cp --sector-size=512 embedded_exec.sh sd_card.img:2; \
	wic cp --sector-size=512 host.exe sd_card.img:2; \
	wic cp --sector-size=512 a.xclbin sd_card.img:2'
	@echo "COMPLETE: sw/sd_card.img created."
endif


###################################################################################################

#Build the design and then run sw/hw emulation 
run: all run_emu

###########################################################################
run_emu: 

# If the target is for HW_EMU, launch the emulator
ifeq (${TARGET},hw_emu)
	$(MAKE) prepare_emu
	cd ./sw && $(HW_EMU_CMD) -run-app "mount /dev/mmcblk0p2 /media; cd /media; ./embedded_exec.sh"
else
	@echo "Hardware build, no emulation executed."
endif

# Copy the EDF QEMU images, then put this design's BOOT.bin, application
# and xclbin into the QEMU SD card image.
prepare_emu: qemu_combined copy_bin insert_image

qemu_combined: guard-YOCTO_ARTIFACTS
	cd ./sw
	rm -rf $(EDF_COMBINED)
	mkdir -p $(EDF_COMBINED)
	cp -Lf $(YOCTO_ARTIFACTS)/$(QEMU_IMAGES)/combined.qemuboot.conf $(EDF_COMBINED)/
	cp -Lf $(YOCTO_ARTIFACTS)/$(QEMU_IMAGES)/qemu-qspi.bin $(EDF_COMBINED)/
	cp -Lf --sparse=always $(YOCTO_ARTIFACTS)/$(QEMU_IMAGES)/$(WIC_FILE) $(EDF_COMBINED)/
	cp -rLf $(YOCTO_ARTIFACTS)/$(QEMU_IMAGES)/qemu-hw-devicetrees $(EDF_COMBINED)/

copy_bin:
	cd ./sw
	cp -f $(VPP_BOOT_BIN) $(EDF_COMBINED)/$(BOARD_BOOT_BIN)
	ln -sf $(BOARD_BOOT_BIN) $(EDF_COMBINED)/boot.bin

insert_image: guard-YOCTO_ARTIFACTS
	cd ./sw
	bash -c '\
	unset LD_LIBRARY_PATH; \
	source $(EDF_SDK)/environment-setup-cortexa72-cortexa53-amd-linux; \
	set -e; \
	wic cp --sector-size=512 $(EDF_COMBINED)/boot.bin $(EDF_COMBINED)/$(WIC_FILE):1; \
	wic cp --sector-size=512 embedded_exec.sh $(EDF_COMBINED)/$(WIC_FILE):2; \
	wic cp --sector-size=512 host.exe $(EDF_COMBINED)/$(WIC_FILE):2; \
	wic cp --sector-size=512 a.xclbin $(EDF_COMBINED)/$(WIC_FILE):2'
	@echo "COMPLETE: design files inserted into $(WIC_FILE)."

###########################################################################

clean:
	rm -rf _x v++* $(KERNEL_XO) $(GRAPH_O) *.o *.compile_summary* *.xpe xnwOut *.xclbin* *.log *.xsa Work *.db *.csv *$(PFM)* *.jou .Xil
	rm -rf sw/*.log sw/*.xclbin sw/cfg/ sw/launch_hw_emu.sh sw/qemu_dts_files sw/emu_qemu_scripts sw/*.exe sw/_x/ sw/*summary sw/*.o sw/*.elf sw/*.xpe sw/xnwOut sw/Work sw/*.csv sw/*.db sw/*.bin sw/*.BIN sw/*.bif sw/launch_hw_emulator.sh sw/*.txt sw/emulation sw/.Xil ./x86simulator_output
	rm -rf sw/sd_card sw/sd_card.img sw/$(EDF_COMBINED) sw/*.o ./*.exe sw/qeumu* x86simulator_output/ aiesimulator_output/ s2mm/ mm2s/ hls/
