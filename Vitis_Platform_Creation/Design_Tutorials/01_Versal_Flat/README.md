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

This tutorial shows how to bring up a Versal™ adaptive SoC on a custom board, from the hardware design to applications running in hardware emulation and on the board. It supports two boards. Both follow the same two-step flow, but they differ in how much of it is walked through:

| Board | Device | Coverage |
|-------|--------|----------|
| **VCK190** | Versal AI Core (AIE) | Full step-by-step walkthrough, including the Vivado and Vitis GUI flow ([Step 1](./step1.md), [Step 2](./step2.md)). |
| **VEK280** | Versal AI Edge (AIE-ML) | Makefile flow only. See [VEK280 Makefile Flow](./vek280.md). |

The remainder of this page, and the Step 1 and Step 2 pages, describe the VCK190 flow in detail. Everything said there about the flow (part support design, EDF artifacts, boot-metadata archive, building directly from the extensible XSAs) applies equally to VEK280.

In this module, we treat the board as a customized solution tailored to a customer's specific needs. We leverage the AMD Versal™ Adaptive SoC Extensible Part Support Example Design together with the **Embedded Development Framework (EDF)** Yocto artifacts, which supply the boot components, Linux kernel, root file system and device tree, including the `zocl` node.

## A Shorter Flow: No Separate Platform Creation Step

Earlier releases of this tutorial had a step between the hardware design and the applications in which you assembled a Vitis platform from the XSA and the Linux software components. That step is gone. The flow now goes straight from the extensible hardware design to building and testing applications:

1. **Step 1: Create the hardware design.** In the AMD Vivado™ Design Suite, build the extensible design for your board. Vivado exports the extensible XSAs (hardware and hardware emulation), which carry the clock, reset, AXI interface and interrupt properties of the platform, together with the boot-metadata archive (BMA) built from the EDF boot components.
2. **Step 2: Compile, link, package and run applications.** Use the extensible XSAs directly. Vitis compiles the kernels, links them with the XSA and packages the result into the host application, the xclbin and a `BOOT.bin`. You then test the application in hardware emulation, and on the board in the hardware flow.

The EDF Yocto artifacts and the boot artifacts only need to be downloaded (see [Prerequisites](#prerequisites-edf-yocto-artifacts-and-sysroot)). The device tree comes from the EDF image and `v++ --package` regenerates it for your design from the BMA, so no device tree generation or platform packaging is needed.

The total flow is similar to the following:

![Vitis Platform structure](images/flow.svg)

In this module, you utilize the Versal Extensible Part Support Design (CED) to create the hardware design. In contrast to the Versal Extensible Design, which is used for the AMD evaluation boards in the [Getting Started](../../../Getting_Started/README.md) tutorials, the part support design empowers you to handle board-level configurations independently. This includes configuring processing system (PS) side peripherals and fine-tuning parameters related to double data rate (DDR) as needed. This flexibility ensures that you have full control over the configuration process to meet the unique requirements of your application.

If your goal is simply to build and run an application on an AMD evaluation board, you do not need to create a hardware design. The [Getting Started](../../../Getting_Started/README.md) tutorials show the Vitis Unified IDE GUI flow ([GUI flow](../../../Getting_Started/gui_flow.md)) that uses the EDF boot and software artifacts for each board.

For your reference, the overall structure of this example system closely resembles the following:

![Vitis Platform structure](images/structure.svg)

In each step, you validate the generated files to make sure they work as expected. A frequent test methodology helps to narrow down the root cause if any error occurs. Lastly, you run test applications in hardware emulation and on the board (the `hw` flow), then write the EDF root file system WIC image to an SD card, injecting the `BOOT.bin`, host application and xclbin with `wic cp`.

## Prerequisites: EDF Yocto Artifacts and Sysroot

Both boards take their Linux kernel, root file system and cross-compile sysroot from the EDF Yocto artifacts. The boot components come from the AMD prebuilt firmware repository. Get both before you start Step 1. The extensible XSAs exported in [Step 1](./step1.md) are used directly in [Step 2](./step2.md).

| Component | Conventional path or filename | Description | Where to get it |
| --- | --- | --- | --- |
| Boot components in BOOT.BIN | `bl31.elf`, `u-boot.elf`, `plmfw.elf`, `psmfw.elf` | Arm® trusted firmware, second stage boot loader, platform and power management firmware | [soc-prebuilt-firmware](https://github.com/Xilinx/soc-prebuilt-firmware/tree/xlnx_rel_v2026.2) repository, branch `xlnx_rel_v2026.2` (not on the EDF download page). Packed into the boot-metadata archive (BMA) in Step 1. |
| Boot components in BOOT.BIN | `cortexa72-linux.dtb` | Device tree, including the `zocl` node | Regenerated by `v++ --package` from the BMA |
| Linux software components | rootfs WIC | Linux kernel and file system | EDF download page: prebuilt WIC image (platform disk-image package) |
| Hardware emulation | QEMU prebuilt | Boot artifacts that QEMU uses in hardware emulation | EDF download page: QEMU file set for the board |
| Linux SDK | sysroot | Cross compile and header files | EDF download page: application SDK |

> Note: The root filesystem and sysroot are not components of the platform itself. They are used to compile the applications and to boot the target.

### 1. Download the EDF Software Artifacts

Open the [AMD Embedded Development Framework downloads and release notes page](https://edf.docs.amd.com/en/latest/downloads-and-release-notes.html). If the page redirects to the AMD account downloads portal, sign in and select the packages matching Vitis 2026.2. The page offers the files as separate downloads, so download each of the following three items on its own:

- **Application SDK** (`amd-cortexa72-common_meta-edf-app-sdk`), used for the sysroot. It is shared by VCK190 and VEK280.
- **QEMU file set** for your board (`amd-cortexa72-common_<board>_qemu_prebuilt`, with `<board>` set to `vck190` or `vek280`), used for hardware emulation.
- **Prebuilt WIC image** (`amd-cortexa72-common_edf-platform-disk-image`), the root file system image. It is shared by VCK190 and VEK280.

Extract them into a single directory, referred to below as `yocto_artifacts`. For the VCK190 walkthrough, create it next to the `custom_hardware_platform` folder of Step 1 (`WorkSpace/yocto_artifacts`). For the VEK280 Makefile flow, `YOCTO_ARTIFACTS` points to it.

### 2. Download the Boot Artifacts

The boot artifacts (`bl31.elf`, `u-boot.elf`, `plmfw.elf`, `psmfw.elf`, `bootgen.bif` and so on) are required to create the boot-metadata archive in Step 1. They are not part of the EDF download page. Get them from the [soc-prebuilt-firmware](https://github.com/Xilinx/soc-prebuilt-firmware/tree/xlnx_rel_v2026.2) repository (branch `xlnx_rel_v2026.2`). The board folder is `vck190-versal` for the VCK190 and `vek280-versal` for the VEK280. Clone the repository into `yocto_artifacts` and copy the folder of your board to `versal-<board>-multidomain_packagegroup-boot-artifacts/boot.bin-extracted`. This is the location that the makefiles and `run.tcl` look for:

```bash
cd yocto_artifacts
git clone --depth 1 -b xlnx_rel_v2026.2 https://github.com/Xilinx/soc-prebuilt-firmware.git
mkdir versal-vck190-multidomain_packagegroup-boot-artifacts          # versal-vek280-... for the VEK280
cp -r soc-prebuilt-firmware/vck190-versal \
      versal-vck190-multidomain_packagegroup-boot-artifacts/boot.bin-extracted   # vek280-versal for the VEK280
```

The result looks like this:

```bash
tree -L 2 yocto_artifacts
yocto_artifacts
|-- amd-cortexa72-common_meta-edf-app-sdk            # application SDK (sysroot), both boards
|-- amd-cortexa72-common_edf-platform-disk-image     # prebuilt WIC image, both boards
|-- amd-cortexa72-common_<board>_qemu_prebuilt       # QEMU file set (vck190 or vek280)
|-- soc-prebuilt-firmware                            # cloned repository
`-- versal-<board>-multidomain_packagegroup-boot-artifacts
    `-- boot.bin-extracted   # bl31.elf, u-boot.elf, plmfw.elf, psmfw.elf, bootgen.bif, ...
```

There is no separate device tree preparation step: `v++ --package` regenerates the DTB for your design from the metadata in the BMA, and that is where the `zocl` node comes from.

### 3. Install the Sysroot

The EDF application SDK package contains a self-extracting installer, `amd-edf-glibc-x86_64-meta-edf-app-sdk-cortexa72-cortexa53-amd-cortexa72-common-toolchain.sh`, in its `installer` folder. The package may also contain a copy with the release and build ID in its name (for example `...-toolchain-26.11+release-S11071327.sh`); use whichever `.sh` file is in the folder.

First, make sure `LD_LIBRARY_PATH` is not set. The installer fails if it is:

```bash
unset LD_LIBRARY_PATH
```

Then go to the SDK folder and run the installer. The `-d` option takes the full path of the output directory and `-y` accepts the prompts:

```bash
cd yocto_artifacts/amd-cortexa72-common_meta-edf-app-sdk
sh ./installer/amd-edf-glibc-x86_64-meta-edf-app-sdk-cortexa72-cortexa53-amd-cortexa72-common-toolchain.sh -d $PWD/sdk -y
```

This produces the sysroot at `amd-cortexa72-common_meta-edf-app-sdk/sdk/sysroots/cortexa72-cortexa53-amd-linux`, which is the path you give to Vitis (VCK190 GUI flow) or that the VEK280 `make` flow checks.

The `make` flow checks that the boot artifacts and the sysroot are present before it starts (`check-edf`).

Navigate through these steps with the following table of contents links.

- [Prerequisites: EDF Yocto Artifacts and Sysroot](#prerequisites-edf-yocto-artifacts-and-sysroot)
- [Step 1: Create a Hardware Design](./step1.md)
- [Step 2: Run Applications from the Extensible XSA](./step2.md)
- [VEK280 Makefile Flow](./vek280.md)
- [Iteration Guidelines](./Iteration_guideline.md)
- [Frequently Asked Questions](faq.md)

## Reference

- [UG1701: Vitis Acceleration Flow User Guide](https://docs.amd.com/r/en-US/ug1701-vitis-accelerated-embedded/Developing-Vitis-Kernels-and-Applications)
- [Vitis Embedded Platform Source Github Repository](https://github.com/Xilinx/Vitis_Embedded_Platform_Source)
- [Versal Adaptive SoC Programmable Network on Chip and Integrated Memory Controller LogiCORE IP Product Guide (PG313)](https://docs.amd.com/r/en-US/pg313-network-on-chip)

## Changelog
### 2026.2

- Add VEK280 support, with a Makefile-only flow ([VEK280 Makefile Flow](./vek280.md)). The tutorial directory is renamed from `03_Edge_VCK190` to `01_Versal_Flat`.
- Migrate to the EDF (Yocto) flow. The PetaLinux common image is replaced by the EDF Yocto artifacts, and the boot components are carried in a boot-metadata archive (BMA) that is imported into the hardware XSAs in step 1 and passed to `v++ --package` in step 2.
- Applications are compiled, linked and packaged directly from the extensible XSAs, so the platform creation step is removed. The EDF artifact download and sysroot installation moved into the [Prerequisites](#prerequisites-edf-yocto-artifacts-and-sysroot) section, and the application step is now Step 2 (it was Step 3).

### 2024.2
- The Platform Creation Wizard now includes an option to generate the DTB during platform creation, replacing the createdts command used in previous release.
### 2022.2

- `createdts` add support for your device tree.

### 2022.1

- From 2022.1 through 2025.2, the tutorial used a pre-built Linux common image instead of building Linux components with PetaLinux. For the current EDF flow, see the 2026.2 instructions above. If you wish to customize a legacy PetaLinux-based system, refer to the [PetaLinux Customization Tutorial](../../Feature_Tutorials/02_petalinux_customization/README.md).
- Simplify the device tree generation flow by using the newly introduced `createdts` XSCT command.
- Add validation for every step's output.

### 2021.2

- In Step 1, the Vivado project exports the XSA for hardware and hardware emulation separately. When creating the platform, it is recommended to provide separate XSA for hardware and hardware emulation.

<p class="sphinxhide" align="center"><sub>Copyright © 2020–2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
