#
# Copyright (C) 2024-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#

ECHO                = @echo
WORKSPACE			:= workspace


# Makefile input options
INCLUDE_ILAS		:= 0
RTL_OUT_BD			:= 0
AXI4S_BROADCAST		:= 0
TARGET 				:= hw_emu


# XSA and Platform Name
ifeq ($(INCLUDE_ILAS), 0)
#if RTL_OUT_BD = 1 
	ifeq ($(RTL_OUT_BD), 1)
		DESIGN_PART			:= 2
		XSA					:= custom_pfm_strmIn_strmOut_RTL_out.xsa
		TARGET 				:= hw_emu
	else
		ifeq ($(AXI4S_BROADCAST), 1)
			DESIGN_PART			:= 5
			XSA					:= custom_pfm_strmIn_strmOut_AXIS_Broadcast.xsa
			TARGET 				:= hw_emu
		else
			ifeq ($(ILA_VPP), 1)
				XSA					:= custom_pfm_strmIn_strmOut.xsa
				DESIGN_PART			:= 4
				TARGET 				:= hw
			else
				XSA					:= custom_pfm_strmIn_strmOut.xsa
				DESIGN_PART			:= 1
				TARGET 				:= hw_emu
			endif
		endif

	endif
#if INCLUDE_ILAS =1 	
else
	XSA					:= custom_pfm_strmIn_strmOut_ILAs.xsa
	DESIGN_PART			:= 3
	TARGET 				:= hw
endif

.PHONY: clean all vitis

help::
#	$(ECHO) "Makefile Usage:"
#	$(ECHO) "  make pfm"
#	$(ECHO) "      Command to generate the Vitis platform"
#	$(ECHO) ""
	$(ECHO) "  make aie_app"
	$(ECHO) "      Command to generate the AI Engine application in Vitis IDE"
	$(ECHO) ""
	$(ECHO) "  make all"
	$(ECHO) "      Command to generate the full Vitis workspace"
	$(ECHO) ""
	$(ECHO) "  make clean"
	$(ECHO) "      Command to remove all the generated files."

all: aie_app vpp_link


aie_app:
	vitis -s aie_app.py ${XSA} ${DESIGN_PART}

vpp_link:
	vitis -s vpp_link.py ${XSA} ${DESIGN_PART} ${TARGET}

clean:
	rm -rf ${WORKSPACE}_* .Xil .wsdata
