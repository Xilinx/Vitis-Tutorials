#
# Copyright (C) 2025-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#
# Author: Mark Rollins

TARGET                ?= hw_emu
DUT                   := device8
SYSTEM_CFG            := system.cfg
IP_DIR                := $(abspath ../aie/sar_top_8engine)
STIM_DIR              := $(abspath ../aie/sar_top_1engine)
XO                    := ../hls/image_buffer_8engine/image_buffer_8engine_wrapper.xo
GRAPH_O               := ${IP_DIR}/libadf.a
XSA                   := my.xsa
SD_CARD           := $(abspath ../package8)

STIMULUS_IO           := ${STIM_DIR}/data/antenna_coord_data.txt \
                         ${STIM_DIR}/data/pulse_data.txt \
                         ${STIM_DIR}/data/R0_range_data.txt \
			 ${STIM_DIR}/data/vfs_imA_raw_2_pulses.txt \
			 ${STIM_DIR}/data/vfs_imA_raw_586_pulses.txt

APP_EXE          := host.exe
APP_SRC          := host.cpp
APP_SRC_CTRL     := ${IP_DIR}/Work/ps/c_rts/aie_control_xrt.cpp

ifeq (${TARGET},hw_emu)
	BUILD        := build_emu
	PACKAGE_OPT  := --advanced.param package.enableEdfHwEmu=1
	EDF_COMBINED := edf_qemu_images
	WIC_FILE     := edf-platform-disk-image-amd-cortexa72-common.rootfs.wic.qemu-sd
else
	BUILD        := build_hw
	EDF_COMBINED := edf_sd_card_images
	WIC_FILE     := edf-platform-disk-image-amd-cortexa72-common+versal-vck190-multidomain.rootfs.wic
endif

export QEMU_IMAGES	      := amd-cortexa72-common_vck190_qemu_prebuilt
export VCK190_PREBUILT    := versal-vck190-multidomain_edf-platform-disk-image
export VPP_BOOT_BIN       := ${SD_CARD}/BOOT.bin
export QEMU_DEFAULT_BIN   := ${EDF_COMBINED}/BOOT-versal-vck190-multidomain.bin
export XCLBIN             := ${DUT}.xclbin
export WIC_PARTITION      := $(WIC_FILE):2
export WIC_BOOT_PARTITION := $(WIC_FILE):1

# ------------------------------------------------------------
# Host Compile
# ------------------------------------------------------------

GCC              ?= ${YOCTO_ARTIFACTS}/amd-cortexa72-common_meta-edf-app-sdk/sdk/sysroots/x86_64-amdedfsdk-linux/usr/bin/aarch64-amd-linux/aarch64-amd-linux-g++

GCC_INCLUDES     := -I${SYSROOT}/usr/include \
                    -I${SYSROOT}/usr/include/xrt \
                    -I${SYSROOT}/usr/include/xaiengine \
                    -I${XILINX_VITIS}/aietools/include \
	            -I${DSPLIB_ROOT}/L2/include/aie \
	            -I${DSPLIB_ROOT}/L1/include/aie \
	            -I${DSPLIB_ROOT}/L1/src/aie \
                    -I../aie/sar_top_8engine \
                    -I../aie/sar_top_1engine \
                    -I../aie/sar_engine \
                    -I../aie/ifft2k_async \
                    -I../aie/range_gen \
                    -I../aie/diff3dsq \
                    -I../aie/sqrt_lib \
                    -I../aie/dR_comp \
                    -I../aie/fmod_floor \
                    -I../aie/expjx \
                    -I../aie/cos_lib \
                    -I../aie/sin_lib \
                    -I../aie/bp_update \
                    -I../aie/interp1

GCC_C_FLAGS      := -O -Wall -std=c++17 -DXAIE_DEBUG -D__AIE_ARCH__=10\
                    -pthread \
                    --sysroot=${SYSROOT}

GCC_L_FLAGS      := -L$(SYSROOT)/usr/lib \
                    -L${XILINX_VITIS}/aietools/lib/aarch64.o \
                    -ladf_api_xrt -lxaiengine -lxrt_core -lxrt_coreutil \
                    --sysroot=$(SYSROOT)

# ------------------------------------------------------------
# Host Application Build
# ------------------------------------------------------------

# Vitis settings64.sh sets LD_LIBRARY_PATH, which makes the Yocto SDK
# g++ load the host glibc instead of the SDK's.
${APP_EXE}:	${APP_SRC_CTRL} ${SYSROOT} ${APP_SRC}
	unset LD_LIBRARY_PATH; ${GCC} ${GCC_C_FLAGS} ${APP_SRC} ${APP_SRC_CTRL} ${GCC_INCLUDES} ${GCC_L_FLAGS} -o ${APP_EXE}

# ------------------------------------------------------------
# Build device
# ------------------------------------------------------------

ifeq ($(TARGET),hw_emu)
all:	t_vpp_link t_host t_vpp_package t_qemu_combined t_copy_bin t_copy_wic
else
all:	t_vpp_link t_host t_vpp_package t_sd_card_combined t_copy_wic
endif

# Main Steps:
t_vpp_link:			${BUILD}/${XSA}
t_host:				${APP_EXE}
t_vpp_package:		${SD_CARD}
t_qemu_combined:	${SD_CARD}
t_copy_bin:			${SD_CARD}
t_copy_wic:			${SD_CARD}
t_sd_card_combined:	${SD_CARD}

# Perform Vitis link:
${BUILD}/${XSA}:
	/bin/rm -rf ${BUILD}; mkdir ${BUILD}; \
	cd ${BUILD} && \
	v++ --link --debug --save-temps \
	--target ${TARGET} \
	--platform ${PLATFORM} \
	--config ../${SYSTEM_CFG} \
	$(addprefix ../,${XO}) \
	${GRAPH_O} \
	--output ${XSA} \
	2>&1 | tee vpp_link.log

# Create SD Card:
${SD_CARD}:
	cd ${BUILD} && \
	v++ --package --debug --save-temps ${PACKAGE_OPT} \
	--output ${SD_CARD}/${XCLBIN} \
	--platform ${PLATFORM} \
	--target ${TARGET} \
	--package.out_dir ${SD_CARD} \
	--package.boot_mode=sd \
	--package.defer_aie_run \
	${GRAPH_O} \
	${XSA} \
	2>&1 | tee vpp_pack.log

# QEMU Combined:
t_qemu_combined:
	/bin/rm -rf ${EDF_COMBINED}; mkdir ${EDF_COMBINED}
	cp -Lf ${YOCTO_ARTIFACTS}/${QEMU_IMAGES}/combined.qemuboot.conf ${EDF_COMBINED}/
	cp -Lf ${YOCTO_ARTIFACTS}/${QEMU_IMAGES}/qemu-qspi.bin ${EDF_COMBINED}/
	cp -Lf ${YOCTO_ARTIFACTS}/${QEMU_IMAGES}/${WIC_FILE} ${EDF_COMBINED}/
	cp -rLf ${YOCTO_ARTIFACTS}/${QEMU_IMAGES}/qemu-hw-devicetrees ${EDF_COMBINED}/

# Copy binaries
t_copy_bin:
	rm -f ${QEMU_DEFAULT_BIN}
	cp ${VPP_BOOT_BIN} ${QEMU_DEFAULT_BIN}
	echo "Refreshing boot.bin symlink so wic cp + runqemu pick up the new BOOT.bin"
	rm -f ${EDF_COMBINED}/boot.bin
	ln -sf BOOT-versal-vck190-multidomain.bin ${EDF_COMBINED}/boot.bin

# Copy WIC:
t_copy_wic:
	unset LD_LIBRARY_PATH && source ${YOCTO_ENV}; \
	wic cp --sector-size=512 ${SD_CARD}/BOOT.bin         ${EDF_COMBINED}/${WIC_BOOT_PARTITION}; \
	wic cp --sector-size=512 embedded_exec_emu.sh        ${EDF_COMBINED}/${WIC_PARTITION}; \
	wic cp --sector-size=512 ${APP_EXE}                  ${EDF_COMBINED}/${WIC_PARTITION}; \
	wic cp --sector-size=512 ${SD_CARD}/${XCLBIN}        ${EDF_COMBINED}/${WIC_PARTITION}; \
	for f in ${STIMULUS_IO}; do \
		wic cp --sector-size=512 $$f ${EDF_COMBINED}/${WIC_PARTITION}; \
	done

# Combined SD Card:
t_sd_card_combined:
	rm -rf ${EDF_COMBINED}
	mkdir ${EDF_COMBINED}
	xz -dc ${YOCTO_ARTIFACTS}/${VCK190_PREBUILT}/edf-platform-disk-image-amd-cortexa72-common*vck190-multidomain*.wic.xz > ${EDF_COMBINED}/${WIC_FILE}

run_emu: ${SD_CARD}
	cd ${SD_CARD} && ./launch_hw_emu.sh \
	-qemu-config ../${DUT}/${EDF_COMBINED}/combined.qemuboot.conf \
	-login "amd-edf" -password "amd-edf" \
	-run-app " mount /dev/mmcblk0p2 /media; cd /media; ./embedded_exec_emu.sh"

clean:
	/bin/rm -rf ${SD_CARD} ${BUILD} *.o ${APP_EXE} ${EDF_COMBINED} vpp_pack.log
