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

The host applications are organized per domain. Examples of Linux user space host applications are available in the [linux](./linux) folder.
The outputs for Linux applications are created in an `exe` folder.

***ATTENTION*** README links to files copied from the `02-Versal_Vitis_Subsystem_Flow` may appear broken until `prepare_tutorial` Makefile rule is executed.

## Linux host applications

To compile and build linux executables, run the Makefile from the top folder:
```
make ps_apps XILINX_VITIS=<path to Vitis install>
```

The command assumes the host application SDK (sysroot) has been built and installed to `../linux/sysroot`. See [Setup SDK](../linux/yocto/README.md#Install-host-application-SDK) how to build and install sysroot.
To use a prebuilt sysroot locate and override the SYSROOT and SYSROOT_SETUP variables in [linux/host/Makefile](./linux/host/Makefile).


### Description of files and folders for Linux host application
Each application is self-contained per folder to make it easy to transfer and reused in other designs.


| Folder                           | Type   | Description
| ---------------------------------|--------|-------------------------------------------------
| [linux/Makefile](./linux/Makefile)                            | Source | Generalized recipe to find and compile all application folders.
| linux/exe                                                     | Generated | Destination of all application executables. This folder is searched by packager to automatically add them to the sd card.
| [linux/host/](./linux/host/)                  | Workspace | Test application for a small AI Engine + PL system.
| [linux/host/src](./linux/host/src)            | Source | Application source code folder.
| [linux/host/Makefile](./linux/host/Makefile)  | Source | Application cross compile recipe using sysroot compiler.





## Navigation helper
 - [Next step - Package the design](../vitis/Package.md)
 - [Previous step - Setup SDK](../linux/yocto/README.md#Install-host-application-SDK)
 - [Return to top](../README.md)



<p class="sphinxhide" align="center"><sub>Copyright © 2020–2022 Xilinx, Inc</sub></p>
<p class="sphinxhide" align="center"><sub>Copyright © 2022–2026 Advanced Micro Devices, Inc</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
