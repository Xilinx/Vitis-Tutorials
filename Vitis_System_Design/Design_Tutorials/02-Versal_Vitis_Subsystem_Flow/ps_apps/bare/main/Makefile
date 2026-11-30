#
# Copyright (C) 2024-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#

# Authors: Bruno Vandevelde, Derek Hagen

ECHO             := @echo

BOARD_NAME       ?=vck190
BUF_SIZE         ?=256
MARGIN           ?=32

##AIE_XFLAGS        := -Xpreprocessor "-DMY_BUF_SIZE=${BUF_SIZE}"
##AIE_XFLAGS        += -Xpreprocessor "-DMY_MARGIN=${MARGIN}"
GCC_INC          := -I ${XILINX_VITIS}/gnu/aarch64/lin/aarch64-none/aarch64-xilinx-elf/usr/include/

PLATFORM_CUSTOM  ?= vck190_thin
PLATFORM_FIXED   := ${PLATFORM_CUSTOM}_fixed
PFM_WS           ?= ../../../vitis/build_pfm

# CPU_TYPE = cortexa72 or cortexr5
CPU_TYPE         ?= psv_cortexa72
CPU_NR           := 0
CPU_ID           := ${CPU_TYPE}_${CPU_NR}
CPU_LSCRIPT      :=../src/${BOARD_NAME}/lscript.ld

#BSP_LIB          := -L ./../../../vitis/${PFM_WS}/pfm_bare/export/pfm_bare/sw/standalone_psv_cortexa72_0/lib
BSP_DIR          := ${PFM_WS}/pfm/export/pfm/sw/standalone_${PS_DOMAIN}
#BSP_DIR          := ../../../xpfm/build/vitis/${PLATFORM_FIXED}/${CPU_ID}/standalone_${CPU_TYPE}_${CPU_NR}/bsp/${CPU_ID}
#BSP_EXPORT       := ${PFM_WS}/${PLATFORM_FIXED}/export/${PLATFORM_FIXED}/sw/standalone_${CPU_TYPE}_${CPU_NR}

APP_NAME         ?= main
APP_O            := ${APP_NAME}.o
APP_ELF          := ../elf/${APP_NAME}.elf
APP_SRC          := ./src/${APP_NAME}.cpp
APP_SRC_DEP      := ./src/*

AIE_APP_NAME     ?= datamove_app
AIE_DIR          := ../../../vss/ip/aie
AIE_SRC          := ${AIE_DIR}/src
#AIE_CTRL         := aie_control_xrt
#AIE_CTRL_O       := ${AIE_CTRL}.o
#AIE_CTRL_DIR     := ${AIE_DIR}/${AIE_APP_NAME}_ws/Work/ps/c_rts
#AIE_CTRL_CPP     := ${AIE_DIR}/${AIE_APP_NAME}_ws/Work/ps/c_rts/${AIE_CTRL}.cpp
AIE_WORK         := ${AIE_DIR}/${AIE_APP_NAME}_ws/Work
AIE_CTRL_DIR     := ${AIE_WORK}/ps/c_rts

# Bare metal consumes the aiecompiler-generated graph metadata
# (baremetal_metadata_compile.cpp, emitted into Work/ by default -- no extra
# aiecompiler flag required). It supplies the binary_build_*config_bin_*
# symbols that libaiebaremetal resolves graph and port names through, and it
# fully replaces aie_control_xrt.cpp, which is an XRT-only init shim.
AIE_META_CPP     := ${AIE_WORK}/baremetal_metadata_compile.cpp
AIE_META_O       := aiemetadata.o

COMMON_FLAGS     := -D__PS_BARE_METAL__
COMMON_FLAGS     += -I./src
COMMON_FLAGS     += -I${AIE_SRC}
COMMON_FLAGS     += -I${AIE_CTRL_DIR}
COMMON_FLAGS     += -I${XILINX_VITIS}/aietools/include
COMMON_FLAGS     += -I${BSP_DIR}/libsrc/aiebaremetal/src/include
COMMON_FLAGS     += -isystem ${BSP_DIR}/include
COMMON_FLAGS     += -isystem ${XILINX_VITIS}/gnu/aarch64/lin/aarch64-none/x86_64-oesdk-linux/usr/lib/aarch64-xilinx-elf/gcc/aarch64-xilinx-elf/13.4.0/include
COMMON_FLAGS     += -isystem ${XILINX_VITIS}/gnu/aarch64/lin/aarch64-none/x86_64-oesdk-linux/usr/lib/aarch64-xilinx-elf/gcc/aarch64-xilinx-elf/13.4.0/include-fixed
COMMON_FLAGS     += -isystem ${XILINX_VITIS}/gnu/aarch64/lin/aarch64-none/aarch64-xilinx-elf/usr/include/c++/13.4.0
COMMON_FLAGS     += -isystem ${XILINX_VITIS}/gnu/aarch64/lin/aarch64-none/aarch64-xilinx-elf/usr/include/c++/13.4.0/aarch64-xilinx-elf
COMMON_FLAGS     += -isystem ${XILINX_VITIS}/gnu/aarch64/lin/aarch64-none/aarch64-xilinx-elf/usr/include/c++/13.4.0/backward
COMMON_FLAGS     += -isystem ${XILINX_VITIS}/gnu/aarch64/lin/aarch64-none/aarch64-xilinx-elf/usr/include
COMMON_FLAGS     += -DSDT
COMMON_FLAGS     += -MMD
COMMON_FLAGS     += -MP
COMMON_FLAGS     += -specs=${BSP_DIR}/Xilinx.spec
COMMON_FLAGS     += -Wall
COMMON_FLAGS     += -Wextra
COMMON_FLAGS     += -O0
COMMON_FLAGS     += -g3
COMMON_FLAGS     += -U__clang__



# Building for cortexa72
ifeq (${CPU_TYPE}, psv_cortexa72)
GCC              ?= ${XILINX_VITIS}/gnu/aarch64/lin/aarch64-none/bin/aarch64-none-elf-gcc

GCC_C_FLAGS      := -DARMA72_EL3

GCC_L_FLAGS      := -g  -Wl,-T -Wl,../src/${BOARD_NAME}/lscript.ld
GCC_L_FLAGS      += -laiebaremetal
GCC_L_FLAGS      += -Wl,--start-group,-lxilstandalone,-lxiltimer,-lxil,-lgcc,-lc,-lstdc++ -Wl,--end-group
GCC_L_FLAGS      += -L./src
GCC_L_FLAGS      += -L${BSP_DIR}/include
GCC_L_FLAGS      += -L${BSP_DIR}/lib
#GCC_L_FLAGS      += -L${XILINX_VITIS}/aietools/lib/aarch64.o/
GCC_L_FLAGS      += -DARMA72_EL3

endif

# Building for cortexa78
ifeq (${CPU_TYPE}, cortexa78)
GCC              ?= ${XILINX_VITIS}/gnu/aarch64/lin/aarch64-none/bin/aarch64-none-elf-g++

#GCC_C_FLAGS      := -g -std=c++17 \

GCC_C_FLAGS      := -DARMA78_EL3

# GCC_L_FLAGS      := -g -mcpu=cortex-a78 -Wl,-T \

GCC_L_FLAGS      := -g  -Wl,-T -Wl,../src/${BOARD_NAME}/lscript.ld
GCC_L_FLAGS      += -laiebaremetal
GCC_L_FLAGS      += -Wl,--start-group,-lxilstandalone,-lxiltimer,-lxil,-lgcc,-lc,-lstdc++ -Wl,--end-group
GCC_L_FLAGS      += -L./src
GCC_L_FLAGS      += -L${BSP_DIR}/include
GCC_L_FLAGS      += -L${BSP_DIR}/lib
#GCC_L_FLAGS      += -L${XILINX_VITIS}/aietools/lib/aarch64.o/
GCC_L_FLAGS      += -DARMA78_EL3

endif

# Building for cortexr5
ifeq (${CPU_TYPE}, cortexr5)
GCC              ?= armr5-none-eabi-gcc

GCC_C_FLAGS      := -Wall -O2 -DARMR5 -mcpu=cortex-r5 -MMD -MP -mfloat-abi=hard  -mfpu=vfpv3-d16 \
                    -I./src \
                    -I${BSP_DIR}/include \
                    -I${XILINX_VITIS}/aietools/include

GCC_L_FLAGS      := -mcpu=cortex-r5 -mfloat-abi=hard -mfpu=vfpv3-d16 -Wl,-T -Wl,./src/lscript.ld  \
                    -laiebaremetal -Wl,--start-group,-lxilstandalone,-lxiltimer,-lxil,-lgcc,-lc,--end-group \
                    -L${BSP_DIR}/lib \
                    -L${XILINX_VITIS}/aietools/lib/armr532.o
endif

.PHONY: clean help all

help::
	$(ECHO) "Makefile Usage:"
	$(ECHO) "  make all"
	$(ECHO) "      Command to generate the baremetal ps_app used in this design"
	$(ECHO) ""
	$(ECHO) "  make clean"
	$(ECHO) "      Command to remove all the generated files."

all: $(APP_O) $(APP_ELF)

$(AIE_META_O): $(AIE_META_CPP)
	${GCC} -c $(AIE_META_CPP) ${COMMON_FLAGS} ${GCC_C_FLAGS} -o $(AIE_META_O)

$(APP_O): $(APP_SRC_DEP)
	${GCC} -c $(APP_SRC) ${COMMON_FLAGS} ${GCC_C_FLAGS} -o $(APP_O)

$(APP_ELF): $(APP_O) $(AIE_META_O) $(CPU_LSCRIPT)
	${GCC} $(AIE_META_O) $(APP_O) ${COMMON_FLAGS} $(GCC_L_FLAGS) -o $(APP_ELF) \
	|& tee g++_link.log

clean:
	rm -rf *.o *.d $(APP_ELF)
