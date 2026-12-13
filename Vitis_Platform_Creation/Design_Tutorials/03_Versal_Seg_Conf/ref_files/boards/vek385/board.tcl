#******************************************************************************
# Copyright (C) 2026 Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#******************************************************************************
# Board-specific Vivado settings of the segmented configuration tutorial (BOARD=vek385).

# Board part: VEK385 Rev B, from the board files shipped with Vivado
set BOARD_PART_FILTER xilinx.com:vek385_1:part0:*

# Builds the block design: the Versal Embedded Extensible Platform example design.
# The example design includes the AI Engine and uses segmented configuration on the Master_NoC.
proc board_create_bd { bd_name } {
    instantiate_example_design -template xilinx.com:design:base_ext_platform:* -design $bd_name -options { Include_AIE.VALUE true }
}

# Called before the hardware XSA is written: pre-synthesis platform with the golden NoC solution
proc board_pre_export_hw { } {
    set_property platform.platform_state "pre_synth" [current_project]
    set golden_ncr [glob $::env(XILINX_VIVADO)/data/xhub/ced/XilinxCEDStore/ced/Xilinx/IPI/Versal_Embedded_Extensible_Platform/1.0/golden_ncr/vek385_revb_*.ncr]
    set_property NOC_SOLUTION_FILE [file normalize [lindex $golden_ncr 0]] [get_runs impl_1]
}
