#******************************************************************************
# Copyright (C) 2026 Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#******************************************************************************
# Board-specific Vivado settings of the segmented configuration tutorial (BOARD=vrk160).

# Folder of this file (bd_update.tcl is next to it)
set BOARD_TCL_DIR [file dirname [file normalize [info script]]]

# The VRK160 device is an early access part in 2026.2
enable_beta_device*

# Board part: VRK160
set BOARD_PART_FILTER xilinx.com:vrk160:*

# Builds the block design: the EDF base example design, extended by bd_update.tcl
# (segmented configuration, platform clock, interrupt controller and platform properties).
proc board_create_bd { bd_name } {
    instantiate_example_design -template xilinx.com:design:edf_base:* -design $bd_name
    validate_bd_design
    save_bd_design
    source [file join $::BOARD_TCL_DIR bd_update.tcl]
}

# Called before the hardware XSA is written
proc board_pre_export_hw { } {
    set_property platform.platform_state "pre_synth" [current_project]
}
