#
# Copyright (C) 2024-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#
# Author: Chandra Sekar Balakrishnan

ECHO					:= @echo

QEMU_PREBUILT			:= amd-cortexa78-mali-common_vek385revb_qemu_prebuilt
export VEK385_PREBUILT	:= ${YOCTO_ARTIFACTS}/amd-cortexa78-mali-common_edf-platform-disk-image/edf-platform-disk-image-amd-cortexa78-mali-common.rootfs.wic.xz
export EDF_COMBINED		:= base_camp_images

export DUT				= dut
export XCLBIN			= ${DUT}.xclbin

TARGET					?= hw

# Platform Selection...
EXTENSIBLE_XSA				= ${VITIS_PLATFORM_DIR}/${TARGET}/${TARGET}.xsa

# The QEMU prebuilt ships the UFS image (4096-byte sectors); the board boots the
# plain SD image (512-byte sectors). parted cannot read either partition table at
# the other sector size, so both names must track ${TARGET}.
ifeq (${TARGET},hw)
  export WIC_FILE		:= edf-platform-disk-image-amd-cortexa78-mali-common.rootfs.wic
  export WIC_SECTORSZ	:= 512
else
  export WIC_FILE		:= edf-platform-disk-image-amd-cortexa78-mali-common.rootfs.wic.ufs
  export WIC_SECTORSZ	:= 4096
endif
export WIC_PARTITION	:= ${WIC_FILE}:2

export TOP_DIR			:= $(abspath ../)
IP_DIR					:= ${TOP_DIR}/aie_ml
export DATA_DIR			:= ${TOP_DIR}/aie_ml


GRAPH_O					:= ${IP_DIR}/libadf.a
FIXED_XSA					:= my.xsa
# STIMULUS_IO          	:= ${DATA_DIR}/input_sig_i.h ${DATA_DIR}/del_i_optimized.txt ${DATA_DIR}/sig_o.txt
#export XRT_INI			:= ${TOP_DIR}/vitis/xrt.ini
export APP_EXE			:= ${TOP_DIR}/ps_apps/hw_emu/host.exe

export SD_CARD			:= $(abspath ../package)
export BUILD_DIR		:= build_${TARGET}

export EMBD_EXC       := embedded_exec.sh
SYSTEM_CFG				:= system.cfg

export VPP_BOOT_BIN     := ${SD_CARD}/BOOT.bin
export QEMU_DEFAULT_BIN := ${EDF_COMBINED}/BOOT-versal-2ve-2vm-vek385-revb-multidomain.bin
export QEMU_OSPI        := ${EDF_COMBINED}/qemu-ospi.bin

.PHONY: clean all

help::
	$(ECHO) "Makefile Usage:"
	$(ECHO) "  make all"
	$(ECHO) "      Command to generate the sd_card in this design, including platform/petalinux/ip/ps_apps"
	$(ECHO) ""
	$(ECHO) "  make clean"
	$(ECHO) "      Command to remove all the generated files."

ifeq (${TARGET},hw)
  all:	${SD_CARD} sd_card_combined copy_wic
else
  all:	${SD_CARD} qemu_combined copy_bin copy_wic run_emu
endif

${BUILD_DIR}:
	mkdir ${BUILD_DIR}

${BUILD_DIR}/${FIXED_XSA}: ${BUILD_DIR} ${GRAPH_O} ${SYSTEM_CFG}
	cd ${BUILD_DIR} && \
		v++ --link --debug --save-temps \
			--target ${TARGET} \
			--platform ${EXTENSIBLE_XSA} \
			$(addprefix --config ../, ${SYSTEM_CFG}) \
			${GRAPH_O} \
			--output ${FIXED_XSA} \
			2>&1 | tee vpp_link.log

${EMBD_EXC}:
	@echo "#!/bin/bash"                                                                        >> ${EMBD_EXC}
	@echo "#"                                                                                  >> ${EMBD_EXC}
	@echo "# Copyright (C) 2024-2026, Advanced Micro Devices, Inc. All rights reserved."            >> ${EMBD_EXC}
	@echo "# SPDX-License-Identifier: MIT"                                                     >> ${EMBD_EXC}
	@echo "#"                                                                                  >> ${EMBD_EXC}
	@echo ""                                                                                   >> ${EMBD_EXC}
ifeq ("$(TARGET)","hw_emu")
	@echo "export XCL_EMULATION_MODE=hw_emu"                                                   >> ${EMBD_EXC}
endif
	@echo 'echo "INFO: Load the pdi and dtbo using fpgautil"'                                  >> ${EMBD_EXC}
	@echo "fpgautil -b ${DUT}.pdi -o ${DUT}.dtbo"                                              >> ${EMBD_EXC}
	@echo ""                                                                                   >> ${EMBD_EXC}
	@echo "# Timing race might occur in hardware"                                              >> ${EMBD_EXC}
	@echo "# Wait for ZOCL DRM device readiness see https://adaptivesupport.amd.com/s/article/000041020?language=en_US" >> ${EMBD_EXC}
	@echo 'for i in $$(seq 1 60); do'                                                          >> ${EMBD_EXC}
	@echo '    ls /dev/dri/renderD* 2>/dev/null && break'                                      >> ${EMBD_EXC}
	@echo '    sleep 1'                                                                        >> ${EMBD_EXC}
	@echo 'done'                                                                               >> ${EMBD_EXC}
	@echo 'if ! ls /dev/dri/renderD* >/dev/null 2>&1; then'                                    >> ${EMBD_EXC}
	@echo '    echo "ERROR: DRM device not ready after 60s"'                                   >> ${EMBD_EXC}
	@echo '    exit 1'                                                                         >> ${EMBD_EXC}
	@echo 'fi'                                                                                 >> ${EMBD_EXC}
	@echo ""                                                                                   >> ${EMBD_EXC}
	@echo "./host.exe ${DUT}.xclbin"                                                           >> ${EMBD_EXC}
	@echo 'return_code=$$?'                                                                    >> ${EMBD_EXC}
	@echo 'if [ $$return_code -ne 0 ]; then'                                                   >> ${EMBD_EXC}
	@echo '	echo "ERROR: Embedded host run failed, RC=$$return_code"'                          >> ${EMBD_EXC}
	@echo 'fi'                                                                                 >> ${EMBD_EXC}
	@echo echo '"INFO: Embedded host run completed."'                                          >> ${EMBD_EXC}
	chmod 755 ${EMBD_EXC}

${SD_CARD}: ${BUILD_DIR}/${FIXED_XSA} ${APP_EXE} ${EMBD_EXC}
	cd ${BUILD_DIR} && v++ -p -s -t ${TARGET} -f ${FIXED_XSA} --package.out_dir ${SD_CARD} --package.defer_aie_run ${GRAPH_O} -o ${XCLBIN} 2>&1 | tee vpp_pack.log

ifeq (${TARGET},hw)
	cp -rf ${BUILD_DIR}/${DUT}.xclbin ${SD_CARD}/.
	cp -rf ${EMBD_EXC} ${SD_CARD}/.
	cp -rf ${APP_EXE} ${SD_CARD}/.
endif

${VEK385_PREBUILT}:
	@echo "ERROR: missing WIC prebuilt file $@"
	@echo "download the VEK385 wic prebuilt image edf-platform-disk-image-amd-cortexa78-mali-common.rootfs.wic"

qemu_combined:
	rm -rf ${EDF_COMBINED}; \
	mkdir -p ${EDF_COMBINED}; \
	cp -prf ${YOCTO_ARTIFACTS}/${QEMU_PREBUILT}/* ${EDF_COMBINED}/.

sd_card_combined: ${VEK385_PREBUILT}
	rm -rf ${EDF_COMBINED}; \
	mkdir -p ${EDF_COMBINED}; \
	cp ${VPP_BOOT_BIN} ${EDF_COMBINED}; \
	echo "Extracting ..."
	xz -dc ${VEK385_PREBUILT} > ${EDF_COMBINED}/${WIC_FILE}

copy_bin:
	rm -f ${QEMU_DEFAULT_BIN}
	cp ${VPP_BOOT_BIN} ${QEMU_DEFAULT_BIN}
	dd if=${VPP_BOOT_BIN} of=${QEMU_OSPI} bs=4096 conv=notrunc status=none

copy_wic:
	cd ${TOP_DIR}/vitis && ./run_copy_wic.sh

run_emu:
	cd ../package && ./launch_hw_emu.sh -qemu-config ../vitis/${EDF_COMBINED}/combined.qemuboot.conf -login "amd-edf" -password "amd-edf" -run-app " mount /dev/sda2 /media; cd /media; ./embedded_exec.sh"

clean:
	rm -rf ${SD_CARD} ${BUILD_DIR} _x ${EDF_COMBINED} *o v++* embedded_run.log xcd.log analyzer_input ${EMBD_EXC} .ipcache
