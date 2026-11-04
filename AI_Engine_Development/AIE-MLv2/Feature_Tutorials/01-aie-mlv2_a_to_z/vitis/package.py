#
# Copyright (C) 2024 - 2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#

import vitis
import sys
import os

cmd_args=len(sys.argv)

client = vitis.create_client()
client.update_workspace(path="./workspace")

if cmd_args == 1:
        target_sys="hw"
else:
    target_sys=sys.argv[1]

app_path= os.getcwd()
platform_name="AIE_A-to-Z_pfm_vek385_1"
platform_path=app_path+"/workspace/"+platform_name+"/export/"+platform_name+"/"+platform_name+".xpfm"

proj = client.create_sys_project(name="A-to-Z_system_project", platform=platform_path, template="empty_accelerated_application", packaging_mode="edf")
proj = client.get_sys_project(name="A-to-Z_system_project")   

proj = proj.add_component(name="simple_aie_application")
proj = proj.add_component(name="A-to-Z_app")

cfg = client.get_config_file(path=app_path+"/workspace/A-to-Z_system_project/package/package.cfg")

cfg.set_value(section="package", key="defer_aie_run", value="true")

proj.build(target = "hw",build_comps = False)

proj.build(target=target_sys)

vitis.dispose()
