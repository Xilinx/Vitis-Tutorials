<table class="sphinxhide" style="width:100%;">
  <tr>
    <td align="center">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/logo-white-text.png">
        <img alt="AMD logo" src="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/xilinx-logo.png" width="30%">
      </picture>
      <h1>Getting Started with AMD Versal™ Evaluation Boards using the Vitis™ Unified IDE</h1>
      <a href="https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vitis.html">See Vitis™ Development Environment on amd.com</a>
    </td>
  </tr>
</table>

***Version: Vitis 2026.2***

The Vitis Unified IDE is ready to use with AMD Versal™ evaluation boards (EVB) with minimal setup. You do not create a platform and you do not write a design. The building blocks are pre-built: the Vitis installer delivers the base platform and the example templates by default, and you download the EDF binaries once (see [Environment setup](./environment_setup.md)).

* A **base platform** from the Vitis installation (`<Vitis_install>/base_platforms/<board>_base/<board>_base.xpfm`). The installer delivers it by default.
* An **example template** in the IDE that creates a complete design. The installer delivers the templates by default, together with the base platform.
* The **Embedded Development Framework (EDF)** binaries, which you download separately: the application SDK (sysroot), the QEMU prebuilt images, and the platform disk image (WIC). A WIC image is an SD card image that you write to an SD card to deploy and run the design on the hardware.

You create a system project from the template, build it, and then either run it in **hardware emulation** (QEMU) directly from the IDE, or build the **hardware binaries** and boot them on the evaluation board.

## How This Folder Is Organized

The flow is the same for every board, so it is described once. Only the board-specific values and results are in the board folders.

| Where | What it has |
|---|---|
| [Environment setup](./environment_setup.md) | **Do this once.** Vitis, `PLATFORM_REPO_PATHS`, and the EDF artifacts: application SDK, QEMU prebuilt, and WIC/disk images. |
| [GUI flow](./gui_flow.md) | The reusable flow: **Create → Build → Run in hardware emulation → Run on hardware**, and the scripted equivalent. |
| Board folders (table below) | The values for the board (platform, template, project names, artifacts, QEMU config, boot mode), the expected output, the result screenshots, and a `vitis_flow.py` script for the board. |

## Supported Boards and Templates

| Board | Base platform | Template | Guide |
|---|---|---|---|
| VCK190 | `vck190_base` | AI Engine, PL and PS System Design (`aie_sys_design`) | [VCK190](./VCK190/README.md) |
| VEK280 | `vek280_base` | AI Engine-ML, PL and PS System Design (`aie-ml_sys_design`) | [VEK280](./VEK280/README.md) |
| VRK160 | `vrk160_base` | AI Engine, PL and PS System Design (`aie_sys_design`) | [VRK160](./VRK160/README.md) |
| VEK385 | `vek385_base` | AI Engine-ML, PL and PS System Design (`aie-ml_sys_design`) | [VEK385](./VEK385/README.md) |
| VCK190 (DFX) | `vck190_base_dfx` | DFX System Design with Multiple Binary Containers (`aie_dfx_design`) | [VCK190 DFX](./VCK190_DFX/README.md) |

## The Path

1. **Set up the environment once:** [environment_setup.md](./environment_setup.md).
2. **Create** the system project from the template of your board.
3. **Build** the integration project and the system project.
4. **Run in hardware emulation** with **Start Emulator** and the `launch.json` run configuration. The run ends with `TEST PASSED`.
5. **Run on hardware:** build the `_sys_hw` system project, boot the evaluation board, and click **Run**. The IDE downloads the application directly to the board.

Steps 2 to 5 are in the [GUI flow](./gui_flow.md). Then open the guide of your board for its values and results.

## Adding a Board

To add a board, create a folder `<BOARD>/` with a `README.md` that has the board values and results, an `images/` folder with the result screenshot, and a `vitis_flow.py` (copy the script of a similar board and change the constants at the top). Add the board artifacts to the table in the [environment setup](./environment_setup.md). The GUI flow does not change.

## What Next?

* [Vitis Platform Creation](../Vitis_Platform_Creation/README.md): create your own platform.
* [Vitis System Design](../Vitis_System_Design/README.md): build full system designs.
* [Vitis HLS](../Vitis_HLS/README.md): develop HLS kernels.
* [Vitis Unified IDE for Embedded Design](../Embedded_Software/Getting_Started): embedded software flow.

<p class="sphinxhide" align="center"><sub>Copyright © 2020–2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
