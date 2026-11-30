<table class="sphinxhide" style="width:100%;">
  <tr>
    <td align="center">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/logo-white-text.png">
        <img alt="AMD logo" src="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/xilinx-logo.png" width="30%">
      </picture>
      <h1>Getting Started with AMD Versal™ RF VRK160 using the Vitis™ Unified IDE</h1>
      <a href="https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vitis.html">See Vitis™ Development Environment on amd.com</a>
    </td>
  </tr>
</table>

***Version: Vitis 2026.2***

This guide has the VRK160-specific values and results for the common flow. The steps are the same for all boards and are described once in the [GUI flow](../gui_flow.md). Do the [one-time environment setup](../environment_setup.md) first.

## VRK160 at a Glance

| | |
|---|---|
| Base platform | `vrk160_base` (`<Vitis_install>/base_platforms/vrk160_base/vrk160_base.xpfm`) |
| Template | **AI Engine, PL and PS System Design** (`aie_sys_design`) |
| Integration project (name used here) | `vrk160_aie_sys_design` |
| Application SDK (sysroot) | `amd-cortexa72-common_meta-edf-app-sdk` (Cortex-A72) |
| QEMU prebuilt | `amd-cortexa72-common_vrk160_qemu_prebuilt` (root file system image `.wic.qemu-sd`) |
| Disk image for the board | `amd-cortexa72-common_edf-platform-disk-image` |
| Boot media | OSPI flash and SD card |
| QEMU config file | `${WS}/qemu_combined/amd-cortexa72-common_vrk160_qemu_prebuilt/combined.qemuboot.conf` |
| Script | `vitis_flow.py` in this folder |

## Design Overview

The `vrk160_base` platform enables segmented configuration by default. The PS-NoC-to-LPDDR path is used to initialize the LPDDR memory and provide access to it during system bring-up. For more details, refer to [UG1273](https://docs.amd.com/r/en-US/ug1273-versal-acap-design/Segmented-Configuration).

The `AI Engine, PL and PS System Design` template (`aie_sys_design`) is the same template as for the VCK190. It contains:

* An AI Engine (AIE) graph.
* Programmable logic (PL) kernels that move data between DDR and the AIE graph: `mm2s`, `polar_clip`, and `s2mm`.
* A host application that uses the Xilinx Runtime (XRT) API to start the kernels and the graph and check the result.

## Enabling the VRK160 Platform in the IDE

When the Vitis Unified IDE starts, it initializes the devices in the background: it loads the native libraries, checks out the license, parses the device parts, and enables beta devices. The `vrk160_base` platform is not shown in the platform list until this finishes, so you may not see it if you start creating the project immediately, especially when you open a new workspace in a new terminal (`vitis -w <workspace>`).

1. Set the environment variables in the terminal where you start the IDE. The VRK160 board uses the Versal™ RF device **`xcvr1602`**, so put `xcvr1602` between the quotes of `VITIS_ENABLE_BETA_DEVICES`:

   ```bash
   export XILINXD_LICENSE_FILE=<path-to-license-file>          # if your license is not already configured
   export VITIS_ENABLE_BETA_DEVICES="xcvr1602"                 # xcvr1602 = device on the VRK160 board
   ```

   | Variable | Purpose |
   |---|---|
   | `XILINXD_LICENSE_FILE` | License file path or server. Separate several entries with `:` on Linux. |
   | `VITIS_ENABLE_BETA_DEVICES` | Beta device patterns to enable. Use `"*"` for all beta devices, a single pattern such as `"xcvr1602"` (the VRK160 device), or several patterns separated by `:` on Linux (`;` on Windows), for example `"xcvr1602:xcvp1902"` if you also work with a VP1902 device. |

2. Start the IDE from this terminal:

   ```bash
   vitis -w ${WS}
   ```

3. Wait until the status bar no longer shows `Licensing in progress...`. While it is shown, embedded platforms appear immediately, but other platforms are hidden. The platform list is complete only after initialization ends.
4. If `vrk160_base` is still not listed when you create the project, clear **Show only certified platforms for <project name>** on the **Hardware** page of the wizard. If it still does not appear, wait a little longer and open the platform list again, and check that `VITIS_ENABLE_BETA_DEVICES` and your license are set in the terminal that started the IDE.

## 1. Create and 2. Build

The creation and the build are the same for all boards. Follow [1. Create](../gui_flow.md#1-create) and [2. Build](../gui_flow.md#2-build) of the GUI flow with these values:

| Page or field | Value |
|---|---|
| Template | **AI Engine, PL and PS System Design** |
| System project name (`<integration>`) | `vrk160_aie_sys_design` |
| Platform (`<board>_base`) | `vrk160_base` |
| Packaging mode | **EDF** |
| Sysroot | `${YOCTO_ARTIFACTS}/amd-cortexa72-common_meta-edf-app-sdk/sdk/sysroots/cortexa72-cortexa53-amd-linux` |

The template creates the integration project `vrk160_aie_sys_design`, its components (`vrk160_aie_sys_design_aie`, `vrk160_aie_sys_design_host`, and the HLS kernels `_mm2s`, `_polar_clip`, `_s2mm`), and the system projects `vrk160_aie_sys_design_sys_hw_emu` and `vrk160_aie_sys_design_sys_hw`.

## 3. Run in Hardware Emulation

Follow [3. Run in Hardware Emulation](../gui_flow.md#3-run-in-hardware-emulation) of the GUI flow with these values:

* **QEMU Config File**: `${WS}/qemu_combined/amd-cortexa72-common_vrk160_qemu_prebuilt/combined.qemuboot.conf`
* **Pre-Emulator Command**: filled in automatically. It copies your `BOOT.bin` over `BOOT-versal-vrk160-multidomain.bin` and writes it into `qemu-ospi.bin`, so that the emulated board boots your design.
* The launch configuration runs the host application with `./container.xclbin` in `/media` on the emulated board.

The expected output ends with `TEST PASSED`:

```text
run mm2s
run s2mm
run polar_clip
xrtGraphOpen
xrtGraphRun
mm2s completed with status(4)
polar_clip completed with status(4)
s2mm completed with status(4)
xrtGraphEnd..
Releasing remaining XRT objects...
TEST PASSED
```

   ![Run the hardware emulation](./images/run_hw_emu.png)

## 4. Run on Hardware

Build the integration project for **HARDWARE** and the system project `vrk160_aie_sys_design_sys_hw` (see [2. Build](../gui_flow.md#2-build)). Then follow [4. Run on Hardware](../gui_flow.md#4-run-on-hardware) of the GUI flow: boot the board, and click **Run** in `launch.json` of `vrk160_aie_sys_design_sys_hw` (local board), or create a board setup first (remote board). The IDE downloads the application ELF files directly to the board.

Boot the board:

Boot the board with the OSPI image (`versal-vrk160-multidomain_edf-ospi`) and program the EDF platform disk image (`edf-platform-disk-image-amd-cortexa72-common.rootfs.wic.xz`) to an SD card. Follow the chapters on OSPI boot and on writing the EDF Linux® disk image to an SD card in the [AMD EDF Getting Started wiki page](https://xilinx-wiki.atlassian.net/wiki/spaces/A/pages/3258155011/AMD+EDF+Getting+started+-+Discovery+and+Evaluation+AMD+Versal+device+portfolio).

## Scripted Flow (Optional)

```bash
vitis -s vitis_flow.py --workspace ${WS} --steps prepare,create,build,package
vitis -s vitis_flow.py --workspace ${WS} --steps emulate     # starts the emulator
vitis -s vitis_flow.py --workspace ${WS} --steps package_hw  # builds vrk160_aie_sys_design_sys_hw
```

See the [Scripted Flow section of the GUI flow page](../gui_flow.md#scripted-flow-optional) for all steps.

## Troubleshooting

See the [common troubleshooting table](../gui_flow.md#troubleshooting).

| Symptom | Cause and fix |
|---|---|
| `vrk160_base` is not in the platform list | **Show only certified platforms** is selected, the IDE is still initializing the devices (`Licensing in progress...` in the status bar), or `VITIS_ENABLE_BETA_DEVICES` and the license were not set in the terminal that started the IDE. See [Enabling the VRK160 Platform in the IDE](#enabling-the-vrk160-platform-in-the-ide). |

<p class="sphinxhide" align="center"><sub>Copyright © 2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
