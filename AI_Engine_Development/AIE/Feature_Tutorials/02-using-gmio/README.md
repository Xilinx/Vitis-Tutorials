<table class="sphinxhide" style="width:100%;">
  <tr>
    <td align="center">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/logo-white-text.png">
        <img alt="AMD logo" src="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/xilinx-logo.png" width="30%">
      </picture>
      <h1>AMD Vitis™ AI Engine Tutorials</h1>
      <a href="https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vitis.html">See Vitis Development Environment on amd.com</a>
        </br>
      <a href="https://www.amd.com/en/products/software/vitis-ai.html">See Vitis AI Development Environment on amd.com</a>
    </td>
  </tr>
</table>

# GMIO Tutorial

***Version: Vitis 2026.2***

## Introduction

A global memory input/output (GMIO) port attribute connects external memory-mapped interfaces to or from the global memory. You make these connections between AI Engine kernels or programmable logic (PL) kernels and the logical global memory ports of a hardware platform design. This tutorial guides you through using the GMIO interface in the AI Engine simulator and hardware flows.

>**IMPORTANT**: Before starting this tutorial, set up the following.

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

3. **VCK190 QEMU Prebuilt Images**: Download and extract `amd-cortexa72-common_vck190_qemu_prebuilt.tar.gz` into `$YOCTO_ARTIFACTS/`.

```bash
tar xzf amd-cortexa72-common_vck190_qemu_prebuilt.tar.gz -C $YOCTO_ARTIFACTS/
```

4. **VCK190 EDF Platform Disk Image**: Download `edf-platform-disk-image-amd-cortexa72-common+versal-vck190-multidomain.rootfs.wic.xz` into `$YOCTO_ARTIFACTS/versal-vck190-multidomain_edf-platform-disk-image/`.

```bash
mkdir -p $YOCTO_ARTIFACTS/versal-vck190-multidomain_edf-platform-disk-image
cp edf-platform-disk-image-amd-cortexa72-common+versal-vck190-multidomain.rootfs.wic.xz \
   $YOCTO_ARTIFACTS/versal-vck190-multidomain_edf-platform-disk-image/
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
├── amd-cortexa72-common_vck190_qemu_prebuilt/
│   ├── combined.qemuboot.conf
│   ├── BOOT-versal-vck190-multidomain.bin
│   ├── edf-platform-disk-image-amd-cortexa72-common.rootfs.wic.qemu-sd
│   ├── qemu-hw-devicetrees/
│   └── ...
└── versal-vck190-multidomain_edf-platform-disk-image/
    └── edf-platform-disk-image-amd-cortexa72-common+versal-vck190-multidomain.rootfs.wic.xz
```

</details>

This tutorial targets VCK190 production board for 2026.2. For AIE-ML (VEK280) support, see [AIE-ML 02-using-gmio](../../../AIE-ML/Feature_Tutorials/02-using-gmio).

## Objectives

After completing this tutorial, you can:

* Understand the programming model and software programmability of the AI Engine GMIO.
* Profile GMIO design in AI Engine simulator and improve performance.
* Profile GMIO performance by event trace API or Linux system timer.
* Measure the NOC bandwidth and make trade offs between GMIO and PLIO.

## Steps

>**Note**: This tutorial assumes that you have a basic understanding of the Adaptive Data Flow (ADF) API and Xilinx® Runtime (XRT) API usage. For more information about ADF API and XRT usage, refer to AI Engine Runtime Parameter Reconfiguration Tutorial and the Versal Adaptive SoC AI Engine Programming Environment User Guide ([UG1076](https://docs.amd.com/access/sources/dita/map?isLatest=true&ft:locale=en-US&url=ug1076-ai-engine-environment)).

**Step 1 - AI Engine GMIO**: Introduces the programming model of AI Engine GMIO, including blocking and non-blocking GMIO transactions. For details, refer to [AIE GMIO Programming Model](./single_aie_gmio.md).

**Step 2 - AI Engine GMIO Performance Profile**: Introduces ways to create a performance profile of the AI Engine GMIO. Learn about the maximum supported GMIO ports and network on chip (NoC) bandwidth. For details, refer to [AIE GMIO Performance Profile](./perf_profile_aie_gmio.md).

> **Note**: This tutorial provides a Makefile. If ``make`` commands exist, you can run them. Detailed commands appear for clarity, and you can run them manually.

> **Note**: In this tutorial, the designs are self-contained in each step. You can start at any step based on your experience and requirements. However, concepts and options from earlier steps might not appear later. For best results, start at the beginning and work through to completion.

<p class="sphinxhide" align="center"><sub>Copyright © 2020–2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
