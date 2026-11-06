<table class="sphinxhide" width="100%">
 <tr width="100%">
    <td align="center"><img src="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/xilinx-logo.png" width="30%"/><h1>Getting Started with AMD Versal™ Evaluation Boards using the Vitis™ Unified IDE</h1>
    <a href="https://www.xilinx.com/products/design-tools/vitis.html">See Vitis Development Environment on xilinx.com</br></a>
    </td>
 </tr>
</table>

***Version: Vitis 2026.2***

The Vitis Unified IDE is ready to use with AMD Versal™ evaluation boards (EVB) out of the box. You do not create a platform and you do not write a design. Everything you need is pre-built and delivered with the tools:

* A **base platform** from the Vitis installation (`<Vitis_install>/base_platforms/<board>_base/<board>_base.xpfm`).
* The **Embedded Development Framework (EDF)** binaries: the application SDK (sysroot), the platform disk image, and the QEMU prebuilt images.
* An **example template** in the IDE that creates a complete design.

You create a system project from the template, build it, and then either:

* launch **hardware emulation** (QEMU) directly from the IDE, or
* build the **hardware binaries** and boot them on the evaluation board.

## Supported Boards and Templates

| Board | Base platform | Template | Tutorial |
|---|---|---|---|
| VCK190 | `vck190_base` | AI Engine, PL and PS System Design (`aie_sys_design`) | [VCK190](./VCK190/README.md) |
| VEK280 | `vek280_base` | AI Engine-ML, PL and PS System Design (`aie-ml_sys_design`) | [VEK280](./VEK280/README.md) |
| VRK160 | `vrk160_base` | AI Engine, PL and PS System Design (`aie_sys_design`) | [VRK160](./VRK160/README.md) |
| VEK385 | `vek385_base` | AI Engine-ML, PL and PS System Design (`aie-ml_sys_design`) | [VEK385](./VEK385/README.md) |
| VCK190 (DFX) | `vck190_base_dfx` | AI Engine DFX System Design (`aie_dfx_design`) | [VCK190 DFX](./VCK190_DFX/README.md) |

Each tutorial lists the exact EDF artifacts for its board and walks through the flow with screenshots. The flow is the same for all boards.

## Prerequisites

1. Vitis 2026.2 installed and `settings64.sh` sourced.
2. `PLATFORM_REPO_PATHS` unset, or pointing to `<Vitis_install>/base_platforms`. The IDE stores only the platform name, and another platform repository in this variable can take precedence.
3. The EDF artifacts for your board, downloaded from the [Embedded Development Framework (EDF) downloads page](https://www.xilinx.com/support/download/index.html/content/xilinx/en/downloadNav/embedded-design-tools.html) and unzipped into a folder referenced by `YOCTO_ARTIFACTS`:

   | Artifact | Used for |
   |---|---|
   | `*_meta-edf-app-sdk` | Sysroot for the host application build |
   | `*_<board>_qemu_prebuilt` | QEMU boot images and `combined.qemuboot.conf` for hardware emulation |
   | `*_edf-platform-disk-image` | Root file system image for the board SD card |

4. A private, writable copy of the QEMU prebuilt in your workspace. The IDE copies the design `BOOT.bin` into it when you start the emulator, so it must not be the shared read-only copy.

## The Flow

1. **Create the system project from a template.** In the Welcome page choose **Examples** → **System Design Examples** → **Installed Examples Repository**, select the template for your board, and click **Create System Project from Template**. Select the base platform, the **EDF** packaging mode, and the EDF sysroot. The template creates the integration project, the AI Engine, host and HLS components, and two system projects: `_sys_hw_emu` and `_sys_hw`.
2. **Build the integration project.** Build the containers for `hw_emu` and `hw`.
3. **Build the `_sys_hw_emu` system project** to package the design for hardware emulation.
4. **Run hardware emulation.** Click **Start Emulator**, point **QEMU Config File** to `combined.qemuboot.conf` in your private QEMU prebuilt copy (the IDE prepares the boot image automatically), then run the `launch.json` configuration to execute the host application in QEMU. The run ends with `TEST PASSED`.
5. **Build the hardware binaries.** Build the `_sys_hw` system project. Write the resulting boot image and the EDF disk image to the board boot media, boot the evaluation board, and run the application.

## Scripted Flow

Each tutorial includes a `vitis_flow.py` script that runs the same steps with the Vitis Python API:

```bash
vitis -s vitis_flow.py --workspace ./<workspace> --steps all
```

## What Next?

* [Vitis Platform Creation](../Vitis_Platform_Creation/README.md): create your own platform.
* [Vitis System Design](../Vitis_System_Design/README.md): build full system designs.
* [Vitis HLS](../Vitis_HLS/README.md): develop HLS kernels.
* [Vitis Unified IDE for Embedded Design](../Embedded_Software/Getting_Started): embedded software flow.

<p class="sphinxhide" align="center"><sub>Copyright © 2020–2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
