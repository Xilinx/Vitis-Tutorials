#
# Copyright (C) 2023-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#
# Author: Mark Rollins

ECHO             := @echo

APP_NAME         := main
APP_EXE          := host_app
APP_SRC          := ${APP_NAME}.cpp \
                    circular_buffer.cpp \
	            serial_frame.cpp \
                    serial_processor.cpp \
                    server.cpp
APP_SRC_HDR      := circular_buffer.hpp serial_frame.hpp serial_processor.hpp server.hpp
APP_SRC_CTRL     := ../aie/Work/ps/c_rts/aie_control_xrt.cpp

override CXX     := ${YOCTO_ARTIFACTS}/amd-cortexa72-common_meta-edf-app-sdk/sdk/sysroots/x86_64-amdedfsdk-linux/usr/bin/aarch64-amd-linux/aarch64-amd-linux-g++

GCC_INCLUDES     := -I${SYSROOT}/usr/include \
                    -I${SYSROOT}/usr/include/xrt \
                    -I${SYSROOT}/usr/include/xaiengine \
                    -I${XILINX_VITIS}/aietools/include \
                    -I../aie \
                    -I../aie/doa \
                    -I../aie/finder \
                    -I../aie/io_adapter \
                    -I../aie/qrd \
                    -I../aie/scanner \
                    -I../aie/svd

GCC_C_FLAGS      := -O -Wall -std=c++17 -DXAIE_DEBUG \
                    -pthread \
                    --sysroot=${SYSROOT}

GCC_L_FLAGS      := -L$(SYSROOT)/usr/lib \
                    -L${XILINX_VITIS}/aietools/lib/aarch64.o \
                    -ladf_api_xrt -lxaiengine -lxrt_core -lxrt_coreutil \
                    --sysroot=$(SYSROOT)

.PHONY: clean help all

help::
	$(ECHO) "Makefile Usage:"
	$(ECHO) "  make all"
	$(ECHO) "      Command to generate the aie_dly_test ps_app used in this design"
	$(ECHO) ""
	$(ECHO) "  make clean"
	$(ECHO) "      Command to remove all the generated files."


all: $(APP_EXE)

$(APP_EXE): $(APP_SRC) $(APP_SRC_HDR) $(APP_SRC_CTRL) ${SYSROOT}
	${CXX} ${GCC_C_FLAGS} $(APP_SRC) $(APP_SRC_CTRL) ${GCC_INCLUDES} $(GCC_L_FLAGS) -o $(APP_EXE)

clean:
	rm -rf *.o $(APP_EXE)
