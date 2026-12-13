#******************************************************************************
# Copyright (C) 2026 Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#******************************************************************************
# Extensible hardware design (segmented configuration) for the board selected
# with BOARD. Writes the hardware XSA or the hardware emulation XSA, each with
# its boot metadata archive (BMA) embedded.
#
# Usage: vivado -mode batch -source hw.tcl -tclargs <hw|hw_emu> <bma file> <board folder> <xsa file>
if { $argc != 4 } {
    puts "ERROR: usage: -tclargs <hw|hw_emu> <bma file> <board folder> <xsa file>"
    exit 1
}
set TARGET    [lindex $argv 0]
set BMA       [lindex $argv 1]
set BOARD_DIR [lindex $argv 2]
set XSA       [lindex $argv 3]

# Board specific part: BOARD_PART_FILTER, board_create_bd and board_pre_export_hw
source $BOARD_DIR/board.tcl

# Board files shipped with Vivado
set_param board.repoPaths $::env(XILINX_VIVADO)/data/xhub/boards/XilinxBoardStore/boards/Xilinx
set my_board [get_board_parts $BOARD_PART_FILTER -latest_file_version]

create_project project_1 ./project_1 -part [get_property PART_NAME [get_board_parts $my_board]] -force
set_property board_part $my_board [current_project]
set_property PREFERRED_SIM_MODEL "tlm" [current_project]

# Note: instantiating an example design overwrites the variable design_name,
# so the block design name is kept in a variable of its own.
set bd_name vitis_design
create_bd_design $bd_name -mode batch
board_create_bd $bd_name

validate_bd_design
save_bd_design

# Boot metadata archive: v++ --package reads it from the XSA to build BOOT.bin and the device tree
import_files -norecurse $BMA

generate_target all [get_files $bd_name.bd]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

if { $TARGET eq "hw_emu" } {
    launch_simulation -scripts_only
    launch_simulation -step compile
    launch_simulation -step elaborate
    write_hw_platform -hw_emu -force -file $XSA
} else {
    # Pre-synthesis XSA: v++ implements the design when it links the kernels
    board_pre_export_hw
    write_hw_platform -hw -force -file $XSA
}
