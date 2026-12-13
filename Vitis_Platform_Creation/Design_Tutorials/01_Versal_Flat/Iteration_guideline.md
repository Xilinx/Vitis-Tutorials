<table class="sphinxhide" style="width:100%;">
  <tr>
    <td align="center">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/logo-white-text.png">
        <img alt="AMD logo" src="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/xilinx-logo.png" width="30%">
      </picture>
      <h1>AMD Vitis™ Platform Creation Tutorials</h1>
      <a href="https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vitis.html">See Vitis™ Development Environment on amd.com</a>
    </td>
  </tr>
</table>

# Iteration Guidelines

Because applications are built directly from the extensible XSAs, there is no Vitis platform to update. Iteration is divided into three cases: hardware updates, software component updates and application updates. Follow the steps for the case that applies.

1. Hardware updates

    - Update the hardware design and re-export both XSAs (`custom_hardware_platform_hw.xsa` and `custom_hardware_platform_hwemu.xsa`) as described in [Step 1](step1.md). If you changed the board metadata (device tree overlay, DTSI), rebuild and re-import the boot-metadata archive (BMA) before you export.
    - Clean the application and rebuild it against the new XSAs in [Step 2](step2.md). With the Makefile flow, run `make clean` and then `make all` (hardware emulation) or `make sd_card` (hardware).

2. Software component updates

    - The boot components (`bl31.elf`, `u-boot.elf`, `plmfw.elf`, `psmfw.elf`, device tree) reach the build through the BMA. If you take new boot artifacts from `soc-prebuilt-firmware`, rebuild the BMA in [Step 1](step1.md), re-import it, and re-export the XSAs.
    - The Linux kernel image, root file system and sysroot are used when you package and run the application. If you take new EDF artifacts for these, update `yocto_artifacts` (see [Prerequisites](./README.md#prerequisites-edf-yocto-artifacts-and-sysroot)), then clean and rebuild the application in [Step 2](step2.md).

3. Application updates

    - If you update the host code, clean and rebuild the host only. Then copy the host ELF to the FAT partition of the SD card.
    - If you update the kernel code, clean and rebuild the kernel and the hardware link. Then copy the xclbin file to the FAT partition of the SD card.

When using Vitis export to Vivado flow to develop acceleration application, please follow [Vitis Export to Vivdao](../../Feature_Tutorials/03_Vitis_Export_To_Vivado/README.md) to do iteration.


<p class="sphinxhide" align="center"><sub>Copyright © 2020–2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>