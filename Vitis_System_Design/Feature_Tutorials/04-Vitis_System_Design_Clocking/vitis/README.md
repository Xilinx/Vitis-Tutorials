<table class="sphinxhide" style="width:100%;">
  <tr>
    <td align="center">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/logo-white-text.png">
        <img alt="AMD logo" src="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/xilinx-logo.png" width="30%">
      </picture>
      <h1>AMD Vitis™ System Design Tutorials</h1>
      <a href="https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vitis.html">See Vitis™ Development Environment on amd.com</a>
    </td>
  </tr>
</table>

# Clocking aspects for System integration and packaging with Vitis

## Selecting system clocks for Vitis kernels
The `freqhz` declarations for the AI Engine graph and PL kernels are used for block synthesis target frequency, block level simulation, and subsystem integration connectivity.
It is during the linking steps that the kernels are connected to the actual clock domains.

While the freqhz declaration in the Vitis Subsystem config determines the clock routing inside the VSS, the Vitis linking config sets the clock to use in hardware.
If the requested frequency is available in the Vivado platform, it will be wired to the corresponding clock domain.
If not, Vitis infers a clock wizard to produce the requested clock domain using an existing Vivado platform clock as reference.

***NOTE*** Vivado platform clocks marked with `PFM.CLK` status as `fixed_non_ref` can not be used as reference for inferred clock wizards.
See [UG1702 Clock Options](https://docs.amd.com/r/en-US/ug1702-vitis-accelerated-reference/clock-Options) for details.

## Readme section from the copied tutorial

***ATTENTION*** Readme links to files copied from the `02-Versal_Vitis_Subsystem_Flow` may appear broken until `prepare_tutorial` Makefile rule is executed.

Below follows instructions from a build flow perspective. It is modified slightly to align with this tutorial, but should be treated as a reference only.

# System integration and packaging with Vitis

Vitis serves both hardware and software activities. To guide through the design flow, the detailed description uses links to previous and next step.

#### Overview of Vitis activities
1. Hardware integration
    1. [Compile additional Vitis kernels](./ip/README.md).
    2. Integrating [VSS component](../vss/README.md) and Vitis kernels to a [custom extensible platform](../vivado/README.md) and export to a VMA.
3. Packaging to delivery container
    1. [Vitis Package](./Package.md) collects binaries, boot artifacts and apply device tree overlays.


## 1. Hardware integration

### Adding VSS Component and Vitis Components to an extensible platform

This part of the tutorial demonstrates adding a Vitis Subsystem component and additional Vitis PL components to demonstrate integrating both VSS and Vitis kernels onto an extensible platform.
    - [HLS mm2s and s2mm Components](./ip/README.md)
    - Declare connections between VSS Component, Vitis components and extensible platform.
      [Inspect the config file for the example](./src/system.cfg)
    - Build System Component and export Vitis Managed Archive (VMA)

The VMA archive is generated with v++ using:
```
v++ --link --target <hw|hw_emu> --export -save-temps --platform <platform_name> --config ./src/system.cfg <list_of_xo> <VSS archive> --output <VMA file>
```

Makefiles are provided to build everything from the tutorial top folder. It will automatically compile RTL and HLS components from the [`ip` folder](./ip/README.md) as required by Vitis during linking.<br>
**Note** The VSS component needs to be compiled as described in [Using VSS to develop AIE+PL Subsystem](../vss/README.md).

From the top folder, run:
```
make vitis_ip vma_export
```

After the VMA export, the design is synthesized and implemented in Vivado:
[Import VMA and finalize the design in Vivado](../vivado/Finalize_Vivado.md)


## 2. Prepare Software / Embedded platform
After building the fixed Vivado platform and prepared [Linux build tools (sysroot), Image and filesystem](../linux/README.md), the device tree overlay is applied and BSP/drivers are generated. See [creating Vitis Platform component](./Platform.md)

## 3. Package to delivery container
Last step in the flow is to package the design to a suitable container, see [Vitis Package](./Package.md) for details.

## Navigation helper
 - [Return to top](../README.md)
 - [Vitis Subsystem](../vss/README.md)
 - [Vivado hw platform](../vivado/README.md)
 - [Prepare Linux](../linux/README.md)
 - [Host applications](../ps_apps/README.md)
 - [Vitis sw platform](./Platform.md)
 - [Vitis Package](./Package.md)





<p class="sphinxhide" align="center"><sub>Copyright © 2020–2022 Xilinx, Inc</sub></p>
<p class="sphinxhide" align="center"><sub>Copyright © 2022–2026 Advanced Micro Devices, Inc</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
