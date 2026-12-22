<table class="sphinxhide" style="width:100%;">
  <tr>
    <td align="center">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/logo-white-text.png">
        <img alt="AMD logo" src="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/xilinx-logo.png" width="30%">
      </picture>
      <h1>AMD Vitis™ System Design Tutorials</h1>
      <a href="https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vitis.html">See Vitis™ Development Environment on amd.com</a>
        </br>
      <a href="https://www.amd.com/en/products/software/vitis-ai.html">See Vitis™ AI Development Environment on amd.com</a>
    </td>
  </tr>
</table>

# Versal System Design Clocking

***Version: Vitis 2026.2***

## Introduction

You can use the AMD Vitis™ compiler (`v++`) to develop a system of PL kernels and an AI Engine design for the VCK190. You can also use this compiler to compile programmable logic (PL) kernels and connect these PL kernels to the AI Engine and PS device.

This tutorial covers clocking concepts for the Vitis compiler. It shows how to define clocking for an ADF Graph and PL kernels using clocking automation functionality. The design is a simple classifier design as shown in the following figure:

![Design](./images/design.png)

Prerequisites for this tutorial are:

* Familiarity with the `v++ -c --mode aie` flow
* Familiarity with the `gcc` style command line compilation

***UPDATE*** This tutorial originates from [AI_Engine_Development/AIE/Feature_Tutorials/06-versal-system-design-clocking-tutorial](../../../AI_Engine_Development/AIE/Feature_Tutorials/06-versal-system-design-clocking-tutorial), 
and is revised to reuse the build flow and file infrastructure from [02-Versal_Vitis_Subsystem_Flow](../../Design_Tutorials/02-Versal_Vitis_Subsystem_Flow) tutorial.
The focus here is to describe the mechanism for selecting AI Engine interface clocks and PL kernel IP clocks with Vitis `v++` in various compile and linker modes.


To adapt the design to benefit from the Vitis™ Subsystem and platform design methodology, the AI Engine design, HLS PL kernels, and software host application are moved as follows:
- The AI Engine Graph `clipgraph` and HLS kernel `polar_clip` are relocated to [vss/ip](./vss/ip) folder and linked as a VSS component with [./vss/src/vss_conn.cfg](./vss/src/vss_conn.cfg)
- The `mm2s` and `s2mm` HLS kernels are relocated to [vitis/ip](./vitis/ip) folder and linked together with the VSS component with [./vitis/src/system.cfg](./vitis/src/system.cfg)
- The SW `host` application is relocated to [ps_apps/linux/host](./ps_apps/linux/host) folder and is cross-compiled with sysroot tools installed during the EDF Linux build
- Vivado extensible platform and Linux EDF build recipes are copied and reused from [02-Versal_Vitis_Subsystem_Flow](../../Design_Tutorials/02-Versal_Vitis_Subsystem_Flow)
- Top level [Makefile](./Makefile) is adjusted to fit this tutorial
- Default build flow is VSS with Vitis Export to Vivado targeting a VCK190 board with EDF Linux

For guidance regarding the build flow, refer to [02-Versal_Vitis_Subsystem_Flow](../../Design_Tutorials/02-Versal_Vitis_Subsystem_Flow) tutorial.

***ATTENTION*** README links to files copied from the `02-Versal_Vitis_Subsystem_Flow` may appear broken until `prepare_tutorial` Makefile rule is executed.

**NOTE**: The original AIE kernels are written with intrinsics so this tutorial is currently compatible with VCK190 and VRK160 only.

**IMPORTANT**: Before beginning the tutorial, ensure the Vitis 2026.2 software is installed and set the environment variable with `export XILINX_VITIS=<Vitis_Installation_Path>`.

For guidance on setting and using clocks with Vitis, refer to [Managing Clock Frequencies in UG1701](https://docs.amd.com/r/en-US/ug1701-vitis-accelerated-embedded/Managing-Clock-Frequencies)
for overview and [--clock options](https://docs.amd.com/r/en-US/ug1702-vitis-accelerated-reference/clock-Options) for option details.


## Objectives

This tutorial demonstrates:

* Clocking in Versal for PL and AIE kernels using the `--freqhz` directive
* Integrating AIE and PL kernels with Vitis Subsystem
* Integrating the VSS and memory-mapped PL kernels by v++ linking to platform

## Building the tutorial
Makefiles are provided to build everything from the lab top folder. They automatically compile all required RTL, AIE and HLS components as required by VSS during linking.

***ATTENTION***: The `all` rule also builds EDF Linux from scratch which may take a long time. This is only needed for running the design on a VCK190 or VRK160 board.
The build can be split into smaller steps. To see available options run `make help` rule.

From the top folder, run:
```
make all XILINX_VITIS=<Vitis_Install_Path> BOARD_NAME=<vck190 | vck190seg | vrk160 > VITIS_FLOW=<vma | vitis> TMP_DIR=<any_non_NFS_folder>
```
If BOARD_NAME is omitted, the build defaults to vck190.
If VITIS_FLOW is omitted, the build uses vma = Vitis Export to Vivado.
All other values to `VITIS_FLOW` will pick Vitis Integrated flow, which uses v++ link to implement the fixed XSA.


### Clocking in Vitis Subsystem vs Vitis Integration
Kernels added to VSS use a part to choose device instead of providing a platform. The clocks specified for kernels within VSS are guidance for synthesis to reach timing goals.
Actual clocks are determined during the integration with Vitis linker when the requested clocks are connected to platform clocks.
If a clock is not available in the platform, Vitis will infer a clock wizard for the requested clock frequency.

**NOTE**: It's good practice to create a custom Vivado platform with the required clock wizards.

### Clocking on AI Engine interfaces
The ADF graph has connections to the PL through PLIO interfaces. These interfaces can have reference clocking either from the `graph.cpp` through the `PLIO()` constructor or through the `--freqhz`. This determines what kind of clock to set on the PL kernels that connect to the PLIO.
In this example, the reference frequency is set to 250 MHz for all PLIO interfaces.


**NOTE**: If you do not specify the `--freqhz`, it defaults to 1/4 the frequency of the AI Engine frequency.

### Clocking the PL Kernels

In this design, you use three kernels, **MM2S**, **S2MM**, and **Polar_Clip**, to connect to the PLIO.

The **MM2S** and **S2MM** are AXI memory-mapped to AXI4-Stream HLS designs to handle mapping from DDR and streaming the data to the AI Engine.
These act as source and sink data movers to the design under test. Kernels with DDR mapped interfaces over NoC cannot be simulated in the simplified NoC model used in VSS cosim, so these kernels are best added through Vitis linker.

The **Polar_Clip** is a free running kernel that only contains two AXI4-Stream interfaces (input and output). The kernel receive data from the AI Engine, processes the data, and sends it back to the AI Engine. Clocking of these PLIO kernels are separate from the ADF Graph.
You specify these when compiling the kernel and when linking the design together.
There are different methods to achieve clocking, see [--clock options](https://docs.amd.com/r/en-US/ug1702-vitis-accelerated-reference/clock-Options).

This table shows examples where the clocking options are applied in the tutorial:

| Example                          | Type   | Description
| ---------------------------------|--------|-------------------------------------------------
| [vss/ip/aie/Makefile](./vss/ip/aie/Makefile)    | AIE Graph --freqhz | Declared on [line 37](./vss/ip/aie/Makefile#37) and used with [v++ -c --mode aie](./vss/ip/aie/Makefile#76)
| [vss/ip/polar_clip/Makefile](./vss/ip/polar_clip/Makefile)    | HLS Kernel --freqhz | Declared on [line 10](./vss/ip/polar_clip/Makefile#10) and used with [v++ -c --mode hls](./vss/ip/polar_clip/Makefile#34)
| [vss/src/vss_conn.cfg](./vss/src/vss_conn.cfg)    | VSS linking | Clocks declared in [config file](./vss/src/vss_conn.cfg#6) and used with [v++ -l](./vss/Makefile#51)
| [vitis/ip/mm2s/Makefile](./vitis/ip/mm2s/Makefile)    | HLS Kernel --freqhz | Declared on [line 18](./vitis/ip/mm2s/Makefile#18) and used with [v++ -c --mode hls](./vitis/ip/mm2s/Makefile#35)
| [vitis/ip/s2mm/Makefile](./vitis/ip/s2mm/Makefile)    | HLS Kernel --freqhz | Declared on [line 18](./vitis/ip/s2mm/Makefile#18) and used with [v++ -c --mode hls](./vitis/ip/s2mm/Makefile#35)
| [vitis/src/system.cfg](./vitis/src/system.cfg#8)      | Vitis Integration linking | Used for Vitis Integration to platform

#### Summary of the clocking examples
Though the same argument `--freqhz` is demonstrated in these various examples, the effect of the setting depends on the context.

| Context                          | Effect   | Details
| ---------------------------------|--------|-------------------------------------------------
| AI Engine    | PLIO clock frequency | Used by AIE Simulator and Vitis linker to deremine rate/data width conversion or direct connections.
| HLS Kernel   | Kernel target clock frequency | Sets synthesis clock targets for the HLS kernel
| VSS Link     | Select clock for VSS linking | Determine which clock to use when integrating AIE and PL kernels in Vitis Subsystem
| Vitis Link   | Connects Vitis kernels to platform clock domains | This stage connects the various IPs to the clockdomains from the platform. If a requested clock is not available in the Vivado platform, Vitis will infer suitable clock wizard IP


After synthesis and implementation completes, you can view the final result with:
```
cd vivado
$XILINX_VITIS/../Vivado/bin/vivado build/vck190_thin_vivado/vck190_thin.xpr
```

![IPI Diagram](./images/vivado_ipi.png)

### (OPTIONAL) Host application
A host application is provided for testing the design on an AMD VCK190 or VRK160 board.
See [ps_apps/README.md](ps_apps/README.md) for details on Linux application.
It is compiled when running the `make all` rule.
To re-compile after changes, a `make ps_apps` rule is provided.


## Running the design on an AMD board
The guide in [02-Versal_Vitis_Subsystem_Flow](../../Design_Tutorials/02-Versal_Vitis_Subsystem_Flow#testing-the-design-on-a-board) provides a basic description how to write the SD card and set up JTAG and serial cable.
Boot the board according to the guide, except for launching the host application which is replaced by this command:

```
./host.exe my.xclbin <samples>
```
Valid values for `samples` are from 128 to 1024 in steps of 128.


## Conclusion and further reading
The details in this tutorial demonstrate how to control clocking at various levels of a Versal Platform System Design.
The same technique applies to several of the Vitis Tutorials most notably in the Design Tutorials:

* [Vitis_System_Design/Design_Tutorials](../../Design_Tutorials/)
* [AI_Engine_Development/AIE/Design_Tutorials/](../../../AI_Engine_Development/AIE/Design_Tutorials)
* [AI_Engine_Development/AIE-ML/Design_Tutorials/](../../../AI_Engine_Development/AIE-ML/Design_Tutorials)
* [AI_Engine_Development/AIE-MLv2/Design_Tutorials/](../../../AI_Engine_Development/AIE-MLv2/Design_Tutorials)



<p class="sphinxhide" align="center"><sub>Copyright © 2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
