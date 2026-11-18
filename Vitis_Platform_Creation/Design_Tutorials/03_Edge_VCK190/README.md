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

# Versal Custom Platform Creation Tutorial

***Version: 2026.2***

In this module, we treat the VCK190 board as a customized solution tailored to our customer's specific needs. We leverage the AMD Versal™ Adaptive SoC Extensible Part Support Example Design together with the **Embedded Development Framework (EDF)** Yocto artifacts to produce the essential software components. These components form the foundation of a dedicated embedded Versal acceleration platform tailored for the customer’s board. Finally, you will test this platform by running several applications.

From 2026.2 the Versal platforms are EDF (Yocto based) platforms: the boot chain, the Linux kernel, the root filesystem and the device tree — including the `zocl` node — come from the EDF image instead of a PetaLinux common image plus a platform-generated DTB.

If your goal is simply to create a platform for kernel validation, then the [Vitis Platform Quick Start](https://docs.amd.com/r/en-US/Vitis-Tutorials-Getting-Started/Vitis-Platform) offers a streamlined approach.

For your reference, the overall structure of this example system closely resembles the following:

![Vitis Platform structure](images/structure.svg)

In a general Vitis acceleration platform design, the Vitis platform and application development can be divided into these parts:

1. Platform hardware design creation in the AMD Vivado™ Design Suite. It exports an XSA file with clock, reset, AXI interface, and interrupt signals and properties.
2. Platform software preparation from the EDF Yocto artifacts, which supply the Linux kernel, rootfs, device tree, and boot components.
3. Application development directly from the extensible XSAs. No Vitis platform component or XPFM is created.
4. Create applications in Vitis from the extensible XSAs. Vitis generates a host application, an xclbin, and a `BOOT.bin` carrying the design's PDI and device tree.
5. Write the EDF rootfs WIC image to an SD card, injecting the `BOOT.bin`, host application and xclbin with `wic cp`.

In this module, you will utilize the Versal Extensible Part Support Design (CED) to create a hardware design. In contrast to the Versal Extensible Design, which is used in [Vitis Platform Quick Start](https://docs.amd.com/r/en-US/Vitis-Tutorials-Getting-Started/Vitis-Platform), the part support design takes a slightly different approach. Specifically, it empowers you to handle board-level configurations independently. This includes configuring processing system (PS) side peripherals and fine-tuning parameters related to double data rate (DDR) as needed. This flexibility ensures that you have full control over the configuration process to meet the unique requirements of your application.


To prepare the software components, you will use the EDF Yocto artifacts provided by AMD. The device tree is supplied by the EDF image rather than generated during platform creation, so DTB generation stays disabled. The boot components are embedded in the hardware XSA as a boot-metadata archive (bma) in step 1, and `v++ --package` uses them later to assemble `BOOT.BIN`. Once both the software and hardware components are ready, you will build and package applications directly from the extensible XSAs.

In each step, you will validate the generated files to make sure they work as expected. A frequent test methodology can help to narrow down the root causes if any error occurs. Lastly, you will run several test applications on this platform to verify it works.

The total flow is similar to the following:

![Vitis Platform structure](images/flow.png)

Navigate through these steps with the following table of contents links.

- [Step 1: Create a Hardware Design](./step1.md)
- [Step 2: Prepare the EDF Software Components](./step2.md)
- [Step 3: Run Applications from the Extensible XSA](./step3.md)
- [Iteration Guidelines](./Iteration_guideline.md)
- [Frequently Asked Questions](faq.md)

## Reference

- [UG1701: Vitis Acceleration Flow User Guide](https://docs.amd.com/r/en-US/ug1701-vitis-accelerated-embedded/Developing-Vitis-Kernels-and-Applications)
- [Vitis Embedded Platform Source Github Repository](https://github.com/Xilinx/Vitis_Embedded_Platform_Source)
- [Versal Adaptive SoC Programmable Network on Chip and Integrated Memory Controller LogiCORE IP Product Guide (PG313)](https://docs.amd.com/r/en-US/pg313-network-on-chip)

## Changelog
### 2026.2

- Migrate to the EDF (Yocto) flow. The PetaLinux common image is replaced by the EDF Yocto artifacts, and the boot components are carried in a boot-metadata archive (BMA) that is imported into the hardware XSAs in step 1 and passed to `v++ --package` in step 3.
- Applications are built directly from the extensible XSAs. The Vitis platform component (and the extensible XPFM) creation step is removed.

### 2024.2
- The Platform Creation Wizard now includes an option to generate the DTB during platform creation, replacing the createdts command used in previous release.
### 2022.2

- `createdts` add support for your device tree.

### 2022.1

- From 2022.1 through 2025.2, the tutorial used a pre-built Linux common image instead of building Linux components with PetaLinux. For the current EDF flow, see the 2026.2 instructions above. If you wish to customize a legacy PetaLinux-based system, refer to the [PetaLinux Customization Tutorial](../../Feature_Tutorials/02_petalinux_customization/README.md).
- Simplify the device tree generation flow by using the newly introduced `createdts` XSCT command.
- Add validation for every step's output.

### 2021.2

- In Step 1, the Vivado project exports the XSA for hardware and hardware emulation separately. When creating the platform in [step3](./step3.md), it is recommended to provide separate XSA for hardware and hardware emulation.

<p class="sphinxhide" align="center"><sub>Copyright © 2020–2025 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
