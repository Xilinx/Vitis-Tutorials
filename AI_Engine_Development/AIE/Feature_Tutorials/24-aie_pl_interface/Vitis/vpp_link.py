#
# Copyright (C) 2024-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: X11
#

import vitis
import sys
import os

app_path= os.getcwd()

client = vitis.create_client()

xsa=sys.argv[1]
design_part=sys.argv[2]
target_sys=sys.argv[3]

client.set_workspace(path="./workspace_"+design_part)


#
#   Create System Project
#

container_options = client.create_container_options(container_name="integration_platform",hw_design=app_path+"/../Vivado/build/xsa_platform/"+xsa,aie_component=["simple_aie_app"])
proj = client.create_integration_project(name="integration_project" , build_output_type="xsa" , container_options=container_options)

#
#   Edit linker configuration
#
cfg = client.get_config_file(proj.project_location+'/hw_link/integration_platform-link.cfg')
cfg.add_values(section='connectivity', key='sc', values=['master_axi_1:ai_engine_0.PLIO_i_0'])
cfg.add_values(section='connectivity', key='sc', values=['ai_engine_0.PLIO_o_0:slave_axi_1'])

if (design_part=="4"):
    cfg.add_values(section='debug', key='aie.chipscope', values=['PLIO_i_0'])
    cfg.add_values(section='debug', key='aie.chipscope', values=['PLIO_o_0'])

proj.build(target = target_sys)

vitis.dispose()
