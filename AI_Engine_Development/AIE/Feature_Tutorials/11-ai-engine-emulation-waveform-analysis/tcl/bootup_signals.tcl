# /*
# Copyright (C) 2023-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
# */

# Removes all waves from the viewer
remove_wave -of [get_wave_config] [get_waves -of [get_wave_config] *]

set cips_intf [get_objects -r $scope_path/CIPS_0/PMC_NOC_AXI_0 -filter {type==proto_inst}]
add_wave $cips_intf

set cips_intf [get_objects -r $scope_path/Master_NoC/S07_AXI -filter {type==proto_inst}]
add_wave $cips_intf

set cips_intf [get_objects -r $scope_path/ai_engine_0/S00_AXI -filter {type==proto_inst}]
add_wave $cips_intf
