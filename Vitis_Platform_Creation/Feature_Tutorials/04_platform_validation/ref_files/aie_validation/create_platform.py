#/*
#Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT
#*/

import argparse
import os
import vitis

parser = argparse.ArgumentParser()
parser.add_argument("--name", type=str, dest="platform_name", default="fixed_platform")
parser.add_argument("--hw", type=str, dest="xsa_path", required=True)
parser.add_argument("--emu", action="store_true", dest="emu",
                    help="the XSA is a hardware emulation XSA (hw_emu flow)")
parser.add_argument("--lib", action="append", default=[], dest="libs",
                    help="BSP library to add to the standalone domain (repeatable)")
parser.add_argument("--cpu", type=str, dest="cpu", default="psv_cortexa72_0")
args = parser.parse_args()

client = vitis.create_client()
workspace_path = os.path.join(os.getcwd(), "ws")
client.set_workspace(path=workspace_path)

# A fixed XSA that comes from a hardware-emulation link is an emulation design.
if args.emu:
    platform = client.create_platform_component(name=args.platform_name, emu_design=args.xsa_path, os="standalone", cpu=args.cpu)
else:
    platform = client.create_platform_component(name=args.platform_name, hw_design=args.xsa_path, os="standalone", cpu=args.cpu)
platform = client.get_component(name=args.platform_name)
if args.libs:
    domain = platform.get_domain("standalone_" + args.cpu)
    for lib in args.libs:
        domain.set_lib(lib_name=lib)
status = platform.build()
