#
# Copyright (C) 2024 - 2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: X11
#

import vitis
import sys
import os

app_path= os.getcwd()
cmd_args=len(sys.argv)
args=str(sys.argv)

client = vitis.create_client()
client.set_workspace(path="./workspace")

if cmd_args == 1:
    xsa=app_path+"/../vivado/build/xsa_platform/custom_platform_vck190.xsa"
else:
    xsa=app_path+"/"+sys.argv[1]
    

if (not os.path.isdir("./workspace/simple_aie_application")):
    comp = client.create_aie_component(name="simple_aie_application", platform = xsa, template = "installed_aie_examples/simple")

comp = client.get_component(name="simple_aie_application")
comp.build(target="hw")
