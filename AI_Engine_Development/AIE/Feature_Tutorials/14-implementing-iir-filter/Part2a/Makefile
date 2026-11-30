########################################################################
# Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
########################################################################

# AIE compiler tools
AIE_CC = v++ -c --mode aie
AIE_OUT_DIR = ./Work
AIE_GRAPH_FILES = ../src/tb.cpp
RMDIR = rm -rf

PLATFORM ?= $(XILINX_VITIS)/base_platforms/vck190_base/vck190_base.xpfm

# AIE compiler settings
AIE_FLAGS = --aie.verbose --aie.Xchess=main:darts.xargs=-nb --include=$(XILINX_VITIS)/aietools/include --include=$(XILINX_HLS)/include --include="../" --include="../src" --include="../data" --aie.enable-ecc-scrubbing=false --target=hw --platform=$(PLATFORM) --aie.workdir=$(AIE_OUT_DIR)

JULIA_AVAILABLE := $(shell command -v julia 2> /dev/null)

# primary build targets
aiesim: ./src/kernel.cpp ./src/kernel.hpp ./src/tb.cpp ./src/graph.hpp ./src/C1.h
	echo && \
	echo "Building..." && \
	echo && \
	mkdir -p Emulation-AIE && \
	cd Emulation-AIE && \
	$(AIE_CC) $(AIE_FLAGS) $(AIE_GRAPH_FILES) | tee build.log && \
	echo && \
	echo "Running..." && \
	echo && \
	aiesimulator --pkg-dir=./Work --input-dir=.. --profile | tee aiesim.log
	@echo
	@echo "Checking if Julia is available..."

ifdef JULIA_AVAILABLE
	@eval "julia check.jl aie"
else
	@echo "  Julia not found. Skipping comparison with reference."
endif

	@echo
	@echo "Done!"
	@echo

all: aiesim

clean:
	$(RMDIR) Emulation-AIE

.PHONY: clean incremental
incremental: clean all
