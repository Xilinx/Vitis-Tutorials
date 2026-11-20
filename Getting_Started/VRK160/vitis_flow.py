# SPDX-License-Identifier: MIT
# Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.

"""Scripted version of the VRK160 Vitis Unified IDE flow.

Run it with the Vitis Python interpreter, for example:

    vitis -s vitis_flow.py --workspace ./VRK160 --steps all

Steps (comma separated, or "all"):
  prepare     Copy the VRK160 QEMU prebuilt from $YOCTO_ARTIFACTS into
              <workspace>/qemu_combined and make it writable
  create      Create the integration project from the aie_sys_design template on
              the vrk160_base platform (EDF packaging mode). The template also
              creates the components and the system projects
              vrk160_aie_sys_design_sys_hw_emu and vrk160_aie_sys_design_sys_hw
  build       Build the integration project containers for hw_emu and hw
  package     Build the vrk160_aie_sys_design_sys_hw_emu system project (Build All)
  package_hw  Build the vrk160_aie_sys_design_sys_hw system project (Build All)
  emulate     Start the emulator with the QEMU config file; the Pre-Emulator
              Command that deploys BOOT.bin is derived automatically
  stop        Stop the emulator

"all" runs prepare, create, build, package and emulate. Running the launch.json
configuration that executes the host application is a GUI action and is not
part of this script.

Environment:
  XILINX_VITIS     Vitis install (set by settings64.sh)
  YOCTO_ARTIFACTS  Folder with the downloaded EDF artifacts
  VITIS_ENABLE_BETA_DEVICES  Beta device patterns; set to xcvr1602 by this script
                             if not already set (the VRK160 device)
  XILINXD_LICENSE_FILE       License file, if not already configured
"""

import argparse
import os
import shutil
import sys

import vitis

PLATFORM = "vrk160_base"
TEMPLATE = "installed_examples/aie_system_examples/aie_sys_design"
INTEGRATION = "vrk160_aie_sys_design"
SYS_HW_EMU = INTEGRATION + "_sys_hw_emu"
SYS_HW = INTEGRATION + "_sys_hw"
AIE_COMP = INTEGRATION + "_aie"
HOST_COMP = INTEGRATION + "_host"
CONTAINER = "binary_container_1"
SDK = "amd-cortexa72-common_meta-edf-app-sdk"
SYSROOT_REL = os.path.join("sdk", "sysroots", "cortexa72-cortexa53-amd-linux")
QEMU_PREBUILT = "amd-cortexa72-common_vrk160_qemu_prebuilt"
ALL_STEPS = ["prepare", "create", "build", "package", "package_hw", "emulate", "stop"]
DEFAULT_STEPS = ["prepare", "create", "build", "package", "emulate"]


def parse_args():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--workspace", default="VRK160", help="Vitis workspace directory (default: VRK160)")
    p.add_argument("--steps", default="all", help="Comma separated steps or 'all'")
    p.add_argument("--sysroot", help="EDF sysroot; default: <YOCTO_ARTIFACTS>/%s/%s" % (SDK, SYSROOT_REL))
    p.add_argument("--qemu-config", help="combined.qemuboot.conf; default: <workspace>/qemu_combined/%s/combined.qemuboot.conf" % QEMU_PREBUILT)
    p.add_argument("--port", type=int, default=1440, help="Emulator port (default: 1440)")
    return p.parse_args()


def require_env(name):
    value = os.environ.get(name)
    if not value:
        sys.exit("ERROR: environment variable %s is not set." % name)
    return value


def make_writable(path):
    for root, dirs, files in os.walk(path):
        for name in dirs + files:
            full = os.path.join(root, name)
            if not os.path.islink(full):
                os.chmod(full, os.stat(full).st_mode | 0o200)
    os.chmod(path, os.stat(path).st_mode | 0o200)


def prepare_qemu(workspace):
    """Make a private, writable copy of the QEMU prebuilt (the emulator start
    copies BOOT.bin into it)."""
    src = os.path.join(require_env("YOCTO_ARTIFACTS"), QEMU_PREBUILT)
    dst = os.path.join(workspace, "qemu_combined", QEMU_PREBUILT)
    if not os.path.isdir(src):
        sys.exit("ERROR: %s not found. Download and unzip the QEMU prebuilt into YOCTO_ARTIFACTS." % src)
    if os.path.islink(dst):
        os.unlink(dst)
    if not os.path.isdir(dst):
        print("Copying %s -> %s (large, may take a while)..." % (src, dst))
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.copytree(src, dst, symlinks=True)
    make_writable(dst)


def main():
    args = parse_args()
    steps = DEFAULT_STEPS if args.steps == "all" else [s.strip() for s in args.steps.split(",")]
    for s in steps:
        if s not in ALL_STEPS:
            sys.exit("ERROR: unknown step '%s'. Valid: %s" % (s, ", ".join(ALL_STEPS)))

    # The VRK160 device (xcvr1602) must be enabled before the IDE backend starts.
    os.environ.setdefault("VITIS_ENABLE_BETA_DEVICES", "xcvr1602")

    workspace = os.path.abspath(args.workspace)
    xilinx_vitis = require_env("XILINX_VITIS")
    base_platforms = os.path.join(xilinx_vitis, "base_platforms")

    # The IDE resolves the platform by name; do not let another repository win.
    repo_paths = os.environ.get("PLATFORM_REPO_PATHS")
    if repo_paths and os.path.abspath(repo_paths) != os.path.abspath(base_platforms):
        print("WARNING: PLATFORM_REPO_PATHS=%s; using %s instead." % (repo_paths, base_platforms))
    os.environ["PLATFORM_REPO_PATHS"] = base_platforms

    qemu_config = args.qemu_config or os.path.join(
        workspace, "qemu_combined", QEMU_PREBUILT, "combined.qemuboot.conf")

    os.makedirs(workspace, exist_ok=True)

    client = vitis.create_client()
    # Initialize the workspace first. The IDE does not accept a folder that
    # already has other content (qemu_combined) but no workspace metadata.
    client.set_workspace(path=workspace)

    if "prepare" in steps:
        prepare_qemu(workspace)

    if "create" in steps:
        sysroot = args.sysroot or os.path.join(require_env("YOCTO_ARTIFACTS"), SDK, SYSROOT_REL)
        client.create_system_and_integration_project(
            name=INTEGRATION,
            platform=os.path.join(base_platforms, PLATFORM, PLATFORM + ".xpfm"),
            template=TEMPLATE,
            embedded_component_paths={"sysroot": sysroot},
            packaging_mode="edf")

    if "build" in steps:
        proj = client.get_sys_project(name=INTEGRATION)
        for target in ("hw_emu", "hw"):
            proj.build_container(target=target, build_comps=False, container_name=CONTAINER)

    if "package" in steps:
        proj = client.get_sys_project(name=SYS_HW_EMU)
        proj.build(target="hw_emu", build_comps=False)

    if "package_hw" in steps:
        proj = client.get_sys_project(name=SYS_HW)
        proj.build(target="hw", build_comps=False)

    if "emulate" in steps:
        if not os.path.isfile(qemu_config):
            sys.exit("ERROR: QEMU config not found: %s (run the prepare step)" % qemu_config)
        proj = client.get_sys_project(name=SYS_HW_EMU)
        pre_cmd = proj.get_pre_emulator_command(qemu_config=qemu_config)
        proj.start_emulator(qemu_config=qemu_config, pre_emulator_command=pre_cmd,
                            aie=True, block=False, port=args.port)
        print("Emulator started. Run the launch.json configuration of %s in the IDE." % SYS_HW_EMU)

    if "stop" in steps:
        proj = client.get_sys_project(name=SYS_HW_EMU)
        proj.stop_emulator(aie=True)

    if hasattr(vitis, "dispose"):
        vitis.dispose()


if __name__ == "__main__":
    main()
