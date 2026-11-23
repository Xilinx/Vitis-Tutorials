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

AI Engine kernels can share a single processor and execute in an interleaved manner. In addition, they can also share multiple stream connections on a single physical channel. The explicit packet switching feature allows fine-grain control over how packets are generated, distributed, and consumed in a graph computation. Explicit packet switching is typically recommended in cases where many low bandwidth streams from a common programmable logic (PL) source can be distributed to different AI Engine destinations. Similarly, many low bandwidth streams from different AI Engine sources to a common PL destination can also take advantage of this feature. Because a single physical channel is shared between multiple streams, you minimize the number of AI Engine - PL interface streams used.

This tutorial covers three main steps.

* Step 1 creates buffer interface AI Engine kernels that share the same AI Engine - PL interface streams.
* Step 2 creates designs with float and `cint16` data types.
* Step 3 creates packet stream interface AI Engine kernels that share AI Engine - PL interface streams.

The AI Engine kernels differ in each step. Step 3 introduces packet stream interfaces and associated built-in functions. Steps 1 and 3 describe the graph construction but with differences. All these designs share the same PL kernels introduced in step 1. The PS codes for these steps are similar. Step 1 and step 2 detail them (with differences).

The current version of the AI Engine tools supports only integer format values in data files for the AI Engine simulator. Steps 1 and 2 detail the data format and how to convert data from other types to integer format.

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

This tutorial targets VCK190 production board for 2026.2. For AIE-ML (VEK280) support, see [AIE-ML 04-packet-switching](../../../AIE-ML/Feature_Tutorials/04-packet-switching).

## Objectives

After completing this tutorial, you can:

* Construct a packet switching graph
* Understand the packet format for packet switching
* Write an AI Engine kernel that handles packet stream explicitly
* Design PL kernels for packet switching
* Write a PS application for hardware and hardware emulation flows

## Steps

**Step 1**: Construct an explicit packet switching graph with buffer interface AI Engine kernels. This step also introduces PL kernels and PS code for the system design. Refer to [Buffer-Based AI Engine Kernels](./buffer_based_aie_kernel.md) for more details.

**Step 2**: Special consideration on float and `cint*` data types. Refer to [Buffer-Based AI Engine Kernels with Mixed Data Types](./buffer_based_mix_data_type.md) for more details.

**Step 3**: Introduce the packet stream interface and built-in functions for AI Engine kernels. This lets you fine control how the system decodes and constructs packets. Refer to [Packet Stream-Based AI Engine Kernels](./pktstream_based_aie_kernel.md) for more details.

>**Note:** This tutorial provides a Makefile and instructions.

>**Hint:** The designs in this tutorial are self-contained in each step, but the steps refer to previous steps. Therefore, it is highly recommended to start from the beginning and progress to completion.

### Support

GitHub issues will be used for tracking requests and bugs. For questions go to [forums](https://adaptivesupport.amd.com/s/topiccatalog).

<p class="sphinxhide" align="center"><sub>Copyright © 2020–2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
