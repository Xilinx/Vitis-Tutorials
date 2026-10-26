#
# Copyright (C) 2023, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#
# Author: Faisal El-Shabani

ECHO             := @echo

APP_NAME         := host
APP_EXE          := ${APP_NAME}.exe
APP_SRC          := ${APP_NAME}.cpp
APP_SRC_DEP      := ./*
APP_SRC_CTRL     := ./../aie/radioml_top/Work/ps/c_rts/aie_control_xrt.cpp

# Use the cross-compiler that ships with the EDF SDK, not the one bundled with
# Vitis.
EDF_SDK          := ${YOCTO_ARTIFACTS}/amd-cortexa72-cortexa53-amd-cortexa78-mali-common_meta-edf-app-sdk/sdk

SYSROOT          := ${EDF_SDK}/sysroots/cortexa72-cortexa53-amd-linux
CXX              := ${EDF_SDK}/sysroots/x86_64-amdedfsdk-linux/usr/bin/aarch64-amd-linux/aarch64-amd-linux-g++

GCC_INCLUDES     := -I${SYSROOT}/usr/include \
                    -I${SYSROOT}/usr/include/xrt \
                    -I${SYSROOT}/usr/include/xaiengine \
                    -I${XILINX_VITIS}/aietools/include \
                    -I../aie/radioml_top \
                    -I../aie/conv1d_w1 \
		    -I../aie/max_pool1d_w2 \
                    -I../aie/conv1d_template \
                    -I../aie/max_pool1d_template \
                    -I../aie/dense_w16 \
                    -I../aie/dense_w17 \
                    -I../aie/dense_w18 \
                    -I../aie/utility

GCC_C_FLAGS      := -O -Wall -std=c++17 -DXAIE_DEBUG \
                    -pthread \
                    --sysroot=${SYSROOT}

GCC_L_FLAGS      := -L${SYSROOT}/usr/lib \
                    -L${XILINX_VITIS}/aietools/lib/aarch64.o \
                    -L${XILINX_VITIS}/aietools/lib/lnx64.o \
                    -ladf_api_xrt -lxaiengine -lxrt_core -lxrt_coreutil \
                    --sysroot=${SYSROOT}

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
	${CXX} ${GCC_C_FLAGS} $(APP_SRC) $(APP_SRC_CTRL) ${GCC_INCLUDES} $(GCC_L_FLAGS) -o $(APP_EXE)

clean:
	rm -rf *.o ${APP_EXE}