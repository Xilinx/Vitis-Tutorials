<table class="sphinxhide" style="width:100%;">
  <tr>
    <td align="center">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/logo-white-text.png">
        <img alt="AMD logo" src="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/xilinx-logo.png" width="30%">
      </picture>
      <h1>Getting Started with AMD Versal™ AI Edge VEK280 using the Vitis™ Unified IDE</h1>
      <a href="https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vitis.html">See Vitis™ Development Environment on amd.com</a>
    </td>
  </tr>
</table>

***Version: Vitis 2026.2***

This guide has the VEK280-specific values and results for the common flow. The steps are the same for all boards and are described once in the [GUI flow](../gui_flow.md). Do the [one-time environment setup](../environment_setup.md) first.

## VEK280 at a Glance

| | |
|---|---|
| Base platform | `vek280_base` (`<Vitis_install>/base_platforms/vek280_base/vek280_base.xpfm`) |
| Template | **AI Engine-ML, PL and PS System Design** (`aie-ml_sys_design`) |
| Integration project (name used here) | `VEK280_aie-ml_sys_design` |
| Application SDK (sysroot) | `amd-cortexa72-common_meta-edf-app-sdk` (Cortex-A72) |
| QEMU prebuilt | `amd-cortexa72-common_vek280_qemu_prebuilt` (root file system image `.wic.qemu-sd`) |
| Disk image for the board | `amd-cortexa72-common_edf-platform-disk-image` |
| Boot media | SD card |
| QEMU config file | `${WS}/qemu_combined/amd-cortexa72-common_vek280_qemu_prebuilt/combined.qemuboot.conf` |
| Script | `vitis_flow.py` in this folder |

## Design Overview

The `AI Engine-ML, PL and PS System Design` template (`aie-ml_sys_design`) contains:

* An AI Engine-ML (AIE-ML) graph that implements a tiled 8-bit integer matrix multiplication, with one data path that produces a 32-bit result and one that produces a 16-bit result.
* Programmable logic (PL) kernels that move data between DDR and the AIE-ML graph: `mm2s_8_128` (four instances), `s2mm_32_128`, and `s2mm_16_128`.
* A host application that uses the Xilinx Runtime (XRT) API to start the kernels and the graph, and compares the results with a software reference.

## 1. Create and 2. Build

The creation and the build are the same for all boards. Follow [1. Create](../gui_flow.md#1-create) and [2. Build](../gui_flow.md#2-build) of the GUI flow with these values:

| Page or field | Value |
|---|---|
| Template | **AI Engine-ML, PL and PS System Design** |
| System project name (`<integration>`) | `VEK280_aie-ml_sys_design` |
| Platform (`<board>_base`) | `vek280_base` |
| Packaging mode | **EDF** |
| Sysroot | `${YOCTO_ARTIFACTS}/amd-cortexa72-common_meta-edf-app-sdk/sdk/sysroots/cortexa72-cortexa53-amd-linux` |

The template creates the integration project `VEK280_aie-ml_sys_design`, its components (`VEK280_aie-ml_sys_design_aie`, `VEK280_aie-ml_sys_design_host`, and the HLS kernels `_mm2s_8_128`, `_s2mm_16_128`, `_s2mm_32_128`), and the system projects `VEK280_aie-ml_sys_design_sys_hw_emu` and `VEK280_aie-ml_sys_design_sys_hw`.

## 3. Run in Hardware Emulation

Follow [3. Run in Hardware Emulation](../gui_flow.md#3-run-in-hardware-emulation) of the GUI flow with these values:

* **QEMU Config File**: `${WS}/qemu_combined/amd-cortexa72-common_vek280_qemu_prebuilt/combined.qemuboot.conf`
* **Pre-Emulator Command**: filled in automatically. It copies your `BOOT.bin` into the boot partition of the QEMU image (as `boot.bin`) so that the emulated board boots your design, and copies the `data` folder of the system project (the input files of the design) into the image.
* The launch configuration runs the host application on the emulated board.

The expected output ends with `TEST PASSED`:

```text
Iteration ended correctly.

graph end
mm2s (A1) completed with status(4)
mm2s (B1) completed with status(4)
mm2s (A2) completed with status(4)
mm2s (B2) completed with status(4)
s2mm (C1) completed with status(4)
s2mm (C2) completed with status(4)
Compare Ref and aie in 32b
Compare Ref and aie in 16b
TEST PASSED
```

   ![Run the hardware emulation](./images/run_hw_emu.png)

## 4. Run on Hardware

Build the integration project for **HARDWARE** and the system project `VEK280_aie-ml_sys_design_sys_hw` (see [2. Build](../gui_flow.md#2-build)). Then follow [4. Run on Hardware](../gui_flow.md#4-run-on-hardware) of the GUI flow: boot the board, and click **Run** in `launch.json` of `VEK280_aie-ml_sys_design_sys_hw` (local board), or create a board setup first (remote board). The IDE downloads the application ELF files directly to the board.

Boot the board:

Program the EDF platform disk image (`edf-platform-disk-image-amd-cortexa72-common.rootfs.wic.xz`) to an SD card, set the VEK280 boot mode to SD, and boot the board. Refer to [UG1612](https://docs.amd.com/r/en-US/ug1612-vek280) for the switch settings.

## Scripted Flow (Optional)

```bash
vitis -s vitis_flow.py --workspace ${WS} --steps prepare,create,build,package
vitis -s vitis_flow.py --workspace ${WS} --steps emulate     # starts the emulator
vitis -s vitis_flow.py --workspace ${WS} --steps package_hw  # builds VEK280_aie-ml_sys_design_sys_hw
```

See the [Scripted Flow section of the GUI flow page](../gui_flow.md#scripted-flow-optional) for all steps.

## Troubleshooting

See the [common troubleshooting table](../gui_flow.md#troubleshooting).

<p class="sphinxhide" align="center"><sub>Copyright © 2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
