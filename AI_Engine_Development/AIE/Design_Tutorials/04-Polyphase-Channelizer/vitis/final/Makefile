#
# Copyright (C) 2023-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#
# Author: Mark Rollins

ECHO                  := @echo

TARGET                ?= hw

# Platform Selection...
EXTENSIBLE_XSA         = ${VITIS_PLATFORM_DIR}/${TARGET}/${TARGET}.xsa

IP_DIR                := ../../aie/m16_ssr8
XO                    := ../../hls/m16_ssr8_permute_fb_i/m16_ssr8_permute_fb_i_wrapper.xo \
                         ../../hls/m16_ssr8_permute_fb_o/m16_ssr8_permute_fb_o_wrapper.xo \
                         ../../hls/m16_ssr8_cyclic_shift/m16_ssr8_cyclic_shift_wrapper.xo \
			 ../../hls/dma_stream_src/dma_stream_src_wrapper.xo \
			 ../../hls/dma_stream_snk/dma_stream_snk_wrapper.xo

GRAPH_O               := ${IP_DIR}/libadf.a
FIXED_XSA             := my.xsa
export STIMULUS_IO           := ${IP_DIR}/data/sig_i.txt ${IP_DIR}/data/sig_o.txt
export PS_EXE                := ../../ps_apps/hw_emu/host.exe

export SD_CARD               := $(abspath ../../package)
export BUILD_DIR             := build_${TARGET}

export EMBD_EXC              := embedded_exec.sh
SYSTEM_CFG            := system.cfg

AIESIM_OPTIONS        := aiesim_options.txt

ifeq (${TARGET},hw_emu)
export EDF_COMBINED    := edf_qemu_images
else
export EDF_COMBINED    := edf_sd_card_images
endif

export TOP_DIR		    := $(abspath ../../)

export QEMU_IMAGES	 := amd-cortexa72-common_vck190_qemu_prebuilt
export VCK190_PREBUILT := versal-vck190-multidomain_edf-platform-disk-image

export VPP_BOOT_BIN   := ${SD_CARD}/BOOT.bin
export QEMU_DEFAULT_BIN := ${EDF_COMBINED}/BOOT-versal-vck190-multidomain.bin

export XCLBIN         := a.xclbin

ifeq (${TARGET},hw_emu)
export WIC_FILE           := edf-platform-disk-image-amd-cortexa72-common.rootfs.wic.qemu-sd
else
export WIC_FILE           := edf-platform-disk-image-amd-cortexa72-common+versal-vck190-multidomain.rootfs.wic
endif

export WIC_PARTITION      := $(WIC_FILE):2
export WIC_BOOT_PARTITION := $(WIC_FILE):1

#.PHONY: clean all
.PHONY: clean all emconfig aiesim_options qemu_combined copy_bin copy_wic run_emu_graphic run_emu sd_card_combined

help::
	$(ECHO) "Makefile Usage:"
	$(ECHO) "  make all"
	$(ECHO) "      Command to generate the sd_card in this design, including platform/petalinux/ip/ps_apps"
	$(ECHO) ""
	$(ECHO) "  make clean"
	$(ECHO) "      Command to remove all the generated files."

#all: ${BUILD_DIR} ${BUILD_DIR}/${FIXED_XSA} ${SD_CARD}
ifeq (${TARGET},hw_emu)
all: ${SD_CARD} aiesim_options qemu_combined copy_bin copy_wic
else
all: ${SD_CARD} sd_card_combined copy_wic
endif

${BUILD_DIR}:
	mkdir ${BUILD_DIR}

${BUILD_DIR}/${FIXED_XSA}: ${XO} ${GRAPH_O} ${SYSTEM_CFG} | ${BUILD_DIR}
	mkdir -p ${BUILD_DIR}
	cd ${BUILD_DIR} && \
		v++ --link --debug --save-temps \
			--target ${TARGET} \
			--platform ${EXTENSIBLE_XSA} \
			$(addprefix --config ../, ${SYSTEM_CFG}) \
			$(addprefix ../, ${XO}) \
			../${GRAPH_O} \
			--output ${FIXED_XSA} \
			2>&1 | tee vpp_link.log

${EMBD_EXC}:
	@echo "#!/bin/bash"                                                                        >> ${EMBD_EXC}
	@echo "#"                                                                                  >> ${EMBD_EXC}
	@echo "# Copyright (C) 2024-2026, Advanced Micro Devices, Inc. All rights reserved."            >> ${EMBD_EXC}
	@echo "# SPDX-License-Identifier: MIT"                                                     >> ${EMBD_EXC}
	@echo "#"                                                                                  >> ${EMBD_EXC}
	@echo ""                                                                                   >> ${EMBD_EXC}
	@echo "export XILINX_XRT=/usr"															   >> ${EMBD_EXC}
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
	@echo "./host.exe a.xclbin"                                                          	   >> ${EMBD_EXC}

${SD_CARD}: ${BUILD_DIR}/${FIXED_XSA} ${PS_EXE} ${GRAPH_O} ${STIMULUS_IO} ${EMBD_EXC}
	cd ${BUILD_DIR} && \
		v++ --package --debug --save-temps \
			--target ${TARGET} \
			--platform ${FIXED_XSA} \
			--package.out_dir ${SD_CARD} \
			--package.defer_aie_run \
			../${GRAPH_O} \
			-o ${SD_CARD}/${XCLBIN} \
			2>&1 | tee vpp_pack.log
#   echo ${PLATFORM_CUSTOM} > ${SD_CARD}/sd_card/platform_desc.txt

aiesim_options: ${BUILD_DIR}
	rm -f ${BUILD_DIR}/${AIESIM_OPTIONS}
	echo "AIE_PKG_DIR=$(abspath ${IP_DIR})" > ${BUILD_DIR}/${AIESIM_OPTIONS}

qemu_combined:
	rm -rf ${EDF_COMBINED}
	mkdir -p ${EDF_COMBINED}
	cp -Lf ${YOCTO_ARTIFACTS}/${QEMU_IMAGES}/combined.qemuboot.conf ${EDF_COMBINED}/
	cp -Lf ${YOCTO_ARTIFACTS}/${QEMU_IMAGES}/qemu-qspi.bin ${EDF_COMBINED}/
	cp -Lf ${YOCTO_ARTIFACTS}/${QEMU_IMAGES}/${WIC_FILE} ${EDF_COMBINED}/
	cp -rLf ${YOCTO_ARTIFACTS}/${QEMU_IMAGES}/qemu-hw-devicetrees ${EDF_COMBINED}/

copy_bin: ${SD_CARD}
	rm -f ${QEMU_DEFAULT_BIN}
	cp ${VPP_BOOT_BIN} ${QEMU_DEFAULT_BIN}
	echo "Refreshing boot.bin symlink so wic cp + runqemu pick up the new BOOT.bin"
	rm -f ${EDF_COMBINED}/boot.bin
	ln -sf BOOT-versal-vck190-multidomain.bin ${EDF_COMBINED}/boot.bin

copy_wic:
	cd ${TOP_DIR}/vitis/final && ./run_copy_wic.sh

run_emu_graphic: ${SD_CARD}
	cd ${SD_CARD} && ./launch_hw_emu.sh \
	-g \
	-qemu-config ${TOP_DIR}/vitis/final/${EDF_COMBINED}/combined.qemuboot.conf \
	-login "amd-edf" -password "amd-edf" \
	-aie-sim-options ${TOP_DIR}/vitis/final/${BUILD_DIR}/${AIESIM_OPTIONS} \
	-run-app " mount /dev/mmcblk0p2 /media; cd /media; ./embedded_exec.sh"

run_emu: ${SD_CARD}
	cd ${SD_CARD} && ./launch_hw_emu.sh \
	-qemu-config ${TOP_DIR}/vitis/final/${EDF_COMBINED}/combined.qemuboot.conf \
	-login "amd-edf" -password "amd-edf" \
	-aie-sim-options ${TOP_DIR}/vitis/final/${BUILD_DIR}/${AIESIM_OPTIONS} \
	-run-app " mount /dev/mmcblk0p2 /media; cd /media; ./embedded_exec.sh"

sd_card_combined:
	rm -rf ${EDF_COMBINED}
	mkdir -p ${EDF_COMBINED}
	xz -dc ${YOCTO_ARTIFACTS}/${VCK190_PREBUILT}/edf-platform-disk-image-amd-cortexa72-common*vck190-multidomain*.wic.xz > ${EDF_COMBINED}/${WIC_FILE}

vivado_xpe:
	find . -type f | grep "prj.xpr"| xargs dirname | xargs -I '{}' sh -c  'cd {} && vivado -source $(CURDIR)/power_script.tcl -mode batch prj.xpr'

clean:
	rm -rf ${SD_CARD} build_* edf_* .Pdm .crashReporter *.jou *.log *.str ${EMBD_EXC}

