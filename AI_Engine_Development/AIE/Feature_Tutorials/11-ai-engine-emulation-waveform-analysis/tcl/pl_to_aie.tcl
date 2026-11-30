# /*
# Copyright (C) 2023-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
# */

# Removes all waves from the viewer
remove_wave -of [get_wave_config] [get_waves -of [get_wave_config] *]

set CIPS [add_wave_group CIPS]
set pl_intf [get_objects -r $scope_path/CIPS_0/M_AXI_FPD -filter {type==proto_inst}]
add_wave -into $CIPS $pl_intf

set NOISE [add_wave_group NOISE]
set pl_intf [get_objects -r $scope_path/VitisRegion/random_noise_1/* -filter {type==proto_inst}]
add_wave -into $NOISE $pl_intf

set AIENGINE [add_wave_group AIENGINE]
set cips_intf [get_objects -r $scope_path/ai_engine_0/S00_AXI -filter {type==proto_inst}]
add_wave -into $AIENGINE $cips_intf
