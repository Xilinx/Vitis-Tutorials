#
# Copyright (C) 2024 - 2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: X11
#

ECHO                         = @echo
WORKSPACE					:= workspace
SYS_PROJ					:= A-to-Z_system_project
HW_EMU_PKG 					:= ${SYS_PROJ}/build/hw_emu/package/package
PREBUILD					:= ${WORKSPACE}/${SYS_PROJ}/_ide/prebuild
RUN_DIR						:= ${WORKSPACE}/${SYS_PROJ}/_ide/run_hw_emu

# Makefile input options
TARGET 						:= hw_emu
XSA							:= ../vivado/build/xsa_platform/custom_platform_vck190.xsa
VITIS_PLATFORM				:= base_pfm_vck190

.PHONY: clean all vitis

help::
	$(ECHO) "Makefile Usage:"
	$(ECHO) "  make all"
	$(ECHO) "      Command to generate the full Vitis workspace"
	$(ECHO) ""
	$(ECHO) "  make clean"
	$(ECHO) "      Command to remove all the generated files."

# Platform build is now skipped. Components will be created using the XSA
#pfm:../vivado/build/xsa_platform/${XSA}
#	vitis -s vitis_pfm.py ${VITIS_PLATFORM} ${XSA}

pl_app: hls_comp vpp_link
	
aie_app:${XSA}
	vitis -s aie_app.py ${XSA}

hls_comp:
	vitis -s hls_comp.py
	
vpp_link:
	vitis -s vpp_link.py ${XSA}

ps_app:
	$(ECHO) "Creating PS platform and PS application"
	vitis -s ps_app.py

package:
	vitis -s package.py

all: vitis

vitis: aie_app hls_comp vpp_link ps_app package

# QEMU boots from boot.bin stored in the FAT partition (offset 8 sectors) of the SD image, and
# runqemu requires it to match <deploy dir>/<qb_default_kernel>. Build a deploy dir that reuses the
# prebuilt QEMU files but boots the freshly packaged PDI (which embeds the PS ELF), with the IDE
# debug stop (-S -gdb) removed from the QEMU options.
SD_IMG						:= qemu-image-empty-versal-vck190-multidomain.rootfs.wic.qemu-sd

run_hw_emu: ${WORKSPACE}/${HW_EMU_PKG}/launch_hw_emu.sh
	rm -rf ${RUN_DIR}
	mkdir -p ${RUN_DIR}
	for f in qemu-hw-devicetrees qemu-qspi.bin; do ln -s $(CURDIR)/${PREBUILD}/$$f ${RUN_DIR}/$$f; done
	cp ${PREBUILD}/${SD_IMG} ${RUN_DIR}/${SD_IMG}
	cp ${WORKSPACE}/${HW_EMU_PKG}/container.pdi ${RUN_DIR}/$$(sed -n 's/^qb_default_kernel *= *//p' ${PREBUILD}/combined.qemuboot.conf)
	mcopy -o -i ${RUN_DIR}/${SD_IMG}@@4096 ${WORKSPACE}/${HW_EMU_PKG}/container.pdi ::boot.bin
	sed 's/ -S -gdb tcp::[0-9]*//' ${PREBUILD}/combined.qemuboot.conf > ${RUN_DIR}/combined.qemuboot.conf
	./${WORKSPACE}/${HW_EMU_PKG}/launch_hw_emu.sh -qemu-config $(CURDIR)/${RUN_DIR}/combined.qemuboot.conf

clean:
	rm -rf ${WORKSPACE} .Xil package
