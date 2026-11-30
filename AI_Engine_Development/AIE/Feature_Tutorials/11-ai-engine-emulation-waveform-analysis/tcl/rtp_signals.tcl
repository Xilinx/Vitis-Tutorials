# /*
# Copyright (C) 2023-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
# */

# Removes all waves from the viewer
remove_wave -of [get_wave_config] [get_waves -of [get_wave_config] *]

set CIPS [add_wave_group CIPS]
set pl_intf [get_objects -r $scope_path/CIPS_0/FPD_CCI_NOC_0 -filter {type==proto_inst}]
add_wave -into $CIPS $pl_intf

set pl_intf [get_objects -r $scope_path/Master_NoC/S00_AXI -filter {type==proto_inst}]
add_wave -into $CIPS $pl_intf


set AIENGINE [add_wave_group AIENGINE]
set aie_intf [get_objects -r $scope_path/ai_engine_0/S00_AXI -filter {type==proto_inst}]
add_wave -into $AIENGINE $aie_intf
