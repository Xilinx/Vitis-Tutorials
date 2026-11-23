
#Copyright (C) Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT

HOST_EXE     = ../host.exe
HOST_OBJ   = host.o
SDKTARGETSYSROOT ?= ${SYSROOT}

CXXFLAGS += -c -I${SDKTARGETSYSROOT}/usr/include/xrt/ --sysroot=${SDKTARGETSYSROOT}

LDFLAGS += -lxrt_coreutil --sysroot=${SDKTARGETSYSROOT}

.PHONY: clean

${HOST_EXE}: ${HOST_OBJ}
	${CXX} -o $@ $^ ${LDFLAGS}

%.o: %.cpp
	${CXX} ${CXXFLAGS} -o $@ $<

clean:
	rm -rf ${HOST_OBJ} .Xil ${HOST_EXE} 
