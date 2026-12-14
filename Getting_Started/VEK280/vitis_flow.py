# SPDX-License-Identifier: MIT
# Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.

"""Scripted version of the VEK280 Vitis Unified IDE flow.

Run it with the Vitis Python interpreter, for example:

    vitis -s vitis_flow.py --workspace ./VEK280 --steps all

Steps (comma separated, or "all"):
  prepare     Copy the VEK280 QEMU prebuilt from $YOCTO_ARTIFACTS into
              <workspace>/qemu_combined and make it writable
  create      Create the integration project from the aie-ml_sys_design template on
              the vek280_base platform (EDF packaging mode). The template also
              creates the components and the system projects
              VEK280_aie-ml_sys_design_sys_hw_emu and VEK280_aie-ml_sys_design_sys_hw
  build       Build the integration project container for hw_emu
  build_hw    Build the integration project container for hw (full hardware
              implementation, takes hours; only needed for the board)
  package     Build the VEK280_aie-ml_sys_design_sys_hw_emu system project (Build All)
  package_hw  Build the VEK280_aie-ml_sys_design_sys_hw system project (Build All)
  emulate     Start the emulator with the QEMU config file; the Pre-Emulator
              Command that deploys BOOT.bin is derived automatically. The
              host application is not run (use launch.json in the IDE)
  run         Run the host application in hardware emulation without the IDE:
              stage host.exe, container.xclbin and an on-board script on partition 2 of the private root file
              system image, start the emulator, run the script on the emulated
              board and wait for it to end. The step fails if the run does not
              print TEST PASSED
  stop        Stop the emulator

"all" runs prepare, create, build, package and run.

Environment:
  XILINX_VITIS     Vitis install (set by settings64.sh)
  YOCTO_ARTIFACTS  Folder with the downloaded EDF artifacts
"""

import argparse
import os
import shutil
import subprocess
import sys

import vitis

PLATFORM = "vek280_base"
TEMPLATE = "installed_examples/aie_system_examples/aie-ml_sys_design"
INTEGRATION = "VEK280_aie-ml_sys_design"
SYS_HW_EMU = INTEGRATION + "_sys_hw_emu"
SYS_HW = INTEGRATION + "_sys_hw"
AIE_COMP = INTEGRATION + "_aie"
HOST_COMP = INTEGRATION + "_host"
CONTAINER = "binary_container_1"
SDK = "amd-cortexa72-common_meta-edf-app-sdk"
SYSROOT_REL = os.path.join("sdk", "sysroots", "cortexa72-cortexa53-amd-linux")
QEMU_PREBUILT = "amd-cortexa72-common_vek280_qemu_prebuilt"
ALL_STEPS = ["prepare", "create", "build", "build_hw", "package", "package_hw", "emulate", "run", "stop"]
DEFAULT_STEPS = ["prepare", "create", "build", "package", "run"]
SECTOR_SIZE = 512       # sector size of the .wic.qemu-sd image
RUN_DEVICE = "/dev/sda2"  # partition 2 of the image, /media on the emulated board
EMBEDDED_EXEC = """#!/bin/bash
export XCL_EMULATION_MODE=hw_emu
export LD_LIBRARY_PATH=/mnt:/tmp:$LD_LIBRARY_PATH; export XILINX_VITIS=/mnt; export PATH=$PATH:/sbin; export XILINX_XRT=/usr
[ -f platform_desc.txt ] && cp platform_desc.txt /etc/xocl.txt
for i in $(seq 1 15); do
  ./host.exe container.xclbin 2>&1 | tee /tmp/host.out; rc=${PIPESTATUS[0]}
  if grep -q "No such device" /tmp/host.out; then echo "INFO: XRT device not ready yet, retry $i"; sleep 10; continue; fi
  break
done
if [ $rc -ne 0 ]; then echo "ERROR: Embedded host run failed, RC=$rc"; echo "TEST FAILED"; exit $rc; fi
echo "INFO: Embedded host run completed."
"""

def parse_args():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--workspace", default="VEK280", help="Vitis workspace directory (default: VEK280)")
    p.add_argument("--steps", default="all", help="Comma separated steps or 'all'")
    p.add_argument("--sysroot", help="EDF sysroot; default: <YOCTO_ARTIFACTS>/%s/%s" % (SDK, SYSROOT_REL))
    p.add_argument("--qemu-config", help="combined.qemuboot.conf; default: <workspace>/qemu_combined/%s/combined.qemuboot.conf" % QEMU_PREBUILT)
    p.add_argument("--aie-debug-off", action="store_true",
                   help="Set enable_aie_debug=false in package.cfg of the system projects (workaround for CR-1283229: "
                        "the template default halts the AI Engine in the VCK190 emulation)")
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


def stage_run_files(workspace, sysroot, qemu_config, xpfm):
    """Copy the files that the host application needs onto partition 2 of the
    private root file system image (/media on the emulated board)."""
    package = os.path.join(workspace, SYS_HW_EMU, "build", "hw_emu", "package")
    host = os.path.join(workspace, HOST_COMP, "build", HOST_COMP)
    stage = os.path.join(workspace, "emu_stage")
    qemu_dir = os.path.dirname(qemu_config)
    images = sorted(f for f in os.listdir(qemu_dir)
                    if f.startswith("edf-platform-disk-image") and f.endswith(".rootfs.wic.qemu-sd"))
    if not images:
        sys.exit("ERROR: no root file system image (.rootfs.wic.qemu-sd) in %s" % qemu_dir)
    image = os.path.join(qemu_dir, images[0])
    sources = [(host, "host.exe"),
               (os.path.join(package, "container.xclbin"), "container.xclbin"),
               ]
    os.makedirs(stage, exist_ok=True)
    for src, name in sources:
        if not os.path.isfile(src):
            sys.exit("ERROR: %s not found. Run the build and package steps first." % src)
        shutil.copy(src, os.path.join(stage, name))
    script = os.path.join(stage, "embedded_exec.sh")
    with open(script, "w") as f:
        f.write(EMBEDDED_EXEC)
    os.chmod(script, 0o755)
    # emconfig.json for the hardware emulation host
    with open(os.path.join(stage, "emconfigutil.log"), "w") as log:
        subprocess.check_call(["emconfigutil", "--platform", xpfm, "--nd", "1"],
                              cwd=stage, stdout=log, stderr=subprocess.STDOUT)
    files = [n for _, n in sources] + ["embedded_exec.sh", "emconfig.json"]
    # wic needs the environment of the EDF application SDK, not the Vitis one
    sdk_env = os.path.join(sysroot.split("/sysroots/")[0],
                           "environment-setup-cortexa72-cortexa53-amd-linux")
    cmds = ["unset LD_LIBRARY_PATH PYTHONHOME PYTHONPATH", "source '%s'" % sdk_env]
    cmds += ["wic cp --sector-size=%d '%s' '%s:2'" % (SECTOR_SIZE, os.path.join(stage, n), image) for n in files]
    cmds.append("wic ls --sector-size=%d '%s:2'" % (SECTOR_SIZE, image))
    subprocess.check_call(["bash", "-c", " && ".join(cmds)])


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

    if "create" in steps:
        sysroot = args.sysroot or os.path.join(require_env("YOCTO_ARTIFACTS"), SDK, SYSROOT_REL)
        client.create_system_and_integration_project(
            name=INTEGRATION,
            platform=os.path.join(base_platforms, PLATFORM, PLATFORM + ".xpfm"),
            template=TEMPLATE,
            embedded_component_paths={"sysroot": sysroot},
            packaging_mode="edf")

    if args.aie_debug_off and "create" in steps:
        import glob, re
        for cfg in glob.glob(os.path.join(workspace, INTEGRATION + "_sys_hw*", "package", "package.cfg")):
            text = open(cfg).read()
            open(cfg, "w").write(re.sub(r"enable_aie_debug\s*=\s*true", "enable_aie_debug=false", text))
            print("enable_aie_debug=false in", cfg)

    if "build" in steps:
        proj = client.get_sys_project(name=INTEGRATION)
        proj.build_container(target="hw_emu", build_comps=False, container_name=CONTAINER)

    if "build_hw" in steps:
        proj = client.get_sys_project(name=INTEGRATION)
        proj.build_container(target="hw", build_comps=False, container_name=CONTAINER)

    if "package" in steps:
        proj = client.get_sys_project(name=SYS_HW_EMU)
        proj.build(target="hw_emu", comp_name=[HOST_COMP, AIE_COMP], build_comps=False)

    if "package_hw" in steps:
        proj = client.get_sys_project(name=SYS_HW)
        proj.build(target="hw", comp_name=[HOST_COMP, AIE_COMP], build_comps=False)

    if "emulate" in steps:
        if not os.path.isfile(qemu_config):
            sys.exit("ERROR: QEMU config not found: %s (run the prepare step)" % qemu_config)
        proj = client.get_sys_project(name=SYS_HW_EMU)
        pre_cmd = proj.get_pre_emulator_command(qemu_config=qemu_config)
        proj.start_emulator(qemu_config=qemu_config, pre_emulator_command=pre_cmd,
                            aie=True, block=False, port=args.port)
        print("Emulator started. Run the launch.json configuration of %s in the IDE." % SYS_HW_EMU)

    if "run" in steps:
        if not os.path.isfile(qemu_config):
            sys.exit("ERROR: QEMU config not found: %s (run the prepare step)" % qemu_config)
        sysroot = args.sysroot or os.path.join(require_env("YOCTO_ARTIFACTS"), SDK, SYSROOT_REL)
        stage_run_files(workspace, sysroot, qemu_config,
                        os.path.join(base_platforms, PLATFORM, PLATFORM + ".xpfm"))
        proj = client.get_sys_project(name=SYS_HW_EMU)
        pre_cmd = proj.get_pre_emulator_command(qemu_config=qemu_config)
        # run_app is single-quoted because start_emulator joins the arguments without quoting
        run_app = ("'mount %s /media && cd /media && ./embedded_exec.sh || printf \"TEST %%s\\n\" FAILED'"
                   % RUN_DEVICE)
        ok = proj.start_emulator(qemu_config=qemu_config, pre_emulator_command=pre_cmd,
                                 run_app=run_app, block=True, port=args.port)
        print("hw_emu run %s" % ("complete" if ok else "FAILED"))
        if not ok:
            sys.exit(1)

    if "stop" in steps:
        proj = client.get_sys_project(name=SYS_HW_EMU)
        proj.stop_emulator(aie=True)

    if hasattr(vitis, "dispose"):
        vitis.dispose()


if __name__ == "__main__":
    main()
