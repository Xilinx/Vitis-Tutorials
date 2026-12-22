#******************************************************************************
# Copyright (C) 2026 Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#******************************************************************************
# Hardware emulation platform XSA (no implementation needed).
source [file join [file dirname [info script]] common.tcl]

create_project project_hw_emu ./project_hw_emu -part $DEVICE_PART -force
set_property board_part $my_board [current_project]
set_property PREFERRED_SIM_MODEL "tlm" [current_project]
create_bd_design vitis_design_hw_emu -mode batch
instantiate_example_design -template $EMU_CED_TEMPLATE -design vitis_design_hw_emu
validate_bd_design
save_bd_design
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

import_files -norecurse ../metadata.bma
source $ROOT_DIR/step1_hw/data/questa_sim.tcl
generate_target all [get_files vitis_design_hw_emu.bd]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

launch_simulation -scripts_only
launch_simulation -step compile
launch_simulation -step elaborate
write_hw_platform -hw_emu -force -file ../hw_emu.xsa
