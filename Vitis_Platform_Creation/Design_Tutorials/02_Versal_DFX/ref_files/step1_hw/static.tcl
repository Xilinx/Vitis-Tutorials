#******************************************************************************
# Copyright (C) 2026 Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#******************************************************************************
# Static (DFX) platform: VitisRegion is the reconfigurable partition.  Writes
# static.xsa, rp.xsa and the abstract shell XSA used to create the DFX platform.
source [file join [file dirname [info script]] common.tcl]

create_project project_1 ./project_1 -part $DEVICE_PART -force
set_property board_part $my_board [current_project]
set vitis_top vitis_design
create_bd_design $vitis_top -mode batch
instantiate_example_design -template xilinx.com:design:versal_dfx_platform:* -design $vitis_top -options $DFX_CED_OPTIONS

# Re-apply the apertures of the reconfigurable partition BD to the VitisRegion BDC cell
proc assign_bdc_apertures {rm_bd top_name bdc_cell} {
  puts "INFO: assign_bdc_apertures rm=${rm_bd} top=${top_name}"
  open_bd_design ${rm_bd}
  set aps [dict create]
  foreach x [get_bd_intf_ports] {
    set apertures [get_property -quiet APERTURES ${x}]
    if {[string length ${apertures}] > 0} {
      dict set aps [::bd::utils::get_short_name ${x}] ${apertures}
    }
  }
  # Select the top design explicitly and address the cell by its absolute name
  puts "INFO: top design '${top_name}' file '[get_files -quiet ${top_name}.bd]'; open: [get_bd_designs]"
  if {[lsearch -exact [get_bd_designs -quiet] ${top_name}] < 0} {
    open_bd_design [get_files ${top_name}.bd]
  }
  current_bd_design ${top_name}
  puts "INFO: apertures found: [dict keys ${aps}]; current bd: [current_bd_design]"
  foreach {intf apertures} ${aps} {
    puts "INFO: aperture pin /${bdc_cell}/${intf}"
    set_property APERTURES ${apertures} [get_bd_intf_pins /${bdc_cell}/${intf}]
  }
}
assign_bdc_apertures [get_files VitisRegion.bd] ${vitis_top} VitisRegion

validate_bd_design
save_bd_design
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

# Boot metadata archive (built by the Makefile): v++ --package reads it from the XSA to build BOOT.bin
import_files -norecurse ../metadata.bma
import_files -fileset utils_1 -norecurse $ROOT_DIR/step1_hw/data/timing.tcl
set_property platform.run.steps.opt_design.tcl.pre [get_files timing.tcl] [current_project]

generate_target all [get_files $vitis_top.bd]
update_compile_order -fileset sources_1

set_property platform.platform_state "impl" [current_project]
create_pr_configuration -name config_1 -partitions [list ${vitis_top}_i/VitisRegion:VitisRegion_inst_0]
set_property PR_CONFIGURATION config_1 [get_runs impl_1]

launch_runs synth_1 -jobs 6
wait_on_run synth_1
launch_runs impl_1 -to_step write_device_image -jobs 6
wait_on_run impl_1
open_run impl_1

write_hw_platform -force -fixed -static -file ../static.xsa
write_hw_platform -force -rp ${vitis_top}_i/VitisRegion ../rp.xsa
write_abstract_shell -cell ${vitis_top}_i/VitisRegion -force abstract_shell.dcp
set_param platform.enablePRShellCheckpoint 1
write_hw_platform -force -rp ${vitis_top}_i/VitisRegion ../rp_abstract.xsa
