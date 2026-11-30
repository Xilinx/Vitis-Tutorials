<table class="sphinxhide" style="width:100%;">
  <tr>
    <td align="center">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/logo-white-text.png">
        <img alt="AMD logo" src="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/xilinx-logo.png" width="30%">
      </picture>
      <h1>Getting Started with AMD Versal™ AI Core VCK190 using the Vitis™ Unified IDE</h1>
      <a href="https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vitis.html">See Vitis™ Development Environment on amd.com</a>
    </td>
  </tr>
</table>

***Version: Vitis 2026.2***

This guide has the VCK190-specific values and results for the common flow. The steps are the same for all boards and are described once in the [GUI flow](../gui_flow.md). Do the [one-time environment setup](../environment_setup.md) first.

## VCK190 at a Glance

| | |
|---|---|
| Base platform | `vck190_base` (`<Vitis_install>/base_platforms/vck190_base/vck190_base.xpfm`) |
| Template | **AI Engine, PL and PS System Design** (`aie_sys_design`) |
| Integration project (name used here) | `VCK190_aie_sys_design` |
| Application SDK (sysroot) | `amd-cortexa72-common_meta-edf-app-sdk` (Cortex-A72) |
| QEMU prebuilt | `amd-cortexa72-common_vck190_qemu_prebuilt` (root file system image `.wic.qemu-sd`) |
| Disk image for the board | `amd-cortexa72-common_edf-platform-disk-image` |
| Boot media | SD card |
| QEMU config file | `${WS}/qemu_combined/amd-cortexa72-common_vck190_qemu_prebuilt/combined.qemuboot.conf` |
| Script | `vitis_flow.py` in this folder |

## Design Overview

The `AI Engine, PL and PS System Design` template (`aie_sys_design`) contains:

* An AI Engine (AIE) graph.
* Programmable logic (PL) kernels that move data between DDR and the AIE graph: `mm2s`, `polar_clip`, and `s2mm`.
* A host application that uses the Xilinx Runtime (XRT) API to start the kernels and the graph and check the result.

## 1. Create and 2. Build

The creation and the build are the same for all boards. Follow [1. Create](../gui_flow.md#1-create) and [2. Build](../gui_flow.md#2-build) of the GUI flow with these values:

| Page or field | Value |
|---|---|
| Template | **AI Engine, PL and PS System Design** |
| System project name (`<integration>`) | `VCK190_aie_sys_design` |
| Platform (`<board>_base`) | `vck190_base` |
| Packaging mode | **EDF** |
| Sysroot | `${YOCTO_ARTIFACTS}/amd-cortexa72-common_meta-edf-app-sdk/sdk/sysroots/cortexa72-cortexa53-amd-linux` |

The template creates the integration project `VCK190_aie_sys_design`, its components (`VCK190_aie_sys_design_aie`, `VCK190_aie_sys_design_host`, and the HLS kernels `_mm2s`, `_polar_clip`, `_s2mm`), and the system projects `VCK190_aie_sys_design_sys_hw_emu` and `VCK190_aie_sys_design_sys_hw`.

## 3. Run in Hardware Emulation

Follow [3. Run in Hardware Emulation](../gui_flow.md#3-run-in-hardware-emulation) of the GUI flow with these values:

* **QEMU Config File**: `${WS}/qemu_combined/amd-cortexa72-common_vck190_qemu_prebuilt/combined.qemuboot.conf`
* **Pre-Emulator Command**: filled in automatically. It copies your `BOOT.bin` into the boot partition of the QEMU image (as `boot.bin`), so that the emulated board boots your design.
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

Build the integration project for **HARDWARE** and the system project `VCK190_aie_sys_design_sys_hw` (see [2. Build](../gui_flow.md#2-build)). Then follow [4. Run on Hardware](../gui_flow.md#4-run-on-hardware) of the GUI flow: boot the board, and click **Run** in `launch.json` of `VCK190_aie_sys_design_sys_hw` (local board), or create a board setup first (remote board). The IDE downloads the application ELF files directly to the board.

Boot the board:

Program the EDF platform disk image (`edf-platform-disk-image-amd-cortexa72-common.rootfs.wic.xz`) to an SD card, set the VCK190 boot mode to SD, and boot the board. Refer to [UG1366](https://docs.amd.com/r/en-US/ug1366-vck190-eval-bd) for the switch settings.

## Scripted Flow (Optional)

```bash
vitis -s vitis_flow.py --workspace ${WS} --steps prepare,create,build,package
vitis -s vitis_flow.py --workspace ${WS} --steps emulate     # starts the emulator
vitis -s vitis_flow.py --workspace ${WS} --steps package_hw  # builds VCK190_aie_sys_design_sys_hw
```

See the [Scripted Flow section of the GUI flow page](../gui_flow.md#scripted-flow-optional) for all steps.

## Troubleshooting

See the [common troubleshooting table](../gui_flow.md#troubleshooting).

<p class="sphinxhide" align="center"><sub>Copyright © 2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
