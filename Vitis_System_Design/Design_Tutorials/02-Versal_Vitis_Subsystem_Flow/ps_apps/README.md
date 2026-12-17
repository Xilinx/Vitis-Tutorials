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


# Compile and build host application executables

The host applications are organized per domain. Examples of Linux user space host applications are available in the [linux](./linux) folder and a bare-metal application is available in the [bare](./bare) folder.
The examples share a similar structure except for the outputs, where Linux applications are created in an `exe` folder and a bare-metal application is created in an `elf` folder.

***Note:*** Currently the tutorial only uses a single bare-metal application on apu core 0. To use multiple cores, modify the package_bare recipe in [../vitis/Makefile](../vitis/Makefile) or run the package command manually.


## Linux host applications

To compile and build linux executables, call Makefile from top-level folder:
```
make ps_apps XILINX_VITIS=<path to Vitis install>
```

The command assumes the host application SDK (sysroot) has been built and installed to `../linux/sysroot`. See [Setup SDK](../linux/yocto/README.md#Install-host-application-SDK) for how to build and install sysroot.
To use a prebuilt sysroot locate and override the SYSROOT and SYSROOT_SETUP variables in [linux/aie_dly_test/Makefile](./linux/aie_dly_test/Makefile).


### Description of files and folders for Linux host application
Each application is self-contained per folder to make it easy to transfer and reuse in other designs.


| Folder                           | Type   | Description
| ---------------------------------|--------|-------------------------------------------------
| [linux/Makefile](./linux/Makefile)                            | Source | Generalized recipe to find and compile all application folders.
| linux/exe                                                     | Generated | Destination of all application executables. This folder is searched by packager to automatically add them to the sd card.
| [linux/aie_dly_test/](./linux/aie_dly_test/)                  | Workspace | Test application for a small AI Engine + PL system.
| [linux/aie_dly_test/src](./linux/aie_dly_test/src)            | Source | Application source code folder.
| [linux/aie_dly_test/Makefile](./linux/aie_dly_test/Makefile)  | Source | Application cross compile recipe using sysroot compiler.


## Bare-metal host application

To compile and build a bare-metal elf, call Makefile from top-level folder:
```
make ps_bare XILINX_VITIS=<path to Vitis install>
```

### Prerequisites
The bare-metal host application requires a BSP configured and built using [Vitis platform component](../vitis/Platform.md) for details.


## Description of files and folders for Linux host application
Following the same philosophy as the linux application, each application is self-contained per folder to make it easy to transfer and reuse in other designs.
A bare-metal application requires a linker script to set stack and heap sizes, plus declaring memory tables.
A basic example is provided per board. To generate new examples, it is recommended to use the Vitis IDE Host application which automatically extracts the memory table from the custom platform (fixed XSA).

***Note:*** Stack and heap size depend on the application and may require modifying per use case.


| Folder                           | Type   | Description
| ---------------------------------|--------|-------------------------------------------------
| [bare/Makefile](./bare/Makefile)            | Source | Generalized recipe to find and compile all application folders.
| [bare/src](./bare/src)                      | Source | Linker scripts to set stack, heap and memory tables.
| bare/elf                                    | Generated | Destination of all application executables. This folder is searched by packager to automatically add them to the sd card.
| [bare/main/](./bare/main/)                  | Workspace | Test application for a small AI Engine + PL system.
| [bare/main/src](./bare/main/src)            | Source | Application source code folder.
| [bare/main/Makefile](./bare/main/Makefile)  | Source | Cross compile recipe using compiler from Vitis install.

***Note:*** This tutorial only supports one bare-metal application per core. If multiple elf files are built, tune the `v++ package` recipe to select only one elf file.

## Navigation helper
 - [Next step - Package the design](../vitis/Package.md)
 - [Previous step - Setup SDK](../linux/yocto/README.md#Install-host-application-SDK)
 - [Previous step - Bare-metal BSP](../vitis/Platform.md)
 - [Return to top](../README.md)



<p class="sphinxhide" align="center"><sub>Copyright © 2020–2022 Xilinx, Inc</sub></p>
<p class="sphinxhide" align="center"><sub>Copyright © 2022–2026 Advanced Micro Devices, Inc</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
