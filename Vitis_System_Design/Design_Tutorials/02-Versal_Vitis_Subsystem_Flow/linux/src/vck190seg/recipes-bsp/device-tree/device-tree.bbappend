#
# Copyright (C) 2021-2022, Xilinx, Inc. All rights reserved.
# Copyright (C) 2022-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI                 += "file://system-conf.dtsi"
EXTRA_OVERLAYS           = "system-user.dtsi"

