<table class="sphinxhide" style="width:100%;">
  <tr>
    <td align="center">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/logo-white-text.png">
        <img alt="AMD logo" src="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/xilinx-logo.png" width="30%">
      </picture>
      <h1>Getting Started with AMD Versal™ AI Edge Gen2 VEK385 using the Vitis™ Unified IDE</h1>
      <a href="https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vitis.html">See Vitis™ Development Environment on amd.com</a>
    </td>
  </tr>
</table>

***Version: Vitis 2026.2***

This guide has the VEK385-specific values and results for the common flow. The steps are the same for all boards and are described once in the [GUI flow](../gui_flow.md). Do the [one-time environment setup](../environment_setup.md) first.

## VEK385 at a Glance

| | |
|---|---|
| Base platform | `vek385_base` (`<Vitis_install>/base_platforms/vek385_base/vek385_base.xpfm`) |
| Template | **AI Engine-ML, PL and PS System Design** (`aie-ml_sys_design`) |
| Integration project (name used here) | `VEK385_aie-ml_sys_design` |
| Application SDK (sysroot) | `amd-cortexa78-mali-common_meta-edf-app-sdk` (Cortex-A78) |
| QEMU prebuilt | `amd-cortexa78-mali-common_vek385revb_qemu_prebuilt` (root file system image `.wic.ufs`) |
| Disk image for the board | `amd-cortexa78-mali-common_edf-platform-disk-image` |
| Boot media | OSPI flash and microSD card |
| QEMU config file | `${WS}/qemu_combined/amd-cortexa78-mali-common_vek385revb_qemu_prebuilt/combined.qemuboot.conf` |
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
| System project name (`<integration>`) | `VEK385_aie-ml_sys_design` |
| Platform (`<board>_base`) | `vek385_base` |
| Packaging mode | **EDF** |
| Sysroot | `${YOCTO_ARTIFACTS}/amd-cortexa78-mali-common_meta-edf-app-sdk/sdk/sysroots/cortexa72-cortexa53-amd-linux` |

> **Note:** The VEK385 uses the **Cortex-A78** application SDK (`amd-cortexa78-mali-common_meta-edf-app-sdk`), not the Cortex-A72 SDK of the other boards. The name of the sysroot folder inside the SDK, `cortexa72-cortexa53-amd-linux`, is the same in every EDF SDK, so do not use it to choose the SDK.

The template creates the integration project `VEK385_aie-ml_sys_design`, its components (`VEK385_aie-ml_sys_design_aie`, `VEK385_aie-ml_sys_design_host`, and the HLS kernels `_mm2s_8_128`, `_s2mm_16_128`, `_s2mm_32_128`), and the system projects `VEK385_aie-ml_sys_design_sys_hw_emu` and `VEK385_aie-ml_sys_design_sys_hw`.

## 3. Run in Hardware Emulation

Follow [3. Run in Hardware Emulation](../gui_flow.md#3-run-in-hardware-emulation) of the GUI flow with these values:

* **QEMU Config File**: `${WS}/qemu_combined/amd-cortexa78-mali-common_vek385revb_qemu_prebuilt/combined.qemuboot.conf`
* **Pre-Emulator Command**: filled in automatically. It copies your `BOOT.bin` over `BOOT-versal-2ve-2vm-vek385-revb-multidomain.bin`, writes it into the OSPI image `qemu-ospi.bin` that the emulated board boots from, and copies the `data` folder of the system project (the input files of the design) into partition 2 of the root file system image (`.wic.ufs`).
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

Build the integration project for **HARDWARE** and the system project `VEK385_aie-ml_sys_design_sys_hw` (see [2. Build](../gui_flow.md#2-build)). Then follow [4. Run on Hardware](../gui_flow.md#4-run-on-hardware) of the GUI flow: boot the board, and click **Run** in `launch.json` of `VEK385_aie-ml_sys_design_sys_hw` (local board), or create a board setup first (remote board). The IDE downloads the application ELF files directly to the board.

Boot the board:

Boot the board in OSPI mode. Program the OSPI flash with the `versal-2ve-2vm-vek385-revb-multidomain_edf-ospi` image, and program the EDF platform disk image (`edf-platform-disk-image-amd-cortexa78-mali-common.rootfs.wic.xz`) to a microSD card. Follow the chapters on OSPI boot and on writing the EDF Linux® disk image to an SD card in the [AMD EDF Getting Started wiki page](https://xilinx-wiki.atlassian.net/wiki/spaces/A/pages/3258155011/AMD+EDF+Getting+started+-+Discovery+and+Evaluation+AMD+Versal+device+portfolio). Insert the microSD card into the VEK385 and set the boot mode to OSPI (`SW1 = ON,ON,ON,OFF` = `0001`).

## Scripted Flow (Optional)

```bash
vitis -s vitis_flow.py --workspace ${WS} --steps prepare,create,build,package
vitis -s vitis_flow.py --workspace ${WS} --steps emulate     # starts the emulator
vitis -s vitis_flow.py --workspace ${WS} --steps package_hw  # builds VEK385_aie-ml_sys_design_sys_hw
```

See the [Scripted Flow section of the GUI flow page](../gui_flow.md#scripted-flow-optional) for all steps.

## Troubleshooting

See the [common troubleshooting table](../gui_flow.md#troubleshooting).

<p class="sphinxhide" align="center"><sub>Copyright © 2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
