#
# Copyright (C) 2024 - 2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#

ECHO                         = @echo
WORKSPACE					:= workspace
HW_EMU_PKG 					:= simple_aie_application_system_project/build/hw_emu/package/package

# Makefile input options
TARGET 						:= hw
XSA							:= ../vivado/build/xsa_platform/custom_platform_vek385.xsa

.PHONY: clean all vitis aie_app hls_comp vpp_link create_ps_app package run_hw_emu

help::
	$(ECHO) "Makefile Usage:"
	$(ECHO) "  make all"
	$(ECHO) "      Command to generate the full Vitis workspace"
	$(ECHO) ""
	$(ECHO) "  make clean"
	$(ECHO) "      Command to remove all the generated files."


aie_app:
	vitis -s aie_app.py ${XSA}

hls_comp:
	vitis -s hls_comp.py ${XSA}
	
vpp_link:
	vitis -s vpp_link.py ${XSA} ${TARGET}
	
pl_app: hls_comp vpp_link

ps_app: create_ps_app 

create_ps_app:
	$(ECHO) "Creating PS platform and PS application"
	vitis -s ps_app.py ${TARGET}
	
package:
	vitis -s package.py ${TARGET}

vitis: aie_app hls_comp vpp_link ps_app package

run_hw_emu: ${WORKSPACE}/${HW_EMU_PKG}/launch_hw_emu.sh
	./${WORKSPACE}/${HW_EMU_PKG}/launch_hw_emu.sh

clean:
	rm -rf ${WORKSPACE} .Xil package
