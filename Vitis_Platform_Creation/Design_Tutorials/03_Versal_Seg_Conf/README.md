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

# AMD Versal Segmented Configuration Tutorial (VEK385 and VRK160)

***Version: 2026.2***

In this tutorial you build a segmented configuration design from scratch and run an AI Engine and PL application on it, in hardware emulation and on the board. Select the board with the `BOARD` variable:

| `BOARD` | Evaluation board |
|---|---|
| `vek385` (default) | VEK385 Rev B (Versal™ AI Edge Series Gen 2) |
| `vrk160` | VRK160 (Versal™ RF Series) |

```bash
cd ref_files
make all     BOARD=<vek385|vrk160> YOCTO_ARTIFACTS=<path to EDF artifacts>   # hardware emulation
make sd_card BOARD=<vek385|vrk160> YOCTO_ARTIFACTS=<path to EDF artifacts>   # files to run on the board
```

## What Is Segmented Configuration?

On Versal devices that support segmented configuration, the boot image no longer has to carry the whole design. This is not limited to one device family: this tutorial runs it on the VEK385 (Versal AI Edge Series Gen 2) and on the VRK160 (Versal RF Series). With segmented configuration the device boots in stages:

1. **Boot (`BOOT.bin`)**: the platform loader (PLM) configures only the processing system (PS), the NoC path to the LPDDR memory and the clocks that Linux needs. Linux boots from the EDF root file system.
2. **Run time**: the PL and AI Engine part of your design is a separate programmable device image (PDI) with a device tree overlay (`.dtbo`). Linux loads both with `fpgautil`, and XRT then talks to the new hardware.

```bash
fpgautil -b gm2aie.pdi -o gm2aie.dtbo
```

Segmented configuration gives you a fast boot, because the device boots only the PS and the LPDDR path, and it keeps the memory (LPDDR) reachable while the rest of the device is reconfigured.

> **Important:** Always use the `BOOT.bin` that `v++` generates for the same build as the PL and AI Engine PDI. Compatibility between the boot PDI and the PL PDI cannot be guaranteed across builds, so do not combine a `BOOT.bin` and a PDI from different builds.

For the details of the feature and the devices that support it see [Segmented Configuration in UG1273](https://docs.amd.com/r/en-US/ug1273-versal-acap-design/Segmented-Configuration).

The Vivado Versal Embedded Extensible Platform example design includes the AI Engine by default and uses segmented configuration on the `Master_NoC`. There is no option to enable the AI Engine. The design is split in two parts:

   - Base part: PS and PS-to-NoC-DDR connectivity, the part that is in `BOOT.bin`
   - Extensible part: PL and AI Engine regions, the part that is loaded at run time

   ![Application development](images/ced_structure.svg)

The PS configuration of the base part must match the settings of the AMD Embedded Development Framework (EDF) images, otherwise the EDF Linux does not boot. The example design already uses those settings. The NoC configuration of the base part does not affect the Linux boot. It affects the programming of the PL PDI at run time, so the PL PDI must match the NoC configuration of the `BOOT.bin` from the same build. For more information see the [AMD EDF documentation](https://edf.docs.amd.com/en/latest/).

## Flow Overview

The 2026.2 flow is built around the Boot Metadata Archive (BMA) and the Xilinx Shell Archive (XSA). The application is built directly from the XSAs, so no Vitis platform (`.xpfm`) has to be created.

| Step | What it does | Output |
|---|---|---|
| [Step 1](./step1.md) | Builds the boot metadata archive and the extensible hardware designs in Vivado. | `<board>_hw.xsa`, `<board>_hw_emu.xsa`, `metadata.bma` |
| [Step 2](./step2.md) | Compiles the AI Engine graph and the PL kernel, links them with the XSA, packages the design, runs it in hardware emulation and builds the files for the board. | `gm2aie.xclbin`, `gm2aie.pdi`, `gm2aie.dtbo`, `BOOT.bin` |

Navigate through this tutorial using the following links.

- [Prerequisites: EDF Yocto Artifacts and Sysroot](#prerequisites-edf-yocto-artifacts-and-sysroot)
- [Step 1: Build the Boot Metadata Archive and the Extensible Hardware](./step1.md)
- [Step 2: Build and Run the Application](./step2.md)

## Requirements and Assumptions

- A Linux host machine with Internet access (Step 1 clones the prebuilt boot components from GitHub).
- AMD Vivado™ and AMD Vitis™ 2026.2 installed and their `settings64.sh` sourced.
- Familiarity with the Vitis flow for custom Versal™ platforms. If not, start with the [Versal Custom Platform Creation Tutorial](../01_Versal_Flat/README.md) and the *Vitis Acceleration Flow User Guide* [(UG1701)](https://docs.amd.com/r/en-US/ug1701-vitis-accelerated-embedded/Getting-Started-with-Vitis-Unified-Software-Platform). To build and run a plain application on an AMD evaluation board without a custom hardware design, use the [Getting Started](../../../Getting_Started/README.md) tutorials.
- The EDF Yocto artifacts and sysroot, described next.
- For the board run: a VEK385 Rev B or a VRK160 evaluation board.

## Prerequisites: EDF Yocto Artifacts and Sysroot

The Linux kernel, root file system, QEMU boot files and the cross-compile sysroot come from the EDF Yocto artifacts. Download them before you start [Step 2](./step2.md). Step 1 needs only the Internet access mentioned above: it downloads the boot components from the [soc-prebuilt-firmware](https://github.com/Xilinx/soc-prebuilt-firmware/tree/xlnx_rel_v2026.2) repository, see [Step 1](./step1.md#1-build-the-boot-metadata-archive).

| Component | Description | Provenance |
| --- | --- | --- |
| Boot components in `BOOT.bin` | Arm® trusted firmware, second stage boot loader, platform loader firmware (`plmfw.elf`) and the device tree | The `vek385-versal_2ve_2vm` (VEK385) or `vrk160-versal` (VRK160) folder of the [soc-prebuilt-firmware](https://github.com/Xilinx/soc-prebuilt-firmware/tree/xlnx_rel_v2026.2) repository, branch `xlnx_rel_v2026.2`. Step 1 clones it and packs it into the boot metadata archive (BMA). |
| Linux software components | Root file system (`.wic.ufs`) | EDF disk-image package |
| Hardware emulation | QEMU prebuilt boot artifacts | EDF QEMU prebuilt package for the board |
| Linux SDK | Sysroot with the cross-compile libraries and headers | EDF application SDK |

1. Download the EDF Yocto artifacts from the [AMD Embedded Development Framework downloads and release notes page](https://edf.docs.amd.com/en/latest/downloads-and-release-notes.html). If the page redirects to the AMD account downloads portal, sign in and select the packages matching Vitis 2026.2 for your board: the platform disk-image package, the QEMU prebuilt package and the application SDK. The package names are listed below.
2. Extract the artifacts into one directory and set `YOCTO_ARTIFACTS` to it:

   | Package | VEK385 | VRK160 |
   |---|---|---|
   | Application SDK (sysroot) | `amd-cortexa78-mali-common_meta-edf-app-sdk` | `amd-cortexa72-common_meta-edf-app-sdk` |
   | Root file system image | `amd-cortexa78-mali-common_edf-platform-disk-image` (`.wic.ufs`) | `amd-cortexa72-common_edf-platform-disk-image` (`.wic.qemu-sd`) |
   | QEMU prebuilt boot artifacts | `amd-cortexa78-mali-common_vek385revb_qemu_prebuilt` | `amd-cortexa72-common_vrk160_qemu_prebuilt` |

   ```bash
   tree -L 1 yocto_artifacts      # example for VEK385
   yocto_artifacts
   |-- amd-cortexa78-mali-common_meta-edf-app-sdk
   |-- amd-cortexa78-mali-common_edf-platform-disk-image
   `-- amd-cortexa78-mali-common_vek385revb_qemu_prebuilt
   ```

3. Install the sysroot. The application SDK package contains a self-extracting installer in its `installer` folder. First make sure `LD_LIBRARY_PATH` is not set, because the installer fails if it is:

   ```bash
   unset LD_LIBRARY_PATH
   cd yocto_artifacts/amd-cortexa78-mali-common_meta-edf-app-sdk
   sh ./installer/<installer name>.sh -d $PWD/sdk -y
   ```

   `<installer name>` is the `.sh` file in the `installer` folder, for example `amd-edf-glibc-x86_64-meta-edf-app-sdk-cortexa72-cortexa53-amd-cortexa78-mali-common-toolchain` for VEK385. The sysroot is created at `<sdk package>/sdk/sysroots/cortexa72-cortexa53-amd-linux`.

> **Note:** The VRK160 flow uses the EDF artifacts of the early-access (ES1, Rev A) silicon, with the boot files of the `vrk160-versal` folder of the prebuilt firmware repository.

`make` checks that these artifacts and the sysroot are present before Step 2 starts (`check-yocto`) and tells you which one is missing.

## Directory Structure

```
ref_files/
  Makefile              entry point: make all | sd_card | run_test | step1 | clean  (BOARD=vek385|vrk160)
  boards/<board>/       everything that is specific to a board
    board.mk            EDF artifact names, boot components folder, root partition
    board.tcl           Vivado board part and block design of the extensible platform
    metadata_extracted/ board metadata that goes into the BMA (device tree sources)
  step1_hw/             Vivado script and the BMA build (common to all boards)
  step2_application/    AI Engine graph, PL kernel, host code and the Step 2 makefile (common)
  test.yml, test_vrk160.yml, description*.json   automated regression definitions (one per board)

The results of a build are in ref_files/build/<board>/
```

## Reference

- *Versal Adaptive SoC Design Guide* [(UG1273)](https://docs.amd.com/r/en-US/ug1273-versal-acap-design/Segmented-Configuration), Segmented Configuration
- *Vitis Acceleration Flow User Guide* [(UG1701)](https://docs.amd.com/r/en-US/ug1701-vitis-accelerated-embedded/Developing-Vitis-Kernels-and-Applications)
- [AMD Embedded Development Framework documentation](https://edf.docs.amd.com/en/latest/)
- [Vitis Embedded Platform Source Github Repository](https://github.com/Xilinx/Vitis_Embedded_Platform_Source)
- [Versal Custom Platform Creation Tutorial](../01_Versal_Flat/README.md)

## Changelog

### 2026.2

- Moved from `Vitis_System_Design/Design_Tutorials/03-Versal_AI_Edge_Gen2_Design_Flow` to `Vitis_Platform_Creation/Design_Tutorials/03_Versal_Seg_Conf` and rewritten in the style of the other Edge platform tutorials.
- The tutorial builds the design from scratch with scripts (Vivado batch flow) instead of the Vivado and Vitis IDE walkthrough.
- Replaced the platform flow with the XSA and BMA flow: the application is built from `vek385_hw_emu.xsa` (hardware emulation) and `vek385_hw.xsa` (hardware) without creating a `.xpfm`.
- Targets the VEK385 Rev B board with the EDF 2026.2 artifacts.
- Added the VRK160 board, migrated from the `VRK160_Vitis_EDF_Design_Flow` tutorial of the previous flow (platform creation with the Vitis IDE) to the XSA and BMA flow. The board is selected with `BOARD=vek385|vrk160`.

### 2026.1

- See the history of the previous `03-Versal_AI_Edge_Gen2_Design_Flow` tutorial.

<p class="sphinxhide" align="center"><sub>Copyright © 2020–2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
