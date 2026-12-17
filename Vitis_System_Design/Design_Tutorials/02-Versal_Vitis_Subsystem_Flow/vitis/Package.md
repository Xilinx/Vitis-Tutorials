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
Here `v++ package` is used to pull together PDIs and CDOs for PL and AIE and organize boot artifacts to create a `BOOT.bin` and for segmented config, a PDI and Devicetree blob overlay.

To package the design, call Makefile from top folder:
```
make package
```

The command will change directory to `build_hw` to keep all logs and outputs in a separate folder.

**Note** The Linux image, file system, and boot artifacts are picked primarily from the generated outputs from PetaLinux or Yocto. This is to allow setting up reusable Linux artifacts which improve build time.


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
For segmented configs v++ package outputs a `my.pdi` and `my.dtbo` for the PL/AIE PDI. After booting Linux, the PDI is loaded by user with `fpga_util`.

***Note:*** EDF uses wic images to prepare SD cards, therefore the outputs from `v++ package` need to be copied into the `<IMAGE_NAME>.wic`

The wic tools are available with the build tools for EDF, so the finalizing of the SD card image is performed in:
[Update SD card](../linux/yocto/README.md#Update-SD-Card)


## Package the design for Baremetal
Packaging for bare-metal differs in that it creates a single PDI which includes the boot artifacts and the PS host application.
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

To run the baremetal design, download the PDI to the board using JTAG with `xsdb` or copy the PDI to the primary partition of a FAT32-formatted SD card and rename to `BOOT.bin`.
The host application is launched directly at boot.

## Package the design and generate a SD card for Linux with PetaLinux flow

***This part is kept as reference to previous PetaLinux flow!***

The packaging step prepares and assembles boot artifacts, Linux image and file system, and host applications and deploy them to a SD card image or folder.
For convenience with Windows OS, the formatting is set to FAT32 so the SD card can be accessed natively by Windows.


Example of the command:
```
cd build_hw && \
v++ --package --debug --save-temps \
        --target hw \
        --platform .././build_pfm/pfm/export/pfm/pfm.xpfm \
        --package.defer_aie_run \
        --package.out_dir ../../package_linux_hw \
        --package.boot_mode=sd \
        --package.no_image \
        --package.image_format=fat32 \
        --package.sd_file=../../linux/vck190-versal/images/linux/Image \
        --package.rootfs=../../linux/vck190-versal/images/linux/rootfs.cpio.gz.u-boot  \
        --package.dtb=.././build_pfm/pfm/export/pfm/sw/boot/system.dtb  \
        --package.bl31_elf=../../linux/vck190-versal/images/linux/bl31.elf  \
        --package.uboot=../../linux/vck190-versal/images/linux/u-boot.elf  \
        ../../vss/./ip/aie/datamove_app_libadf.a \
        --package.sd_file=../../ps_apps/linux/exe/aie_dly_test.exe \
        --package.sd_file=../../linux/vck190-versal/images/linux/boot.scr \
        -o my.xclbin \
        2>&1 | tee vpp_pack_sd.log
echo vck190_thin > ../package_linux_hw/sd_card/platform_desc.txt
```

The package command outputs are directed to `package_linux_hw` in the top folder with the FAT32 formatted SD card files in `package_linux_hw/sd_card`.

**Note** The [Makefile](./Makefile) identifies host `*.exe` files from `../ps_apps/linux/exe` folder and automatically adds them to the `v++ --package` arguments.


## Navigation helper
 - [Next step - Update SD card](../linux/yocto/README.md#Update-SD-card)
 - [Previous step - Build host applications](../ps_apps/README.md)
 - [Run on hardware](../README.md#Run-on-hardware)
 - [Return to top](../README.md)



<p class="sphinxhide" align="center"><sub>Copyright © 2020–2022 Xilinx, Inc</sub></p>
<p class="sphinxhide" align="center"><sub>Copyright © 2022–2026 Advanced Micro Devices, Inc</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
