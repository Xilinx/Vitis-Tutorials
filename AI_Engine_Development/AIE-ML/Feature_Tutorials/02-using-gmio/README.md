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

# GMIO Tutorial

***Version: Vitis 2026.2***

## Introduction

This tutorial targets AIE-ML devices, but shares test cases and description files with [AIE 02-using-gmio](../../../AIE/Feature_Tutorials/02-using-gmio).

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

* Understand the programming model and software programmability of the AI Engine GMIO
* Profile GMIO design in AI Engine simulator and improve performance
* Profile GMIO performance by event trace API or Linux system timer
* Measure the NOC bandwidth and make trade offs between GMIO and PLIO

## Steps

**Step 1 - AI Engine GMIO**: Copy test case from [Single AIE test cases](../../../AIE/Feature_Tutorials/02-using-gmio/single_aie_gmio).

Follow instructions in [AIE GMIO Programming Model](../../../AIE/Feature_Tutorials/02-using-gmio/single_aie_gmio.md). But, **run all make commands with `ARCH=aie-ml`**. For example:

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

To build system design targeting HW flow, run:

```bash
make sd_card TARGET=hw ARCH=aie-ml
```

To run on hardware, boot the board with the WIC SD card image, then login with username: `amd-edf`, password: `amd-edf`, and run:

```bash
mount /dev/mmcblk0p2 /media
cd /media
./host.exe a.xclbin
```

**Step 2 - AI Engine GMIO Performance Profile**: Copy test case from [Performance profile test cases](../../../AIE/Feature_Tutorials/02-using-gmio/perf_profile_aie_gmio).

Follow instructions in [AIE GMIO Performance Profile](../../../AIE/Feature_Tutorials/02-using-gmio/perf_profile_aie_gmio.md). But, **run all make commands with `ARCH=aie-ml`**. See run commands in step 1.

<p class="sphinxhide" align="center"><sub>Copyright © 2020–2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
