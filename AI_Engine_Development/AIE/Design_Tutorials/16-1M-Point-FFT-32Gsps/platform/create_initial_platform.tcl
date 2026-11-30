#
# Copyright (C) 2024-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#

set currpath [pwd]

create_project custom_pfm_vck190 $currpath/custom_pfm_vck190 
set_property board_part xilinx.com:vck190:part0:* [current_project]
create_bd_design "ext_platform" -mode batch
instantiate_example_design -template xilinx.com:design:base_ext_platform:1.0 -design ext_platform -options { Clock_Options.VALUE {clk_out1 104.16667 0 false clk_out2 156.25 1 false clk_out3 312.5 2 true clk_out4 520.83333 3 false clk_out5 625 4 false} Include_AIE.VALUE true Include_BDC.VALUE false Include_DDR.VALUE true}
update_compile_order -fileset sources_1


set_property -dict [list \
  CONFIG.CLKOUT_USED {true,true,true,false,false,false,false} \
  CONFIG.CLKOUT_REQUESTED_OUT_FREQUENCY {625.000,520.83333,104.16667,100.000,100.000,100.000,100.000} \
] [get_bd_cells /clk_wizard_0]


create_bd_cell -type ip -vlnv xilinx.com:ip:proc_sys_reset proc_sys_reset_reg
connect_bd_net [get_bd_pins /clk_wizard_0/clk_out3] [get_bd_pins /proc_sys_reset_reg/slowest_sync_clk]
connect_bd_net [get_bd_pins /CIPS_0/pl0_resetn]     [get_bd_pins /proc_sys_reset_reg/ext_reset_in]
connect_bd_net [get_bd_pins /clk_wizard_0/locked]   [get_bd_pins /proc_sys_reset_reg/dcm_locked]

set_property PFM.CLOCK { \
  clk_out3    {id "0" is_default "false" proc_sys_reset "/proc_sys_reset_reg" status "fixed"} \
  clk_out1_o3 {id "1" is_default "false" proc_sys_reset "/proc_sys_reset_o4"  status "fixed_non_ref"} \
  clk_out1_o2 {id "2" is_default "true"  proc_sys_reset "/proc_sys_reset_o4"  status "fixed_non_ref"} \
  clk_out2    {id "3" is_default "false" proc_sys_reset "/proc_sys_reset_1"   status "fixed"} \
  clk_out1_o1 {id "4" is_default "false" proc_sys_reset "/proc_sys_reset_o4"  status "fixed_non_ref"} \
  clk_out1_o4 {id "5" is_default "false" proc_sys_reset "/proc_sys_reset_o4"  status "fixed_non_ref"} \
} [get_bd_cells /clk_wizard_0]

validate_bd_design
save_bd_design
update_compile_order -fileset sources_1
open_bd_design {$currpath/custom_pfm_vck190/custom_pfm_vck190.srcs/sources_1/bd/ext_platform/ext_platform.bd}
generate_target all [get_files  $currpath/custom_pfm_vck190/custom_pfm_vck190.srcs/sources_1/bd/ext_platform/ext_platform.bd]
catch { config_ip_cache -export [get_ips -all ext_platform_CIPS_0_0] }
catch { config_ip_cache -export [get_ips -all ext_platform_Master_NoC_0] }
catch { config_ip_cache -export [get_ips -all ext_platform_noc_ddr_0] }
catch { config_ip_cache -export [get_ips -all ext_platform_ai_engine_0_0] }
catch { config_ip_cache -export [get_ips -all ext_platform_ConfigNoc_0] }
catch { config_ip_cache -export [get_ips -all ext_platform_noc_lpddr0_0] }
catch { config_ip_cache -export [get_ips -all ext_platform_noc_lpddr1_0] }
catch { config_ip_cache -export [get_ips -all ext_platform_aggr_noc_0] }
catch { config_ip_cache -export [get_ips -all ext_platform_ctrl_smc_0] }
catch { config_ip_cache -export [get_ips -all ext_platform_axi_intc_0_0] }
catch { config_ip_cache -export [get_ips -all ext_platform_clk_wizard_0_0] }
catch { config_ip_cache -export [get_ips -all ext_platform_proc_sys_reset_o4_0] }
catch { config_ip_cache -export [get_ips -all ext_platform_proc_sys_reset_1_0] }
export_ip_user_files -of_objects [get_files $currpath/custom_pfm_vck190/custom_pfm_vck190.srcs/sources_1/bd/ext_platform/ext_platform.bd] -no_script -sync -force -quiet
create_ip_run [get_files -of_objects [get_fileset sources_1] $currpath/custom_pfm_vck190/custom_pfm_vck190.srcs/sources_1/bd/ext_platform/ext_platform.bd]
launch_runs [get_runs *_synth*] -jobs 8
wait_on_runs [get_runs *_synth*]
export_simulation -of_objects [get_files $currpath/custom_pfm_vck190/custom_pfm_vck190.srcs/sources_1/bd/ext_platform/ext_platform.bd] -directory $currpath/custom_pfm_vck190/custom_pfm_vck190.ip_user_files/sim_scripts -ip_user_files_dir $currpath/custom_pfm_vck190/custom_pfm_vck190.ip_user_files -ipstatic_source_dir $currpath/custom_pfm_vck190/custom_pfm_vck190.ip_user_files/ipstatic -lib_map_path [list {modelsim=$currpath/custom_pfm_vck190/custom_pfm_vck190.cache/compile_simlib/modelsim} {questa=$currpath/custom_pfm_vck190/custom_pfm_vck190.cache/compile_simlib/questa} {xcelium=$currpath/custom_pfm_vck190/custom_pfm_vck190.cache/compile_simlib/xcelium} {vcs=$currpath/custom_pfm_vck190/custom_pfm_vck190.cache/compile_simlib/vcs} {riviera=$currpath/custom_pfm_vck190/custom_pfm_vck190.cache/compile_simlib/riviera}] -use_ip_compiled_libs -force -quiet
set_property platform.name {vck190} [current_project]
set_property platform.version {1.0} [current_project]
set_property pfm_name {xilinx:vck190:vck190:1.0} [get_files -all $currpath/custom_pfm_vck190/custom_pfm_vck190.srcs/sources_1/bd/ext_platform/ext_platform.bd]
set_property platform.uses_pr {false} [current_project]
write_hw_platform -force -file $currpath/custom_pfm_vck190/custom_platform_vck190.xsa
