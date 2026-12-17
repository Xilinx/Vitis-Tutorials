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

# Packaging the design with Vitis

***ATTENTION*** README links to files copied from the `02-Versal_Vitis_Subsystem_Flow` may appear broken until `prepare_tutorial` Makefile rule is executed.

Here `v++ package` is used to pull together PDIs and CDOs for PL and AIE and organize boot artifacts to create a `BOOT.bin` and for segmented config, a PDI and Devicetree blob overlay.

To package the design, run the Makefile from the top folder:
```
make package
```

The command will change directory to `build_hw` to keep all logs and outputs in a separate folder.

**Note** The Linux image, file system, and boot artifacts are picked primarily from the generated outputs from PetaLinux or Yocto. This is to allow setting up reusable linux artifacts which improve build time.


## Package files for EDF

Example of the command for flat design:
```
cd build_hw && \
v++ --package --debug --save-temps \
  --target hw \
  --platform ../../vivado/build/xsa_platform/vck190_thin_fixed.xsa \
  --package.defer_aie_run \
  --package.out_dir ../../package_linux_hw \
  --package.bma=zocl.bma \
  --package.user_dts=../../linux/src/<BOARD_NAME>/recipes-bsp/device-tree/files/system-user.dtsi \
  ../../vss/./ip/aie/datamove_app_libadf.a \
  -o my.xclbin \
  2>&1 | tee vpp_pack_sd.log
```

The package results depend on the choice of flat or segmented config. A flat design loads the PL at boot time so the PL PDI is conveniently added to BOOT.bin by v++ package.
For segmented configs v++ package outputs a `my.pdi` and `my.dtbo` for the PL/AIE PDI which is loaded by user with `fpga_util`.

***Note:*** EDF uses wic images to prepare SD cards, therefore the outputs from `v++ package` need to be copied into the `<IMAGE_NAME>.wic`

The wic tools are available with the build tools for EDF, so the finalizing of the SD card image is performed in:
[Update SD card](../linux/yocto/README.md#Update-SD-Card)


## Package the design for Baremetal
Packaging for baremetal differs in that it creates a single PDI which includes the boot artifacts and the ps host application.
In this example the host application `main.elf` is loaded to APU core 0.

Example of the command:
```
cd build_hw && \
v++ --package --debug --save-temps \
  --target hw \
  --platform ../../vivado/build/xsa_platform/vck190_thin_fixed.xsa \
  --package.os baremetal \
  --package.ps_elf=../../ps_apps/bare/elf/main.elf,0 \
  --package.out_dir ../../package_baremetal_hw \
  ../../vss/./ip/aie/datamove_app_libadf.a \
  2>&1 | tee vpp_pack_bare.log
```

To run the baremetal design, download the PDI to the board using JTAG with `xsdb` or copy the PDI to a fat32 formatted SD card primary partition and rename to `BOOT.bin`.
The host application is launched directly at boot.



## Navigation helper
 - [Next step - Update SD card](../linux/yocto/README.md#Update-SD-card)
 - [Previous step - Build host applications](../ps_apps/README.md)
 - [Run on hardware](../README.md#Run-on-hardware)
 - [Return to top](../README.md)



<p class="sphinxhide" align="center"><sub>Copyright © 2020–2022 Xilinx, Inc</sub></p>
<p class="sphinxhide" align="center"><sub>Copyright © 2022–2026 Advanced Micro Devices, Inc</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
