#
# Copyright (C) 2024-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#

import vitis
import sys
import os

app_path= os.getcwd()
cmd_args=len(sys.argv)
args=str(sys.argv)

client = vitis.create_client()
client.update_workspace(path="./workspace")

if cmd_args == 1:
    xsa=app_path+"/../vivado/build/xsa_platform/custom_platform_vck190.xsa"
else:
    xsa=app_path+"/"+sys.argv[1]

#
#   Create Integration Project
#

if (not os.path.isdir("./workspace/simple_aie_application_system_project")):
    container_options = client.create_container_options(container_name="integration_platform",hw_design=xsa,kernels=["mm2s", "s2mm"],aie_component=["simple_aie_application"])

    proj = client.create_integration_project(name="simple_aie_application_integration_project" , build_output_type="xsa" , container_options=container_options)
    proj = client.get_sys_project(name="simple_aie_application_integration_project")

    cfg = client.get_config_file(proj.project_location+'/hw_link/integration_platform-link.cfg')
    cfg.add_values(section='connectivity', key='sc', values=['mm2s_1.s:ai_engine_0.mygraph_in'])
    cfg.add_values(section='connectivity', key='sc', values=['ai_engine_0.mygraph_out:s2mm_1.s'])
else:
    proj = client.get_sys_project(name="simple_aie_application_integration_project")

proj.build_container(target = "hw_emu",build_comps = False, container_name = "integration_platform")
proj.build_container(target = "hw",build_comps = False, container_name = "integration_platform")



