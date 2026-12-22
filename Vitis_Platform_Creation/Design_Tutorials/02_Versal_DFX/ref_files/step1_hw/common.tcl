#******************************************************************************
# Copyright (C) 2026 Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#******************************************************************************
# Shared set-up of the Vivado DFX flow: arguments, board files, CED templates.
# Usage: vivado -mode batch -source <script>.tcl -tclargs <board> <ref_files dir>

if { $argc != 2 } {
    puts "ERROR: usage: -tclargs <board> <ref_files dir>"
    exit 1
}
set BOARD    [lindex $argv 0]
set ROOT_DIR [lindex $argv 1]
source $ROOT_DIR/boards/$BOARD/board.tcl

# Install the board files and the Versal DFX example design from the Xilinx stores
if {[file exists local_user_repo]} { file delete -force local_user_repo }
file mkdir local_user_repo
set ::env(XILINX_XHUB_USERAREA_ROOT_DIR) local_user_repo

xhub::get_xstores
xhub::refresh_catalog [xhub::get_xstores xilinx_board_store]
set_param board.repoPaths [get_property LOCAL_ROOT_DIR [xhub::get_xstores xilinx_board_store]]
xhub::install [xhub::get_xitems *${BOARD_PART_FILTER}:*]

xhub::refresh_catalog [xhub::get_xstores Vivado_example_project]
set_param ced.repoPaths [get_property LOCAL_ROOT_DIR [xhub::get_xstores Vivado_example_project]]
# Install only what the store lists: some example designs ship with Vivado already
foreach ced {versal_dfx_platform base_ext_platform} {
    if {![catch {xhub::get_xitems *${ced}*} items] && [llength $items] > 0} {
        catch {xhub::install $items}
    }
}

set my_board [get_board_parts $BOARD_PART_NAME -latest_file_version]
