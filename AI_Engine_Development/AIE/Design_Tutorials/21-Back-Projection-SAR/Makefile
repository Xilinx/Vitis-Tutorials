#
# Copyright (C) 2025-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#
# Author: Mark Rollins

export TARGET        ?= hw_emu

PLATFORM_NAME		= vck190_base

export PLATFORM         = ${PLATFORM_REPO_PATHS}/${PLATFORM_NAME}/${PLATFORM_NAME}.xpfm
export YOCTO_ARTIFACTS  = /proj/yocto/edf/2026.2/stable/Yocto_edf_2026.2_verified_latest/artifacts
export YOCTO_COMMON     = amd-cortexa72-common_meta-edf-app-sdk
export YOCTO_ENV        = ${YOCTO_ARTIFACTS}/${YOCTO_COMMON}/sdk/environment-setup-cortexa72-cortexa53-amd-linux
export SYSROOT          = ${YOCTO_ARTIFACTS}/amd-cortexa72-common_meta-edf-app-sdk/sdk/sysroots/cortexa72-cortexa53-amd-linux

.PHONY:		all dev1 dev8 clean_dev1 clean_dev8 clean_all

all:	dev8

dev1:
	$(MAKE) all -C aie/sar_top_1engine
	$(MAKE) all -C hls/image_buffer_1engine
	$(MAKE) all -C device1

dev8:
	$(MAKE) all -C aie/sar_top_8engine
	$(MAKE) all -C hls/image_buffer_8engine
	$(MAKE) all -C device8

clean_dev1:
	$(MAKE) clean -C aie/sar_top_1engine
	$(MAKE) clean -C hls/image_buffer_1engine
	$(MAKE) clean -C device1

clean_dev8:
	$(MAKE) clean -C aie/sar_top_8engine
	$(MAKE) clean -C hls/image_buffer_8engine
	$(MAKE) clean -C device8

clean_all:
	$(MAKE) clean -C aie/sar_top_1engine
	$(MAKE) clean -C aie/sar_top_8engine
	$(MAKE) clean -C aie/bp_update
	$(MAKE) clean -C aie/cos_lib
	$(MAKE) clean -C aie/diff3dsq
	$(MAKE) clean -C aie/dR_comp
	$(MAKE) clean -C aie/expjx
	$(MAKE) clean -C aie/fmod_floor
	$(MAKE) clean -C aie/ifft2k_async
	$(MAKE) clean -C aie/interp1
	$(MAKE) clean -C aie/sar_engine
	$(MAKE) clean -C aie/sin_lib
	$(MAKE) clean -C aie/sqrt_lib
	$(MAKE) clean -C hls/image_buffer_1engine
	$(MAKE) clean -C hls/image_buffer_8engine
	$(MAKE) clean -C device1
	$(MAKE) clean -C device8
	@/bin/rm -rf matlab/vfs_work

