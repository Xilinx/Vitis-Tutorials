
#Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT

TARGET   = hw_emu
ARCH = aie

# EDF SDK configuration (common to both arches)
EDF_SDK := $(YOCTO_ARTIFACTS)/amd-cortexa72-common_meta-edf-app-sdk/sdk
SYSROOT := $(EDF_SDK)/sysroots/cortexa72-cortexa53-amd-linux
CXX := $(EDF_SDK)/sysroots/x86_64-amdedfsdk-linux/usr/bin/aarch64-amd-linux/aarch64-amd-linux-g++
SDKTARGETSYSROOT := $(SYSROOT)

# Platform and board-specific EDF paths
ifeq ($(ARCH), aie)
	PLATFORM ?= ${XILINX_VITIS}/base_platforms/vck190_base/vck190_base.xpfm
	QEMU_IMAGES     := amd-cortexa72-common_vck190_qemu_prebuilt
	QEMU_FLASH_BIN  := qemu-qspi.bin
	BOARD_PREBUILT  := versal-vck190-multidomain_edf-platform-disk-image
	BOARD_BOOT_BIN  := BOOT-versal-vck190-multidomain.bin
	BOARD_WIC_HW    := edf-platform-disk-image-amd-cortexa72-common+versal-vck190-multidomain.rootfs.wic
else ifeq ($(ARCH), aie-ml)
	PLATFORM ?= ${XILINX_VITIS}/base_platforms/vek280_base/vek280_base.xpfm
	QEMU_IMAGES     := amd-cortexa72-common_vek280_qemu_prebuilt
	QEMU_FLASH_BIN  := qemu-ospi.bin
	BOARD_PREBUILT  := versal-vek280-multidomain_edf-platform-disk-image
	BOARD_BOOT_BIN  := BOOT-versal-vek280-multidomain.bin
	BOARD_WIC_HW    := edf-platform-disk-image-amd-cortexa72-common+versal-vek280-multidomain.rootfs.wic
else
$(error ARCH is not supported)
endif

XSA   = aie_base_graph_${TARGET}.xsa
HOST_EXE = host.exe

GRAPH    = aie/graph.cpp
LIBADF   = libadf.a
AIE_CMPL_CMD = v++ -c --mode aie --platform=${PLATFORM} --include="./aie" --work_dir=./Work ${GRAPH} 2>&1 | tee log.txt
AIE_SIM_CMD = aiesimulator --pkg-dir=./Work

# EDF QEMU/WIC configuration
ifeq ($(TARGET),hw_emu)
EDF_COMBINED     := edf_qemu_images
WIC_FILE         := edf-platform-disk-image-amd-cortexa72-common.rootfs.wic.qemu-sd
else
EDF_COMBINED     := edf_sd_card_images
WIC_FILE         := $(BOARD_WIC_HW)
endif
VPP_BOOT_BIN     = BOOT.bin
QEMU_DEFAULT_BIN = $(EDF_COMBINED)/$(BOARD_BOOT_BIN)
WIC_PARTITION      := $(WIC_FILE):2
WIC_BOOT_PARTITION := $(WIC_FILE):1

##########################################################################################################################################################
### DO NOT MODIFY BELOW THIS LINE UNLESS NECESSARY
################################################################################################################################################


XOS      = $(subst .cpp,.xo,$(wildcard pl_kernels/*.cpp))
VCC      = v++
VPP_SPEC =system.cfg
VPP_FLAGS=--save-temps --verbose --config ${VPP_SPEC}
LDCLFLAGS=

.PHONY: all aie aiesim xsa host package run run_hw_emu sd_card clean

###
# Guarding Checks. Do not modify.
###
check_defined = \
	$(strip $(foreach 1,$1, \
		$(call __check_defined,$1,$(strip $(value 2)))))

__check_defined = \
	$(if $(value $1),, \
		$(error Undefined $1$(if $2, ($2))))

guard-CXX:
	$(call check_defined, CXX, Run: environment-setup-cortexa72-cortexa53-amd-linux)

guard-SDKTARGETSYSROOT:
	$(call check_defined, SDKTARGETSYSROOT, Run: environment-setup-cortexa72-cortexa53-amd-linux)

###

all: ${XSA} ${HOST_EXE} package
sd_card: all

ifeq ($(TARGET),hw_emu)
run: all qemu_combined copy_bin insert_image run_hw_emu
else
run: all sd_card_combined copy_bin insert_image
endif

aie: ${LIBADF}
${LIBADF}: ${GRAPH}
	${AIE_CMPL_CMD}

aiesim: ${LIBADF}
	${AIE_SIM_CMD}

xsa: ${XSA}
${XSA}: ${LIBADF} ${VPP_SPEC} ${XOS}
	${VCC} -g -l --platform ${PLATFORM} ${XOS} ${LIBADF} -t ${TARGET} ${VPP_FLAGS} -o $@

kernels: ${XOS}
${XOS}:
	$(MAKE) -C pl_kernels/ PLATFORM=${PLATFORM}

host: guard-CXX guard-SDKTARGETSYSROOT ${HOST_EXE}
${HOST_EXE}: sw/*.cpp
	$(MAKE) -C sw/

package: package_${TARGET}
package_${TARGET}: ${LIBADF} ${XSA} ${HOST_EXE}
	${VCC} -p -t ${TARGET} -f ${PLATFORM} \
		--package.defer_aie_run \
		--package.sd_file embedded_exec.sh \
		--package.sd_file ${HOST_EXE} \
		${XSA} ${LIBADF} \
		-o a.xclbin

qemu_combined:
	rm -rf $(EDF_COMBINED)
	mkdir -p $(EDF_COMBINED)
	cp -Lf $(YOCTO_ARTIFACTS)/$(QEMU_IMAGES)/combined.qemuboot.conf $(EDF_COMBINED)/
	cp -Lf $(YOCTO_ARTIFACTS)/$(QEMU_IMAGES)/$(QEMU_FLASH_BIN) $(EDF_COMBINED)/
	cp -Lf $(YOCTO_ARTIFACTS)/$(QEMU_IMAGES)/$(WIC_FILE) $(EDF_COMBINED)/
	cp -rLf $(YOCTO_ARTIFACTS)/$(QEMU_IMAGES)/qemu-hw-devicetrees $(EDF_COMBINED)/

copy_bin:
	rm -f $(QEMU_DEFAULT_BIN)
	cp $(VPP_BOOT_BIN) $(QEMU_DEFAULT_BIN)
	rm -f $(EDF_COMBINED)/boot.bin
	ln -sf $(BOARD_BOOT_BIN) $(EDF_COMBINED)/boot.bin

insert_image:
	bash -c '\
	unset LD_LIBRARY_PATH; \
	source $(YOCTO_ARTIFACTS)/amd-cortexa72-common_meta-edf-app-sdk/sdk/environment-setup-cortexa72-cortexa53-amd-linux; \
	wic cp --sector-size=512 $(EDF_COMBINED)/boot.bin $(EDF_COMBINED)/$(WIC_BOOT_PARTITION); \
	wic cp --sector-size=512 embedded_exec.sh $(EDF_COMBINED)/$(WIC_PARTITION); \
	wic cp --sector-size=512 $(HOST_EXE) $(EDF_COMBINED)/$(WIC_PARTITION); \
	wic cp --sector-size=512 a.xclbin $(EDF_COMBINED)/$(WIC_PARTITION); \
	echo "Images inserted into $(WIC_FILE)"'

sd_card_combined:
	rm -rf $(EDF_COMBINED)
	mkdir -p $(EDF_COMBINED)
	xz -dc $(YOCTO_ARTIFACTS)/$(BOARD_PREBUILT)/edf-platform-disk-image-amd-cortexa72-common*multidomain*.wic.xz > $(EDF_COMBINED)/$(WIC_FILE)

run_hw_emu:
	./launch_hw_emu.sh \
		-qemu-config $(EDF_COMBINED)/combined.qemuboot.conf \
		-login "amd-edf" -password "amd-edf" \
		-run-app "mount /dev/mmcblk0p2 /media; cd /media; ./embedded_exec.sh"

clean:
	rm -rf _x v++_* ${XOS} ${OS} ${LIBADF} *.o.* *.o *.xpe *.xo.* \
	       *.xclbin* *.xsa *.log *.jou xnwOut Work Map_Report.csv \
	       ilpProblem* sol.db drivers .Xil aiesimu* x86simu* \
	       edf_qemu_images edf_sd_card_images
	$(MAKE) -C pl_kernels clean
	$(MAKE) -C sw clean
