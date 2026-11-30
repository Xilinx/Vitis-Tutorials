#
# Copyright (C) 2023-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#
# Author: Faisal El-Shabani

ECHO             := @echo

APP_NAME         := host
APP_EXE          := ${APP_NAME}.exe
APP_SRC          := ${APP_NAME}.cpp
APP_SRC_DEP      := ./*
APP_SRC_CTRL     := ./../aie/channelizer/Work/ps/c_rts/aie_control_xrt.cpp

GCC              ?= ${YOCTO_ARTIFACTS}/amd-cortexa72-common_meta-edf-app-sdk/sdk/sysroots/x86_64-amdedfsdk-linux/usr/bin/aarch64-amd-linux/aarch64-amd-linux-g++

GCC_INCLUDES     := -I${SYSROOT}/usr/include \
                    -I${SYSROOT}/usr/include/xrt \
                    -I${SYSROOT}/usr/include/xaiengine \
                    -I${XILINX_VITIS}/aietools/include \
                    -I../aie/channelizer \
                    -I../aie/ifft4096_2d \
                    -I../aie/tdm_fir \
                    -I${DSPLIB_ROOT}/L2/include/aie \
		    -I${DSPLIB_ROOT}/L1/include/aie \
		    -I${DSPLIB_ROOT}/L1/include/vss/common \
		    -I${DSPLIB_ROOT}/L1/include/vss/vss_fft_ifft_1d \
		    -I${DSPLIB_ROOT}/L1/src/aie \
                    -I${DSPLIB_ROOT}/L1/tests/aie/inc \
                    -I${DSPLIB_ROOT}/L1/tests/aie/src \
                    -I${DSPLIB_ROOT}/L2/tests/aie/common/inc

GCC_C_FLAGS      := -O -Wall -std=c++17 -DXAIE_DEBUG \
                    -pthread \
                    --sysroot=${SYSROOT}

GCC_L_FLAGS      := -L${SYSROOT}/usr/lib \
                    -L${XILINX_VITIS}/aietools/lib/aarch64.o \
                    -L${XILINX_VITIS}/aietools/lib/lnx64.o \
                    -ladf_api_xrt -lxaiengine -lxrt_core -lxrt_coreutil \
                    -D__AIE_ARCH__=20

.PHONY: clean help all

help::
	$(ECHO) "Makefile Usage:"
	$(ECHO) "  make all"
	$(ECHO) "      Command to generate the aie_dly_test ps_app used in this design"
	$(ECHO) ""
	$(ECHO) "  make clean"
	$(ECHO) "      Command to remove all the generated files."


all: ${APP_EXE}

$(APP_EXE): $(APP_SRC) $(APP_SRC_CTRL) ${SYSROOT}
	${GCC} ${GCC_C_FLAGS} $(APP_SRC) $(APP_SRC_CTRL) ${GCC_INCLUDES} $(GCC_L_FLAGS) -o $(APP_EXE)

clean:
	rm -rf *.o ${APP_EXE}
