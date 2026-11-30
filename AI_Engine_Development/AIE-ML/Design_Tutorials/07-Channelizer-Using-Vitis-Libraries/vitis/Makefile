#
# Copyright (C) 2023-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#
# Author: Faisal El-Shabani

ECHO                  := @echo

TARGET                ?= hw

# Platform Selection...
EXTENSIBLE_XSA         = ${VITIS_PLATFORM_DIR}/${TARGET}/${TARGET}.xsa

IP_DIR                := ../aie/channelizer
DATA_DIR              := ../aie/channelizer/data
XO_VSS                := ../hls/packet_sender/packet_sender_wrapper.xo \
                         ../hls/packet_receiver/packet_receiver_wrapper.xo \
                         ../hls/ifft_mid_splitter/splitter.xo \
                         ../hls/ifft_mid_transpose/mid_transpose_wrapper.xo \
                         ../hls/ifft_mid_joiner/joiner.xo \
                         ../hls/merge_8x4/merge_8x4_wrapper.xo

XO                    := ../hls/channelizer_dma_src/channelizer_dma_src_wrapper.xo \
                         ../hls/channelizer_dma_snk/channelizer_dma_snk_wrapper.xo

GRAPH_O               := ${IP_DIR}/libadf.a
FIXED_XSA             := my.xsa
export STIMULUS_IO    := ${DATA_DIR}/sig_o.txt ${DATA_DIR}/sig_i.txt
export PS_EXE         := ../ps_apps/host.exe

VSS                   := channelizer
VSSFILE               := ${VSS}/${VSS}.vss
VSSCFG                := vss.cfg
PART                  := xcve2802-vsvh1760-2MP-e-S

export SD_CARD        := $(abspath ../package)
export BUILD_DIR      := build_${TARGET}

export EMBD_EXC       := embedded_exec.sh
SYSTEM_CFG            := system.cfg

AIESIM_OPTIONS        := aiesim_options.txt

ifeq (${TARGET},hw_emu)
export EDF_COMBINED    := edf_qemu_images
else
export EDF_COMBINED    := edf_sd_card_images
endif

export TOP_DIR         := $(abspath ../)

export QEMU_IMAGES     := amd-cortexa72-common_vek280_qemu_prebuilt
export VEK280_PREBUILT := versal-vek280-multidomain_edf-platform-disk-image

export VPP_BOOT_BIN     := ${SD_CARD}/BOOT.bin
export QEMU_DEFAULT_BIN := ${EDF_COMBINED}/BOOT-versal-vek280-multidomain.bin

export XCLBIN         := a.xclbin

ifeq (${TARGET},hw_emu)
export WIC_FILE           := edf-platform-disk-image-amd-cortexa72-common.rootfs.wic.qemu-sd
else
export WIC_FILE           := edf-platform-disk-image-amd-cortexa72-common+versal-vek280-multidomain.rootfs.wic
endif

export WIC_PARTITION      := $(WIC_FILE):2
export WIC_BOOT_PARTITION := $(WIC_FILE):1

.PHONY: clean all emconfig aiesim_options qemu_combined copy_bin copy_wic run_emu_graphic run_emu sd_card_combined

help::
	$(ECHO) "Makefile Usage:"
	$(ECHO) "  make all"
	$(ECHO) "      Command to generate the sd_card in this design, including platform/ip/ps_apps"
	$(ECHO) ""
	$(ECHO) "  make clean"
	$(ECHO) "      Command to remove all the generated files."

ifeq (${TARGET},hw_emu)
all: ${SD_CARD} aiesim_options qemu_combined copy_bin copy_wic
else
all: ${SD_CARD} sd_card_combined copy_wic
endif

${BUILD_DIR}:
	mkdir ${BUILD_DIR}

${BUILD_DIR}/${VSS}: ${BUILD_DIR} ${GRAPH_O} ${XO_VSS} ${VSSCFG}
	v++ --link --mode vss --part ${PART} --save-temps --out_dir ${VSS} --config ${VSSCFG} ${GRAPH_O} ${XO_VSS}

${BUILD_DIR}/${FIXED_XSA}: ${BUILD_DIR}/${VSS} ${XO} ${SYSTEM_CFG}
	cd ${BUILD_DIR} && \
		v++ --link --debug --save-temps \
			--target ${TARGET} \
			--platform ${EXTENSIBLE_XSA} \
			$(addprefix --config ../, ${SYSTEM_CFG}) \
			$(addprefix ../, ${XO}) \
			$(addprefix ../, ${VSSFILE}) \
			--output ${FIXED_XSA} \
			2>&1 | tee vpp_link.log

${EMBD_EXC}:
	@echo "#!/bin/bash"                                                                        >> ${EMBD_EXC}
	@echo "#"                                                                                  >> ${EMBD_EXC}
	@echo "# Copyright (C) 2023-2026, Advanced Micro Devices, Inc. All rights reserved."            >> ${EMBD_EXC}
	@echo "# SPDX-License-Identifier: MIT"                                                     >> ${EMBD_EXC}
	@echo "#"                                                                                  >> ${EMBD_EXC}
	@echo ""                                                                                   >> ${EMBD_EXC}
	@echo "export XILINX_XRT=/usr"                                                             >> ${EMBD_EXC}
ifeq ("$(TARGET)","hw_emu")
	@echo "export XCL_EMULATION_MODE=hw_emu"                                                   >> ${EMBD_EXC}
endif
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
	@echo "./host.exe a.xclbin"                                                                >> ${EMBD_EXC}
	@echo 'return_code=$$?'                                                                    >> ${EMBD_EXC}
	@echo 'if [ $$return_code -ne 0 ]; then'                                                   >> ${EMBD_EXC}
	@echo '	echo "ERROR: Embedded host run failed, RC=$$return_code"'                          >> ${EMBD_EXC}
	@echo 'fi'                                                                                 >> ${EMBD_EXC}
	@echo echo '"INFO: Embedded host run completed."'                                          >> ${EMBD_EXC}
	@chmod 755 ${EMBD_EXC}

${SD_CARD}: ${BUILD_DIR}/${FIXED_XSA} ${PS_EXE} ${STIMULUS_IO} ${EMBD_EXC}
	cd ${BUILD_DIR} && \
		v++ --package --debug --save-temps \
			--target ${TARGET} \
			--platform ${FIXED_XSA} \
			--package.out_dir ${SD_CARD} \
			--package.defer_aie_run \
			../${GRAPH_O} \
			-o ${SD_CARD}/${XCLBIN} \
			2>&1 | tee vpp_pack.log

aiesim_options: ${BUILD_DIR}
	rm -f ${BUILD_DIR}/${AIESIM_OPTIONS}
	echo "AIE_PKG_DIR=$(abspath ${IP_DIR})" > ${BUILD_DIR}/${AIESIM_OPTIONS}

qemu_combined:
	rm -rf ${EDF_COMBINED}
	mkdir -p ${EDF_COMBINED}
	cp -Lf ${YOCTO_ARTIFACTS}/${QEMU_IMAGES}/combined.qemuboot.conf ${EDF_COMBINED}/
	cp -Lf ${YOCTO_ARTIFACTS}/${QEMU_IMAGES}/qemu-ospi.bin ${EDF_COMBINED}/
	cp -Lf ${YOCTO_ARTIFACTS}/${QEMU_IMAGES}/${WIC_FILE} ${EDF_COMBINED}/
	cp -rLf ${YOCTO_ARTIFACTS}/${QEMU_IMAGES}/qemu-hw-devicetrees ${EDF_COMBINED}/

copy_bin: ${SD_CARD}
	rm -f ${QEMU_DEFAULT_BIN}
	cp ${VPP_BOOT_BIN} ${QEMU_DEFAULT_BIN}
	echo "Refreshing boot.bin symlink so wic cp + runqemu pick up the new BOOT.bin"
	rm -f ${EDF_COMBINED}/boot.bin
	ln -sf BOOT-versal-vek280-multidomain.bin ${EDF_COMBINED}/boot.bin

copy_wic:
	cd ${TOP_DIR}/vitis && ./run_copy_wic.sh

run_emu_graphic: ${SD_CARD}
	cd ${SD_CARD} && ./launch_hw_emu.sh \
	-g \
	-qemu-config ${TOP_DIR}/vitis/${EDF_COMBINED}/combined.qemuboot.conf \
	-login "amd-edf" -password "amd-edf" \
	-aie-sim-options ${TOP_DIR}/vitis/${BUILD_DIR}/${AIESIM_OPTIONS} \
	-run-app " mount /dev/mmcblk0p2 /media; cd /media; ./embedded_exec.sh"

run_emu: ${SD_CARD}
	cd ${SD_CARD} && ./launch_hw_emu.sh \
	-qemu-config ${TOP_DIR}/vitis/${EDF_COMBINED}/combined.qemuboot.conf \
	-login "amd-edf" -password "amd-edf" \
	-aie-sim-options ${TOP_DIR}/vitis/${BUILD_DIR}/${AIESIM_OPTIONS} \
	-run-app " mount /dev/mmcblk0p2 /media; cd /media; ./embedded_exec.sh"

sd_card_combined:
	rm -rf ${EDF_COMBINED}
	mkdir -p ${EDF_COMBINED}
	xz -dc ${YOCTO_ARTIFACTS}/${VEK280_PREBUILT}/edf-platform-disk-image-amd-cortexa72-common*vek280-multidomain*.wic.xz > ${EDF_COMBINED}/${WIC_FILE}

clean:
	rm -rf ${SD_CARD} build_* edf_* _x *.xo ${VSS} xcd.log v++* .Xil .ipcache analyzer_input ${EMBD_EXC}
