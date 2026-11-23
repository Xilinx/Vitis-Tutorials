<table class="sphinxhide" style="width:100%;">
  <tr>
    <td align="center">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/logo-white-text.png">
        <img alt="AMD logo" src="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/xilinx-logo.png" width="30%">
      </picture>
      <h1>AMD Vitis™ AI Engine Tutorials</h1>
      <a href="https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vitis.html">See Vitis™ Development Environment on amd.com</a>
        </br>
      <a href="https://www.amd.com/en/products/software/vitis-ai.html">See Vitis™ AI Development Environment on amd.com</a>
    </td>
  </tr>
</table>

# Packet Switching Tutorial

***Version: Vitis 2026.2***

## Introduction

This tutorial targets AIE-ML devices, but shares test cases and description files with [AIE 04-packet-switching](../../../AIE/Feature_Tutorials/04-packet-switching).

>**IMPORTANT**: Before beginning the tutorial, install the AMD Vitis™ unified software platform 2026.2. This Vitis release includes all the embedded base platforms including the VEK280 base platform that this tutorial uses.

This tutorial targets VEK280 board for 2026.2 version.

## Prerequisites

### Vitis Software Platform

Vitis base platform is delivered through the installer as default, no need to install base platform separately. Install the [Vitis Software Platform 2026.2](https://docs.amd.com/r/en-US/ug1701-vitis-accelerated-embedded/Vitis-Software-Platform-Installation).

Set the environment:

```bash
source <Vitis_install_path>/settings64.sh
```

### EDF Yocto Artifacts

<details>
<summary>EDF Yocto Artifacts: Download and Install</summary>

#### *EDF Yocto Artifacts*: Download and Install

The EDF (Embedded Development Framework) replaces PetaLinux common images. You need to download three artifacts from the [AMD EDF Documentation downloads page](https://edf.docs.amd.com/en/latest/downloads-and-release-notes.html):

1. Create a directory for the artifacts and set the environment variable:

```bash
mkdir -p <path-to-design>/yocto_artifacts
export YOCTO_ARTIFACTS=<path-to-design>/yocto_artifacts
```

2. **EDF Application SDK**: Download `amd-edf-glibc-x86_64-meta-edf-app-sdk-cortexa72-cortexa53-amd-cortexa72-common-toolchain` and run the installer script. Set the output path to `$YOCTO_ARTIFACTS/amd-cortexa72-common_meta-edf-app-sdk/sdk`.

```bash
./amd-edf-glibc-x86_64-meta-edf-app-sdk-cortexa72-cortexa53-amd-cortexa72-common-toolchain-*.sh
# Enter target directory: <path-to-design>/yocto_artifacts/amd-cortexa72-common_meta-edf-app-sdk/sdk/
```

3. **VEK280 QEMU Prebuilt Images**: Download and extract `amd-cortexa72-common_vek280_qemu_prebuilt.tar.gz` into `$YOCTO_ARTIFACTS/`.

```bash
tar xzf amd-cortexa72-common_vek280_qemu_prebuilt.tar.gz -C $YOCTO_ARTIFACTS/
```

4. **VEK280 EDF Platform Disk Image**: Download `edf-platform-disk-image-amd-cortexa72-common+versal-vek280-multidomain.rootfs.wic.xz` into `$YOCTO_ARTIFACTS/versal-vek280-multidomain_edf-platform-disk-image/`.

```bash
mkdir -p $YOCTO_ARTIFACTS/versal-vek280-multidomain_edf-platform-disk-image
cp edf-platform-disk-image-amd-cortexa72-common+versal-vek280-multidomain.rootfs.wic.xz \
   $YOCTO_ARTIFACTS/versal-vek280-multidomain_edf-platform-disk-image/
```

#### Folder Structure

After downloading and extracting, the `$YOCTO_ARTIFACTS` directory should have the following structure:

```
yocto_artifacts/
├── amd-cortexa72-common_meta-edf-app-sdk/
│   └── sdk/
│       ├── environment-setup-cortexa72-cortexa53-amd-linux
│       ├── sysroots/
│       └── ...
├── amd-cortexa72-common_vek280_qemu_prebuilt/
│   ├── combined.qemuboot.conf
│   ├── BOOT-versal-vek280-multidomain.bin
│   ├── edf-platform-disk-image-amd-cortexa72-common.rootfs.wic.qemu-sd
│   ├── qemu-hw-devicetrees/
│   └── ...
└── versal-vek280-multidomain_edf-platform-disk-image/
    └── edf-platform-disk-image-amd-cortexa72-common+versal-vek280-multidomain.rootfs.wic.xz
```

</details>

## Objectives

After completing this tutorial, you can:

* Construct a packet switching graph
* Understand the packet format for packet switching
* Write an AI Engine kernel that handles packet stream explicitly
* Design PL kernels for packet switching
* Write a PS application for hardware and hardware emulation flows

## Steps

**Note:** Copy test cases and follow instructions in [AIE 04-packet-switching](../../../AIE/Feature_Tutorials/04-packet-switching). Run all make commands with `ARCH=aie-ml`. For example:

**Step 1**: Copy test case from [Buffer AIE](../../../AIE/Feature_Tutorials/04-packet-switching/buffer_aie).

Follow instructions in [Buffer-Based AI Engine Kernels](../../../AIE/Feature_Tutorials/04-packet-switching/buffer_based_aie_kernel.md).

To build AIE graph, run:

```bash
make aie ARCH=aie-ml
```

To run `aiesimulator`, run:

```bash
make aiesim ARCH=aie-ml
```

To run HW emulation, run:

```bash
make run TARGET=hw_emu ARCH=aie-ml
```

After Linux has booted, the application runs automatically. Login credentials: username: `amd-edf`, password: `amd-edf`. To exit QEMU press `Ctrl+A` and then press `x`.

To build the SD card image for hardware, run:

```bash
make sd_card TARGET=hw ARCH=aie-ml
```

To run on hardware, boot the board with the WIC SD card image, then login with username: `amd-edf`, password: `amd-edf`, and run:

```bash
mount /dev/mmcblk0p2 /media
cd /media
./host.exe a.xclbin
```

**Step 2**: Copy test case from [Buffer AIE mix types](../../../AIE/Feature_Tutorials/04-packet-switching/buffer_aie_mix_int32_float_cint16).

Follow instructions in [Buffer-Based AI Engine Kernels with Mixed Data Types](../../../AIE/Feature_Tutorials/04-packet-switching/buffer_based_mix_data_type.md). But, **run all make commands with `ARCH=aie-ml`**. See run commands in step 1.

**Step 3**: Copy test case from [Pktstream AIE](../../../AIE/Feature_Tutorials/04-packet-switching/pktstream_aie).

Follow instructions in [Packet Stream-Based AI Engine Kernels](../../../AIE/Feature_Tutorials/04-packet-switching/pktstream_based_aie_kernel.md). But, **run all make commands with `ARCH=aie-ml`**. See run commands in step 1.

### Support

GitHub issues are used for tracking requests and bugs. For questions go to [forums](https://adaptivesupport.amd.com/s/?language=en_US).

<p class="sphinxhide" align="center"><sub>Copyright © 2020–2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
