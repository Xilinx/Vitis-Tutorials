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


# Creating Vitis software platform component

***ATTENTION*** README links to files copied from the `02-Versal_Vitis_Subsystem_Flow` may appear broken until `prepare_tutorial` Makefile rule is executed.

For EDF tutorial use SDTgen/Lopper to extract device tree and lop processor domains. See [sdtgen](../linux/sdtgen/README.md)
The zocl and other overlays are applied by [Vitis package](Package.md)

Vitis platform component modifies `system.dtb` for zocl overlay through calling SDTgen and lopper tools.
Additionally, it adds a baremetal domain, including BSP drivers and header files that translate AIE and PL addresses to aliases usable by baremetal host application.

## Baremetal domain platform component

The Vitis platform component with a single baremetal domain is automated with a Vitis CLI script `bare_platform.py`.
To propagate settings from the system project, the python script expects environment variables.
This is automatically setup by running the Makefile from design top:
```
make platform_bare XILINX_VITIS=<path to vitis> BOARD_NAME=<vck190|vck190seg|vrk160>
```

***Note:*** The tutorial does not yet support segmented config for baremetal.


## Combined Linux and baremetal domain platform component

The Vitis platform component with combined Linux and baremetal domain is generated with Vitis CLI using:
```
vitis -s vitis_platform.py
```

### Description of generated Vitis platform component folders

| Folder                           | Type   | Description
| ---------------------------------|--------|-------------------------------------------------
| build_pfm                                   | Generated | Work folder for Vitis.
| build_pfm/pfm                               | Generated | Platform component.
| build_pfm/pfm/export/pfm/hw/sdt/system.dtb  | Generated | Updated devicetree blob.
| build_pfm/pfm/export/pfm/hw/                | Generated | Exported platform component hardware related files.
| build_pfm/pfm/export/pfm/sw/                | Generated | Exported platform component software related files.
| build_pfm/pfm/export/pfm/sw/boot/           | Generated | Boot artifacts copied from linux image folder. Not used here.
| build_pfm/pfm/export/pfm/sw/linux_xrt/      | Generated | `boot.scr` copied from linux image folder. Not used here.
| build_pfm/pfm/export/pfm/sw/standalone/     | Generated | BSP and drivers for baremetal domain. Used by baremetal host app.



## Navigation helper
  - [Return to top](../README.md)



<p class="sphinxhide" align="center"><sub>Copyright © 2020–2022 Xilinx, Inc</sub></p>
<p class="sphinxhide" align="center"><sub>Copyright © 2022–2026 Advanced Micro Devices, Inc</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
