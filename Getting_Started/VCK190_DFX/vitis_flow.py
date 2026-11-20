# SPDX-License-Identifier: MIT
# Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.

"""Scripted version of the VCK190 DFX Vitis Unified IDE flow.

Run it with the Vitis Python interpreter, for example:

    vitis -s vitis_flow.py --workspace ./VCK190_DFX --steps all

Steps (comma separated, or "all"):
  prepare       Copy the VCK190 QEMU prebuilt from $YOCTO_ARTIFACTS into
                <workspace>/qemu_combined and make it writable
  examples      Point the Installed Examples Repository to a git repository
                (--examples-url, --examples-dir, --examples-branch) and sync it,
                to get the updated DFX template
  create        Create the integration project from the DFX template on the
                vck190_base_dfx platform (EDF packaging mode). The template also
                creates the components and the system projects of both tasks
  build         Build the containers task1 and task2 of the integration project
                for hw_emu and hw
  package       Build the task1 and task2 hw_emu system projects
  emulate       Start the emulator for --task (default task2) with the QEMU
                config file; the Pre-Emulator Command that deploys BOOT.bin is
                derived automatically
  stop          Stop the emulator
  configure_hw  Set enable_aie_debug=false and include_dtbo=true in package.cfg
                of the Task 1 and Task 2 hw system projects
  package_hw    Build the Task 1 and Task 2 hw system projects
  stage_hw      Copy the Task 2 container.xclbin as container1.xclbin into the
                Task 1 package folder, add it to copyToTarget of the Task 1
                launch.json and set the command-line arguments to
                "./container.xclbin ./container1.xclbin"

"all" runs prepare, create, build, package and emulate (examples is not part of
"all"). Running the launch.json configuration that executes the host application
is a GUI action and is not part of this script.

Environment:
  XILINX_VITIS     Vitis install (set by settings64.sh)
  YOCTO_ARTIFACTS  Folder with the downloaded EDF artifacts
"""

import argparse
import json
import os
import shutil
import sys

import vitis

PLATFORM = "vck190_base_dfx"
TEMPLATE = "installed_examples/aie_system_examples/aie_dfx_design"
INTEGRATION = "vck190_aie_dfx_design"
CONTAINERS = ("task1", "task2")
TASK1_HW = INTEGRATION + "_task1_sys_hw"
TASK2_HW = INTEGRATION + "_task2_sys_hw"
SDK = "amd-cortexa72-common_meta-edf-app-sdk"
SYSROOT_REL = os.path.join("sdk", "sysroots", "cortexa72-cortexa53-amd-linux")
QEMU_PREBUILT = "amd-cortexa72-common_vck190_qemu_prebuilt"
ALL_STEPS = ["prepare", "examples", "create", "build", "package", "emulate", "stop",
             "configure_hw", "package_hw", "stage_hw"]
DEFAULT_STEPS = ["prepare", "create", "build", "package", "emulate"]


def parse_args():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--workspace", default="VCK190_DFX", help="Vitis workspace directory (default: VCK190_DFX)")
    p.add_argument("--steps", default="all", help="Comma separated steps or 'all'")
    p.add_argument("--sysroot", help="EDF sysroot; default: <YOCTO_ARTIFACTS>/%s/%s" % (SDK, SYSROOT_REL))
    p.add_argument("--qemu-config", help="combined.qemuboot.conf; default: <workspace>/qemu_combined/%s/combined.qemuboot.conf" % QEMU_PREBUILT)
    p.add_argument("--task", default="task2", choices=CONTAINERS, help="Task whose hw_emu system project is emulated (default: task2)")
    p.add_argument("--examples-url", help="Git URL of the examples repository (examples step)")
    p.add_argument("--examples-dir", help="Local directory of the examples repository (examples step)")
    p.add_argument("--examples-branch", default="2026.2", help="Branch of the examples repository (default: 2026.2)")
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


def configure_package_cfg(workspace, project):
    """enable_aie_debug=false and include_dtbo=true in the [package] section."""
    cfg = os.path.join(workspace, project, "package", "package.cfg")
    with open(cfg) as f:
        lines = f.read().splitlines()
    out, in_package, seen = [], False, set()
    for line in lines:
        key = line.split("=")[0].strip()
        if line.strip().startswith("["):
            in_package = line.strip() == "[package]"
        if in_package and key == "enable_aie_debug":
            line = "enable_aie_debug=false"
        if in_package and key == "include_dtbo":
            line = "include_dtbo=true"
        if in_package and key in ("enable_aie_debug", "include_dtbo"):
            seen.add(key)
        out.append(line)
    for key, value in (("enable_aie_debug", "false"), ("include_dtbo", "true")):
        if key not in seen:
            out.append("%s=%s" % (key, value))
    with open(cfg, "w") as f:
        f.write("\n".join(out) + "\n")


def stage_second_xclbin(workspace):
    """Copy the Task 2 xclbin as container1.xclbin into the Task 1 package folder
    and extend the Task 1 hardware launch configuration."""
    src = os.path.join(workspace, TASK2_HW, "build", "hw", "package", "container.xclbin")
    pkg = os.path.join(workspace, TASK1_HW, "build", "hw", "package")
    if not os.path.isfile(src):
        sys.exit("ERROR: %s not found (run package_hw first)." % src)
    shutil.copy2(src, os.path.join(pkg, "container1.xclbin"))

    launch = os.path.join(workspace, TASK1_HW, "_ide", "launch.json")
    with open(launch) as f:
        data = json.load(f)
    entry = {"source": "${workspaceFolder}/%s/build/hw/package/container1.xclbin" % TASK1_HW,
             "destination": "/media"}
    for cfg in data.get("configurations", []):
        if cfg.get("debugType") == "tcf_hw":
            copy = cfg.setdefault("copyToTarget", [])
            if entry not in copy:
                copy.append(entry)
            cfg["arguments"] = "./container.xclbin ./container1.xclbin"
    with open(launch, "w") as f:
        json.dump(data, f, indent=2)
        f.write("\n")


def main():
    args = parse_args()
    steps = DEFAULT_STEPS if args.steps == "all" else [s.strip() for s in args.steps.split(",")]
    for s in steps:
        if s not in ALL_STEPS:
            sys.exit("ERROR: unknown step '%s'. Valid: %s" % (s, ", ".join(ALL_STEPS)))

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

    if "examples" in steps:
        if not (args.examples_url and args.examples_dir):
            sys.exit("ERROR: the examples step needs --examples-url and --examples-dir.")
        repo = client.get_example_repo(name="installed_examples")
        repo.local_directory = os.path.abspath(args.examples_dir)
        repo.type = "ACCL_APP"
        repo.git_url = args.examples_url
        repo.git_branch = args.examples_branch
        client.update_example_repo(repo)
        client.sync_git_example_repo(name="installed_examples")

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
            for container in CONTAINERS:
                proj.build_container(target=target, build_comps=False, container_name=container)

    if "package" in steps:
        for task in CONTAINERS:
            proj = client.get_sys_project(name="%s_%s_sys_hw_emu" % (INTEGRATION, task))
            proj.build(target="hw_emu", build_comps=False)

    if "emulate" in steps:
        if not os.path.isfile(qemu_config):
            sys.exit("ERROR: QEMU config not found: %s (run the prepare step)" % qemu_config)
        name = "%s_%s_sys_hw_emu" % (INTEGRATION, args.task)
        proj = client.get_sys_project(name=name)
        pre_cmd = proj.get_pre_emulator_command(qemu_config=qemu_config)
        proj.start_emulator(qemu_config=qemu_config, pre_emulator_command=pre_cmd,
                            aie=True, block=False, port=args.port)
        print("Emulator started. Run the launch.json configuration of %s in the IDE." % name)

    if "stop" in steps:
        proj = client.get_sys_project(name="%s_%s_sys_hw_emu" % (INTEGRATION, args.task))
        proj.stop_emulator(aie=True)

    # configure_hw, package_hw and stage_hw run in this order for the board.
    if "configure_hw" in steps:
        for project in (TASK1_HW, TASK2_HW):
            configure_package_cfg(workspace, project)

    if "package_hw" in steps:
        for project in (TASK1_HW, TASK2_HW):
            proj = client.get_sys_project(name=project)
            proj.build(target="hw", build_comps=False)

    if "stage_hw" in steps:
        stage_second_xclbin(workspace)

    if hasattr(vitis, "dispose"):
        vitis.dispose()


if __name__ == "__main__":
    main()
