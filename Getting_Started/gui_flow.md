<table class="sphinxhide" style="width:100%;">
  <tr>
    <td align="center">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/logo-white-text.png">
        <img alt="AMD logo" src="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/xilinx-logo.png" width="30%">
      </picture>
      <h1>The Vitis Unified IDE GUI Flow</h1>
      <a href="https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vitis.html">See Vitis™ Development Environment on amd.com</a>
    </td>
  </tr>
</table>

***Version: Vitis 2026.2***

This page describes the GUI flow for **creating** and **building** the design. All boards reuse it, so it is described only here, with one set of screenshots (taken on the VCK190). The board guides refer to this page and do not repeat it. They have only the values that depend on the board (platform, template, project names, SDK, QEMU config file, boot media), the expected output, and the result screenshots.

Do the [one-time environment setup](./environment_setup.md) first.

| Board | Guide |
|---|---|
| VCK190 | [VCK190](./VCK190/README.md) |
| VEK280 | [VEK280](./VEK280/README.md) |
| VRK160 | [VRK160](./VRK160/README.md) |
| VEK385 | [VEK385](./VEK385/README.md) |
| VCK190 (DFX) | [VCK190 DFX](./VCK190_DFX/README.md) (two binary containers, so it has its own creation and build screenshots and extra steps for hardware) |

In the steps below, `<board>` is the board name, `<integration>` is the name of your integration project (the name you enter in step 1.4), `<template>` is the template, and `<sdk>` is the application SDK package. The guide of your board lists all of them.

> **Note:** The screenshots show the VCK190. The pages are the same for the other boards, except for the names and the values listed in the guide of your board.

## 1. Create

You create one system project from a template. The template creates everything else.

1. Start the IDE with `vitis -w ${WS}` (see the [environment setup](./environment_setup.md)). On the Welcome page, in **Get Started**, click **Examples**.

   ![Welcome page](./images/01_welcome_examples.png)

2. Expand **System Design Examples** → **Installed Examples Repository** → **AI Engine System Design Examples**, and select `<template>`.

   ![Select the template](./images/02_select_template.png)

3. Click **Create System Project from Template**.

   ![Create the system project from the template](./images/03_create_from_template.png)

4. Enter the **System project name** (`<integration>`) and the location of your workspace.

   ![Name and location](./images/04_name_and_location.png)

5. On the **Hardware** page, keep **Platform** selected, and choose `<board>_base` from `base_platforms` (flow: **Embedded Accel (EDF)**).

   ![Select the platform](./images/05_select_platform.png)

6. On the **Packaging Mode** page, select **EDF**.
7. On the **Embedded Component Paths** page, set **Sysroot** to the sysroot of the application SDK of your board (`<sdk>`), which you installed in the environment setup:

   ```text
   ${YOCTO_ARTIFACTS}/<sdk>/sdk/sysroots/cortexa72-cortexa53-amd-linux
   ```

   > **Note:** The name of the sysroot folder is the same in every EDF application SDK. It is the name of the toolchain target and it does not tell you which SDK it belongs to. Use the SDK package of your board (see the table in the environment setup). For example, the VEK385 uses the Cortex-A78 SDK, `amd-cortexa78-mali-common_meta-edf-app-sdk`.

   ![Set the sysroot](./images/06_sysroot.png)

8. Click **Next**, then **Finish** on the **Summary** page.

The IDE creates the following from the template. You do not have to create any other project:

| Project or component | Type | Purpose |
|---|---|---|
| `<integration>` | Integration project | Links the PL kernels and the AI Engine graph with the platform and creates the `hw_emu` and `hw` XSAs |
| `<integration>_aie` | AI Engine component | AI Engine graph |
| `<integration>_host` | Application component | Host application |
| `<integration>_<kernel>` | HLS components | PL kernels |
| `<integration>_sys_hw_emu` | System project | Packages the design for hardware emulation |
| `<integration>_sys_hw` | System project | Packages the design for the board |

## 2. Build

Build the integration project once for each target you need:

1. In the **Flow** panel, select the component `<integration>`.
2. Under **HARDWARE EMULATION**, click **Build** next to `LINK - binary_container_1`.
3. Under **HARDWARE**, click **Build** next to `LINK - binary_container_1`. The `hw` build takes longer because it runs the full hardware implementation. You only need it for the board, so you can skip it for hardware emulation.

   ![Build the integration project for hw_emu and hw](./images/07_build_integration.png)

The builds create the `hw_emu` and `hw` XSAs in `<integration>/build/<target>/hw_link/binary_container_1.xsa`. The system projects that the template created use these XSAs.

Then build the system project of the target you want:

1. In the **Flow** panel, select the component `<integration>_sys_hw_emu` (or `<integration>_sys_hw`).
2. Under **HARDWARE EMULATION** (or **HARDWARE**), click **Build All**. This builds the AI Engine and host components and creates the package.

   ![System project for hardware emulation](./images/08_system_project_hw_emu.png)

The package output is in `<integration>_sys_hw_emu/build/hw_emu/package/` (or `<integration>_sys_hw/build/hw/package/`). It contains `BOOT.bin`, `container.xclbin`, and for hardware emulation `launch_hw_emu.sh`.

The template already sets the `--package.defer_aie_run` option, so the host application starts the AI Engine graph itself. You do not need to edit `package.cfg` (the DFX design is the exception, see its guide).

## 3. Run in Hardware Emulation

1. In the **Flow** panel, under **HARDWARE EMULATION**, click **Start Emulator**. In the **Start Emulator** dialog, set **QEMU Config File** to the file in your private QEMU copy (see the [environment setup](./environment_setup.md#4-make-a-private-writable-copy-of-the-qemu-prebuilt)):

   ```text
   ${WS}/qemu_combined/<qemu-prebuilt-package>/combined.qemuboot.conf
   ```

   The **Pre-Emulator Command** is filled in automatically when you select the file. It puts the `BOOT.bin` of your design into the QEMU boot files, so that the emulated board boots your design. How it does this depends on the board (boot partition, or OSPI image), and it also copies the input data for the AI Engine-ML designs. The guide of your board lists what it does. Click **Start** and wait until Linux has booted.
2. Under the system project, open **Settings** → `launch.json`.
3. Click **Run** in the `launch.json` editor. The launch configuration runs the host application on the emulated board.
4. The output of the application appears in the **Output** panel and ends with `TEST PASSED`. The guide of your board shows the expected output and a screenshot of the result.

Hardware emulation is slow. The first iteration can take several minutes of wall-clock time, so wait before you decide that the application has stopped.

## 4. Run on Hardware

1. Build the integration project for **HARDWARE** and the system project `<integration>_sys_hw` (step 2).
2. Boot the board with the EDF image. The boot mode and the boot media (SD card, or OSPI flash and microSD card) are listed in the guide of your board. The disk image (`.wic.xz`) and the OSPI image are among the EDF artifacts from the [environment setup](./environment_setup.md).
3. Connect the board to the Vitis IDE and run the application:
   * **Board connected locally:** open `launch.json` of the system project `<integration>_sys_hw` (**Settings** → `launch.json`) and click **Run**.
   * **Board on a remote machine:** first create a board setup (a connection from the IDE to the remote board), and then click **Run**.

   After you click **Run**, the IDE downloads the application ELF files directly to the board and runs the application. You do not have to copy the files to the board by hand.

## Scripted Flow (Optional)

The Vitis Unified IDE records every action as a Python script (`<workspace>/_ide/workspace_journal.py`). Each board folder has its own `vitis_flow.py` with the board values, so that the script stays simple and you can run it for one board without options. Run it from the board folder:

```bash
cd <board-folder>
vitis -s vitis_flow.py --workspace ${WS} --steps all         # prepare, create, build, package, run
vitis -s vitis_flow.py --workspace ${WS} --steps prepare,create,build,package
vitis -s vitis_flow.py --workspace ${WS} --steps run         # runs the application in hardware emulation
vitis -s vitis_flow.py --workspace ${WS} --steps emulate     # only starts the emulator
vitis -s vitis_flow.py --workspace ${WS} --steps stop        # stops the emulator
vitis -s vitis_flow.py --workspace ${WS} --steps build_hw,package_hw  # builds the system project for the board
```

| Step | What it does | Matches |
|---|---|---|
| `prepare` | Copies the QEMU prebuilt into `<workspace>/qemu_combined` and makes it writable | Environment setup, step 4 |
| `create` | Creates the integration project and its components and system projects from the template | 1. Create |
| `build` | Builds the integration project for `hw_emu` | 2. Build |
| `build_hw` | Builds the integration project for `hw`. This is the full hardware implementation and takes hours, so run it only for the board | 2. Build, step 3 |
| `package` | Builds the `_sys_hw_emu` system project | 2. Build |
| `package_hw` | Builds the `_sys_hw` system project | 4. Run on Hardware, step 1 |
| `run` | Runs the host application in hardware emulation without the IDE. It copies the host executable, `container.xclbin` (and, on boards that load the programmable logic with `fpgautil`, `container.pdi` and `container.dtbo`) and a start script into partition 2 of your private root file system image, starts the emulator, runs the script on the emulated board, and waits until it ends. The step fails if the run does not complete | 3. Run in Hardware Emulation |
| `emulate` | Starts the emulator with the QEMU config file and the automatic Pre-Emulator Command. **Does not run the application**: use `run`, or the IDE (see below) | 3. Run in Hardware Emulation, point 1 |
| `stop` | Stops the emulator | |

`--steps all` runs `prepare`, `create`, `build`, `package` and `run`. The script reads `XILINX_VITIS` and `YOCTO_ARTIFACTS` from the environment. The `run` step needs `emconfigutil` (from Vitis) and `wic` (from the EDF application SDK, see the [environment setup](./environment_setup.md)).

> **Note:** The `run` step is available for VCK190, VEK280, VRK160 and VEK385. The `emulate` step only starts the QEMU emulator and does not run the host application. To run the application from the IDE instead, open the workspace and use the `launch.json` run configuration (step 3, points 2 and 3).

## Troubleshooting

| Symptom | Cause and fix |
|---|---|
| **Start Emulator** fails when it copies `BOOT.bin`, with `Permission denied` | The QEMU files are read-only or are a symlink to a shared folder. Make a private copy as in the environment setup, and run `chmod -R u+w` on it. |
| Hardware emulation does not seem to finish | Hardware emulation is slow. Wait several minutes before stopping it. |
| The project uses a different `<board>_base` than the one in your Vitis installation | Check `PLATFORM_REPO_PATHS` (environment setup, step 1). The platform path is in the build log of the integration project. |

Board-specific problems are listed in the guide of your board.

<p class="sphinxhide" align="center"><sub>Copyright © 2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
