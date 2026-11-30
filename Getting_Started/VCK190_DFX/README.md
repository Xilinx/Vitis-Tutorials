<table class="sphinxhide" style="width:100%;">
  <tr>
    <td align="center">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/logo-white-text.png">
        <img alt="AMD logo" src="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/xilinx-logo.png" width="30%">
      </picture>
      <h1>Getting Started with AMD Versal™ AI Core VCK190 DFX using the Vitis™ Unified IDE</h1>
      <a href="https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vitis.html">See Vitis™ Development Environment on amd.com</a>
    </td>
  </tr>
</table>

***Version: Vitis 2026.2***

This guide has the values and results for the Dynamic Function eXchange (DFX) design with multiple binary containers on the VCK190. The steps are described in the common [GUI flow](../gui_flow.md), with the DFX differences below. Do the [one-time environment setup](../environment_setup.md) first. The DFX design uses the same EDF artifacts as the [VCK190](../VCK190/README.md).

> **Note:** Hardware emulation runs from the IDE with the default flow. For hardware, the IDE builds the binaries, but running the design from the IDE needs the changes described in [4. Run on Hardware](#4-run-on-hardware-vck190-dfx). Debug on the board is not supported yet (see [Known Limitation](#known-limitation)).

## VCK190 DFX at a Glance

| | |
|---|---|
| Base platform | `vck190_base_dfx` (`<Vitis_install>/base_platforms/vck190_base_dfx/vck190_base_dfx.xpfm`) |
| Template | **DFX System Design with Multiple Binary Containers** (`aie_dfx_design`) |
| Integration project (name used here) | `vck190_aie_dfx_design` |
| Application SDK (sysroot) | `amd-cortexa72-common_meta-edf-app-sdk` (Cortex-A72) |
| QEMU prebuilt | `amd-cortexa72-common_vck190_qemu_prebuilt` (root file system image `.wic.qemu-sd`) |
| Disk image for the board | `amd-cortexa72-common_edf-platform-disk-image` |
| Boot media | SD card |
| QEMU config file | `${WS}/qemu_combined/amd-cortexa72-common_vck190_qemu_prebuilt/combined.qemuboot.conf` |
| Script | `vitis_flow.py` in this folder |

## Design Overview

The template (`aie_dfx_design`) implements two dynamic regions. Each region has its own AI Engine (AIE) graph and PL kernels, and each is linked into its own binary container (`task1` and `task2`) and packaged by its own system projects:

| | Task 1 (dynamic region 1) | Task 2 (dynamic region 2) |
|---|---|---|
| AI Engine component | `vck190_aie_dfx_design_task1_aie_aie` | `vck190_aie_dfx_design_task2_aie_aie` |
| PL kernels (HLS) | `vck190_aie_dfx_design_task1_mm2s`, `_task1_polar_clip`, `_task1_s2mm` | `vck190_aie_dfx_design_task2_mm2s`, `_task2_polar_clip`, `_task2_s2mm` |
| Host application | `vck190_aie_dfx_design_task1_host` | (uses the host of Task 1) |
| System projects | `vck190_aie_dfx_design_task1_sys_hw_emu`, `vck190_aie_dfx_design_task1_sys_hw` | `vck190_aie_dfx_design_task2_sys_hw_emu`, `vck190_aie_dfx_design_task2_sys_hw` |
| Output | `container.xclbin` of the Task 1 system project | `container.xclbin` of the Task 2 system project |

The host application uses the Xilinx Runtime (XRT) `hw_context` API to load the XCLBINs, run the kernels and the AI Engine graphs, and check the results. It supports one or two XCLBINs. The second XCLBIN is optional. With one XCLBIN, it runs one pass.

## Update the Examples Repository (If Needed)

The **Installed Examples Repository** of the IDE can point to a git repository. Use this to get the updated DFX template, if the template in your installation does not have the updated host code. The Python API is the way to do this from a script:

```python
import vitis

client = vitis.create_client()
repo = client.get_example_repo(name="installed_examples")
repo.local_directory = "<path-to-local-clone>/vitis_templates"
repo.type = "ACCL_APP"
repo.git_url = "<vitis-templates-git-url>"
repo.git_branch = "2026.2"
client.update_example_repo(repo)
client.sync_git_example_repo(name="installed_examples")
vitis.dispose()
```

After the repository is synchronized, the Examples view shows **Installed Examples Repository** with the label **GitHub**, and the template is loaded from `<path-to-local-clone>/vitis_templates/aie_system_examples/aie_dfx_design`. The script does the same with `--steps examples` (needs `--examples-url` and `--examples-dir`).

## 1. Create

Follow [1. Create](../gui_flow.md#1-create) of the GUI flow with these values:

1. Select the template **DFX System Design with Multiple Binary Containers**.

   ![Select the DFX template](./images/select_template.png)

2. Enter the system project name `vck190_aie_dfx_design`.

   ![Name and location](./images/name_and_location.png)

3. On the **Hardware** page, choose `vck190_base_dfx`.

   ![Select the platform](./images/select_platform.png)

The IDE creates the integration project `vck190_aie_dfx_design`, the host application component `vck190_aie_dfx_design_task1_host`, the AI Engine and HLS components of both tasks, and four system projects: `..._task1_sys_hw_emu`, `..._task1_sys_hw`, `..._task2_sys_hw_emu`, and `..._task2_sys_hw`.

## 2. Build

The integration project has two binary containers, `task1` and `task2`. Build both for each target you need (see [2. Build](../gui_flow.md#2-build)).

1. In the **Flow** panel, select the component `vck190_aie_dfx_design`.
2. Under **HARDWARE EMULATION**, click **Build** next to `LINK - task1`, and then next to `LINK - task2`.

   ![Build the integration project for hardware emulation](./images/build_integration_hw_emu.png)

3. For the board, under **HARDWARE**, click **Build** next to `LINK - task1`, and then next to `LINK - task2`. The `hw` build takes longer because it runs the full hardware implementation. You only need it for the board.

   ![Build the integration project for hardware](./images/build_integration_hw.png)

The system projects of both tasks use the XSAs created by these builds.

## 3. Run in Hardware Emulation

Hardware emulation runs from the IDE with the default flow. You do not change the package or the launch configuration. The screenshot below runs the Task 2 system project. You can run the Task 1 system project in the same way.

1. In the **Flow** panel, select the system project of the task you want to run, for example `vck190_aie_dfx_design_task2_sys_hw_emu`. Under **HARDWARE EMULATION**, click **Build All**. Then click **Start Emulator**, and follow [3. Run in Hardware Emulation](../gui_flow.md#3-run-in-hardware-emulation) with this **QEMU Config File**:

   ```text
   ${WS}/qemu_combined/amd-cortexa72-common_vck190_qemu_prebuilt/combined.qemuboot.conf
   ```

   The **Pre-Emulator Command** is filled in automatically. It copies your `BOOT.bin` into the QEMU image so that the emulated board boots your design.
2. The launch configuration is a compound launch of the host application and the AI Engine configuration of that system project. The host loads and runs the XCLBIN of that system project (`./container.xclbin`).
3. The output of the application ends with `RUN PASSED (mismatches=0)`:

   ```text
   out1[15] = 0x00000001
   [PASS 1] 1024 words from ./container.xclbin
   RUN PASSED (mismatches=0)
   ```

   ![Run the hardware emulation](./images/run_hw_emu.png)

## 4. Run on Hardware (VCK190 DFX)

The IDE builds the binaries for the board, but it does not stage the XCLBIN of Task 2 for a hardware **Run**. To run the design from the IDE you must change `package.cfg`, give the XCLBIN of Task 2 a different name, and extend the launch configuration by hand. The steps below are the workaround for this. `vitis_flow.py` does them with `--steps configure_hw,package_hw,stage_hw`.

### Step 1: Update `package.cfg` of both system projects

Before you build for hardware, add these entries to `package/package.cfg` of `vck190_aie_dfx_design_task1_sys_hw` and of `vck190_aie_dfx_design_task2_sys_hw`, and change `enable_aie_debug` to `false`:

```ini
enable_aie_debug=false
include_dtbo=true
```

The IDE default is `enable_aie_debug=true`. With this setting the AI Engine debug PDI is written into the package and the design hangs on the board.

### Step 2: Build both system projects for hardware

In the **Flow** panel, select `vck190_aie_dfx_design_task1_sys_hw`, and under **HARDWARE** click **Build All**. Do the same for `vck190_aie_dfx_design_task2_sys_hw`.

### Step 3: Copy and rename the XCLBIN of Task 2

Both system projects create a file named `container.xclbin`, so the XCLBIN of Task 2 must have a different name:

1. Copy `container.xclbin` from the Task 2 package folder, `vck190_aie_dfx_design_task2_sys_hw/build/hw/package/`, into the Task 1 package folder, `vck190_aie_dfx_design_task1_sys_hw/build/hw/package/`.
2. Rename the copy to `container1.xclbin`.
3. Open `launch.json` of `vck190_aie_dfx_design_task1_sys_hw` and add this entry under `copyToTarget`:

   ```json
   {
     "source": "${workspaceFolder}/vck190_aie_dfx_design_task1_sys_hw/build/hw/package/container1.xclbin",
     "destination": "/media"
   }
   ```

Alternatively, rename the file in the Task 2 output folder and use its full path as the source:

```json
{
  "source": "${workspaceFolder}/vck190_aie_dfx_design_task2_sys_hw/build/hw/package/container1.xclbin",
  "destination": "/media"
}
```

### Step 4: Update the command-line arguments

In `launch.json`, set **Cmd Line Args** to:

```text
./container.xclbin ./container1.xclbin
```

### Step 5: Run on the board

1. Boot the VCK190 with the EDF flow. Program the EDF platform disk image (`edf-platform-disk-image-amd-cortexa72-common.rootfs.wic.xz`) to an SD card, set the VCK190 boot mode to SD, and boot the board. Refer to [UG1366](https://docs.amd.com/r/en-US/ug1366-vck190-eval-bd) for the switch settings.
2. Click **Run** in `launch.json` of `vck190_aie_dfx_design_task1_sys_hw`. If the board is connected locally, the IDE runs the application on it. If the board is on a remote machine, create a board setup first. The IDE downloads the application ELF files and the XCLBINs from `copyToTarget` directly to the board, and the **Debug Console** shows that both XCLBINs are loaded, followed by the successful run of the host application.

You can also run on the board without the IDE. Before you boot, copy the artifacts of the build outputs (the host executable, the ELF files, the XCLBINs, the DTBOs, and the other package outputs) into the WIC image. After the board has booted with the updated image, run the application directly on the target.

### Known Limitation

The workaround above enables **Run** from the IDE. **Debug** still hangs in the EDF flow, so do not use Debug for this design on the board.

## Scripted Flow (Optional)

```bash
vitis -s vitis_flow.py --workspace ${WS} --steps prepare,create,build,package
vitis -s vitis_flow.py --workspace ${WS} --steps emulate --task task2   # starts the emulator
vitis -s vitis_flow.py --workspace ${WS} --steps stop --task task2      # stops the emulator
vitis -s vitis_flow.py --workspace ${WS} --steps configure_hw,package_hw,stage_hw   # board binaries and the workaround
```

Run the script from this folder. The DFX-specific steps are `examples`, `configure_hw` and `stage_hw`. See the [Scripted Flow section of the GUI flow page](../gui_flow.md#scripted-flow-optional) for the other steps.

## Troubleshooting

See the [common troubleshooting table](../gui_flow.md#troubleshooting) and the following.

| Symptom | Cause and fix |
|---|---|
| The host prints only `Usage` and exits | The host needs the XCLBINs on its command line. For hardware, set **Cmd Line Args** to `./container.xclbin ./container1.xclbin`. |
| The application hangs on the board | `enable_aie_debug=true` (the IDE default) was used for the package. Set `enable_aie_debug=false` in `package.cfg` of both system projects, and build again. |
| The XCLBIN of Task 2 is not on the board | The IDE does not stage it for a hardware **Run**. Add `container1.xclbin` to `copyToTarget` in `launch.json` (step 3 of [4. Run on Hardware](#4-run-on-hardware-vck190-dfx)). |
| Debug on the board hangs | Known limitation. Use **Run**. |
| The DFX template does not show the updated host code | The template of your installation is older. Update the examples repository (see [Update the Examples Repository](#update-the-examples-repository-if-needed)). |

<p class="sphinxhide" align="center"><sub>Copyright © 2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
