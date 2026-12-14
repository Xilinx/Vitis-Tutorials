# /*
# Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
# */

# Makefile input options
TARGET := hw_emu
PFM := tutorial

# File names and locations
GRAPH := aie/graph.cpp
GRAPH_O := libadf.a
AIE_SRCS := $(wildcard aie/*.cpp aie/*.h aie/kernels/*.cpp aie/kernels/*.h \
	aie/kernels/*/*.cc aie/kernels/*/*.cpp aie/kernels/*/*.h)
AIESIM_OUT := aiesimulator_output/default.aierun_summary
# hw_emu must NOT reuse aiesimulator --profile options (AIE_PROFILE pulls missing *_dbg.so)
HW_EMU_AIESIM_OPTIONS := aiesim_options_hw_emu.txt

KERNEL := s2mm.cpp mm2s.cpp
KERNEL_XO := pl_kernels/s2mm.xo pl_kernels/mm2s.xo

CONFIG_FILE := system.cfg

EXECUTABLE = host.exe
export XCLBIN := a.xclbin
# Target-specific link/package outputs so hw and hw_emu do not clobber each other
FIXED_XSA := $(PFM).$(TARGET).xsa

VERSAL_VITIS_PLATFORM      = vck190_base
VITIS_PLATFORM_DIR         = ${PLATFORM_REPO_PATHS}/${VERSAL_VITIS_PLATFORM}
# Prefer extensible .xsa over deprecated .xpfm (v++ 82-12547).
# Link/package use the TARGET-specific XSA; HLS/AIE compile only accept -t hw.
BASE_PLATFORM              = ${VITIS_PLATFORM_DIR}/${TARGET}/${TARGET}.xsa
HW_PLATFORM                = ${VITIS_PLATFORM_DIR}/hw/hw.xsa

# EDF / Yocto artifacts (VCK190)
export SYSROOT ?= ${YOCTO_ARTIFACTS}/amd-cortexa72-common_meta-edf-app-sdk/sdk/sysroots/cortexa72-cortexa53-amd-linux
GCC ?= ${YOCTO_ARTIFACTS}/amd-cortexa72-common_meta-edf-app-sdk/sdk/sysroots/x86_64-amdedfsdk-linux/usr/bin/aarch64-amd-linux/aarch64-amd-linux-g++

export SD_CARD := $(abspath ./package.$(TARGET))
export BUILD_DIR := .
export PS_EXE := $(abspath ./sw/${EXECUTABLE})
export EMBD_EXC := $(abspath ./sw/embedded_exec.sh)
export TOP_DIR := $(abspath .)

ifeq (${TARGET},hw_emu)
export EDF_COMBINED := edf_qemu_images
else
export EDF_COMBINED := edf_sd_card_images
endif

export QEMU_IMAGES := amd-cortexa72-common_vck190_qemu_prebuilt
export VCK190_PREBUILT := versal-vck190-multidomain_edf-platform-disk-image

export VPP_BOOT_BIN := ${SD_CARD}/BOOT.bin
export QEMU_DEFAULT_BIN := ${EDF_COMBINED}/BOOT-versal-vck190-multidomain.bin

ifeq (${TARGET},hw_emu)
export WIC_FILE := edf-platform-disk-image-amd-cortexa72-common.rootfs.wic.qemu-sd
else
export WIC_FILE := edf-platform-disk-image-amd-cortexa72-common+versal-vck190-multidomain.rootfs.wic
endif

export WIC_PARTITION := $(WIC_FILE):2
export WIC_BOOT_PARTITION := $(WIC_FILE):1

# Command-line options
VPP := v++
AIECC := v++ -c --mode aie
AIESIM := aiesimulator

AIE_INCLUDE_FLAGS := --include "$(XILINX_VITIS)/aietools/include" --include "./aie" --include "./data" --include "./aie/kernels" --include "./" --aie.xlopt=0
AIE_FLAGS := $(AIE_INCLUDE_FLAGS) --platform $(HW_PLATFORM) --work_dir ./Work

AIE_FLAGS += --target hw

# v++ --mode hls only accepts -t hw|x86 (not hw_emu)
VPP_XO_FLAGS := -c --mode hls -t hw --platform $(HW_PLATFORM)

VPP_LINK_FLAGS := -l -t $(TARGET) --platform $(BASE_PLATFORM) $(KERNEL_XO) $(GRAPH_O) --save-temps -g --config $(CONFIG_FILE) -o $(FIXED_XSA)

GCC_FLAGS := -Wall -c \
	     -std=c++17 -Wno-int-to-pointer-cast --sysroot=${SYSROOT}

GCC_INCLUDES := -I$(SYSROOT)/usr/include/xrt -I$(SYSROOT)/usr/include

GCC_LIB := -lxrt_coreutil -L$(SYSROOT)/usr/lib --sysroot=${SYSROOT}

# .ONESHELL runs each recipe in one shell; -e stops on the first failing command
# (otherwise a later echo/cp can hide an earlier v++/g++ failure and make continues).
SHELL := /bin/bash
.SHELLFLAGS := -euc
.ONESHELL:
.PHONY: clean all kernels aie sim xsa host package qemu_combined sd_card_combined copy_bin copy_wic run_emu run_test sd_card aiesim_options embedded_exec

###
# Guarding Checks. Do not modify.
###
check_defined = \
	$(strip $(foreach 1,$1, \
		$(call __check_defined,$1,$(strip $(value 2)))))

__check_defined = \
	$(if $(value $1),, \
		$(error Undefined $1$(if $2, ($2))))

###

ifeq (${TARGET},hw_emu)
all: kernels aie sim xsa host package qemu_combined copy_bin copy_wic
else
all: kernels aie xsa host package sd_card_combined copy_wic
endif
sd_card: all

######################################################
# This step compiles the HLS C kernels and creates the *.xo's
# which is used as the output and from the *.cpp files.
# Note : hw_emu and hw targets use the Unified CLI command to
# compile HLS kernels. File rules avoid rebuild when up to date.

kernels: $(KERNEL_XO)

pl_kernels/s2mm.xo: pl_kernels/s2mm.cpp pl_kernels/s2mm.cfg
	$(call check_defined, PLATFORM_REPO_PATHS, Set to $$XILINX_VITIS/base_platforms for vck190_base)
	$(VPP) $(VPP_XO_FLAGS) --config pl_kernels/s2mm.cfg

pl_kernels/mm2s.xo: pl_kernels/mm2s.cpp pl_kernels/mm2s.cfg
	$(call check_defined, PLATFORM_REPO_PATHS, Set to $$XILINX_VITIS/base_platforms for vck190_base)
	$(VPP) $(VPP_XO_FLAGS) --config pl_kernels/mm2s.cfg


aie: $(GRAPH_O)

#AIE or X86 Simulation (skip when libadf.a / prior sim outputs are up to date)
sim: $(AIESIM_OUT)

$(AIESIM_OUT): $(GRAPH_O)
	$(AIESIM) --profile --dump-vcd=tutorial --pkg-dir=./Work

#AIE or X86 compilation
$(GRAPH_O): $(GRAPH) $(AIE_SRCS)
	$(AIECC) $(AIE_FLAGS) $(GRAPH)
#####################################################

########################################################
# Once the kernels and graph are generated, you can build
# the hardware part of the design. This creates an xsa
# that will be used to run the design on the platform.
xsa: $(FIXED_XSA)

$(FIXED_XSA): $(GRAPH_O) $(KERNEL_XO) $(CONFIG_FILE)
	$(call check_defined, PLATFORM_REPO_PATHS, Set to $$XILINX_VITIS/base_platforms for vck190_base)
	$(VPP) $(VPP_LINK_FLAGS)
	@echo "COMPLETE: .xsa created."
########################################################

############################################################################################################################
# Compile the PS host application against the EDF sysroot.
host: sw/$(EXECUTABLE)

sw/$(EXECUTABLE): sw/host.cpp sw/data.h
	$(call check_defined, YOCTO_ARTIFACTS, Set to your yocto_artifacts directory with EDF SDK/QEMU/WIC prebuilts)
	cd ./sw
	$(GCC) $(GCC_FLAGS) $(GCC_INCLUDES) -o host.o host.cpp
	$(GCC) *.o $(GCC_LIB) -std=c++17 -o ${EXECUTABLE}
	@echo "COMPLETE: Host application created."
############################################################################################################################

##################################################################################################
# Lean EDF package: produces BOOT.bin + xclbin. Linux rootfs comes from prebuilt WIC images.
# Use the linked fixed XSA, not the extensible platform XSA.
package: ${SD_CARD}/${XCLBIN}

${SD_CARD}/${XCLBIN}: $(FIXED_XSA) $(GRAPH_O) sw/$(EXECUTABLE)
	$(call check_defined, PLATFORM_REPO_PATHS, Set to $$XILINX_VITIS/base_platforms for vck190_base)
	mkdir -p ${SD_CARD}
	$(VPP) -p -t ${TARGET} \
		-f $(FIXED_XSA) \
		--package.out_dir ${SD_CARD} \
		--package.boot_mode=sd \
		--package.defer_aie_run \
		$(GRAPH_O) \
		-o ${SD_CARD}/${XCLBIN}
	@echo "COMPLETE: EDF package created."

###################################################################################################

qemu_combined:
	$(call check_defined, YOCTO_ARTIFACTS, Set to your yocto_artifacts directory with EDF SDK/QEMU/WIC prebuilts)
	rm -rf ${EDF_COMBINED}
	mkdir -p ${EDF_COMBINED}
	cp -Lf ${YOCTO_ARTIFACTS}/${QEMU_IMAGES}/combined.qemuboot.conf ${EDF_COMBINED}/
	cp -Lf ${YOCTO_ARTIFACTS}/${QEMU_IMAGES}/qemu-qspi.bin ${EDF_COMBINED}/
	cp -Lf ${YOCTO_ARTIFACTS}/${QEMU_IMAGES}/${WIC_FILE} ${EDF_COMBINED}/
	cp -rLf ${YOCTO_ARTIFACTS}/${QEMU_IMAGES}/qemu-hw-devicetrees ${EDF_COMBINED}/

sd_card_combined:
	$(call check_defined, YOCTO_ARTIFACTS, Set to your yocto_artifacts directory with EDF SDK/QEMU/WIC prebuilts)
	rm -rf ${EDF_COMBINED}
	mkdir -p ${EDF_COMBINED}
	xz -dc ${YOCTO_ARTIFACTS}/${VCK190_PREBUILT}/edf-platform-disk-image-amd-cortexa72-common*vck190-multidomain*.wic.xz > ${EDF_COMBINED}/${WIC_FILE}

# Guest run script: XCL_EMULATION_MODE is required in qemu or xrt::device(0) fails.
# Always regenerate so TARGET=hw_emu vs hw stays correct.
embedded_exec:
	rm -f sw/embedded_exec.sh
	echo '#!/bin/bash' > sw/embedded_exec.sh
	echo 'export XILINX_XRT=/usr' >> sw/embedded_exec.sh
ifeq (${TARGET},hw_emu)
	echo 'export XCL_EMULATION_MODE=hw_emu' >> sw/embedded_exec.sh
endif
	echo 'for i in $$(seq 1 60); do' >> sw/embedded_exec.sh
	echo '    ls /dev/dri/renderD* 2>/dev/null && break' >> sw/embedded_exec.sh
	echo '    sleep 1' >> sw/embedded_exec.sh
	echo 'done' >> sw/embedded_exec.sh
	echo 'if ! ls /dev/dri/renderD* >/dev/null 2>&1; then' >> sw/embedded_exec.sh
	echo '    echo "ERROR: DRM device not ready after 60s"' >> sw/embedded_exec.sh
	echo '    exit 1' >> sw/embedded_exec.sh
	echo 'fi' >> sw/embedded_exec.sh
	echo './host.exe a.xclbin' >> sw/embedded_exec.sh
	echo 'return_code=$$?' >> sw/embedded_exec.sh
	echo 'if [ $$return_code -ne 0 ]; then' >> sw/embedded_exec.sh
	echo '    echo "ERROR: Embedded host run failed, RC=$$return_code"' >> sw/embedded_exec.sh
	echo '    exit $$return_code' >> sw/embedded_exec.sh
	echo 'fi' >> sw/embedded_exec.sh
	echo 'echo "INFO: Embedded host run completed."' >> sw/embedded_exec.sh
	chmod 755 sw/embedded_exec.sh

copy_bin: package
	rm -f ${QEMU_DEFAULT_BIN}
	cp ${VPP_BOOT_BIN} ${QEMU_DEFAULT_BIN}
	@echo "Refreshing boot.bin symlink so wic cp + runqemu pick up the new BOOT.bin"
	rm -f ${EDF_COMBINED}/boot.bin
	ln -sf BOOT-versal-vck190-multidomain.bin ${EDF_COMBINED}/boot.bin

copy_wic: embedded_exec
	./run_copy_wic.sh

#Build the design and then run hw emulation
run: all run_emu

#Run on hardware board (called by CI vitis_hw_run)
run_test:
ifeq ($(TARGET),hw)
	@echo "Run on hardware board - follow instructions in README.md"
endif

###########################################################################
# hw_emu aiesim options: AIE_PKG_DIR only. Do not pass AIE_PROFILE/AIE_DUMP_VCD
# from aiesimulator --profile (enables *_dbg.so which is not shipped).
aiesim_options: $(HW_EMU_AIESIM_OPTIONS)

$(HW_EMU_AIESIM_OPTIONS): $(GRAPH_O)
	rm -f $@
	echo "AIE_PKG_DIR=$(abspath ./Work)" > $@

run_emu: aiesim_options
ifeq (${TARGET},hw_emu)
	cd ${SD_CARD}
	./launch_hw_emu.sh \
		-qemu-config ${TOP_DIR}/${EDF_COMBINED}/combined.qemuboot.conf \
		-login "amd-edf" -password "amd-edf" \
		-aie-sim-options ${TOP_DIR}/$(HW_EMU_AIESIM_OPTIONS) \
		-run-app " mount /dev/mmcblk0p2 /media; cd /media; ./embedded_exec.sh"
else
	@echo "Hardware build, no emulation executed."
endif

###########################################################################

clean:
	rm -rf _x v++* $(KERNEL_XO) $(GRAPH_O) *.o *.compile_summary* *.xpe xnwOut *.xclbin* *.log *.xsa Work *.db *.csv *$(PFM)* *.jou .Xil
	rm -rf sw/*.log sw/*.xclbin sw/cfg/ sw/launch_hw_emu.sh sw/qemu_dts_files sw/emu_qemu_scripts sw/*.exe sw/_x/ sw/*summary sw/*.o sw/*.elf sw/*.xpe sw/xnwOut sw/Work sw/*.csv sw/*.db sw/*.bin sw/*.BIN sw/*.bif sw/launch_hw_emulator.sh sw/*.txt sw/emulation sw/.Xil ./x86simulator_output
	rm -rf sw/sd_card sw/sd_card.img sw/*.o ./*.exe sw/qeumu* x86simulator_output/ aiesimulator_output/ s2mm/ mm2s/ hls/
	rm -rf package package.hw package.hw_emu edf_qemu_images edf_sd_card_images $(HW_EMU_AIESIM_OPTIONS) $(PFM).hw.xsa $(PFM).hw_emu.xsa
