<table class="sphinxhide" style="width:100%;">
  <tr>
    <td align="center">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/logo-white-text.png">
        <img alt="AMD logo" src="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/xilinx-logo.png" width="30%">
      </picture>
      <h1>One-Time Environment Setup</h1>
      <a href="https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vitis.html">See Vitis™ Development Environment on amd.com</a>
    </td>
  </tr>
</table>

***Version: Vitis 2026.2***

Do this setup once. It prepares the tools and the EDF artifacts (SDK, QEMU prebuilt, and WIC images) that every board tutorial in this folder uses. The [GUI flow](./gui_flow.md) and the board guides refer back to this page and do not repeat it.

## 1. Source Vitis

This tutorial assumes that Vitis 2026.2 is already installed. Set up the tool environment in each new shell:

```bash
source <path_to_vitis_install>/settings64.sh
```

Make sure `PLATFORM_REPO_PATHS` is unset, or that it points to `<path_to_vitis_install>/base_platforms`. The IDE stores only the platform name (for example `vck190_base`), and another platform repository in this variable can take precedence over the one in your installation.

## 2. Download the EDF Artifacts

Create one folder for all artifacts and export it:

```bash
export YOCTO_ARTIFACTS=<path-to-artifacts>/yocto_artifacts
mkdir -p ${YOCTO_ARTIFACTS}
```

Download the EDF artifacts that match Vitis 2026.2 from the [EDF Downloads and Release Notes page](https://edf.docs.amd.com/en/latest/downloads-and-release-notes.html), and unzip each package into `${YOCTO_ARTIFACTS}/`. The packages you need depend on the board:

| Board | Application SDK (sysroot) | QEMU prebuilt | Disk image (SD card) | OSPI image |
|---|---|---|---|---|
| VCK190, VCK190 DFX | `amd-cortexa72-common_meta-edf-app-sdk` | `amd-cortexa72-common_vck190_qemu_prebuilt` | `amd-cortexa72-common_edf-platform-disk-image` | - |
| VEK280 | `amd-cortexa72-common_meta-edf-app-sdk` | `amd-cortexa72-common_vek280_qemu_prebuilt` | `amd-cortexa72-common_edf-platform-disk-image` | - |
| VRK160 | `amd-cortexa72-common_meta-edf-app-sdk` | `amd-cortexa72-common_vrk160_qemu_prebuilt` | `amd-cortexa72-common_edf-platform-disk-image` | `versal-vrk160-multidomain_edf-ospi` |
| VEK385 | `amd-cortexa78-mali-common_meta-edf-app-sdk` | `amd-cortexa78-mali-common_vek385revb_qemu_prebuilt` | `amd-cortexa78-mali-common_edf-platform-disk-image` | `versal-2ve-2vm-vek385-revb-multidomain_edf-ospi` |

What each artifact is used for:

| Artifact | Used for |
|---|---|
| Application SDK | The sysroot that the IDE uses to compile the host application |
| QEMU prebuilt | Boot images, `combined.qemuboot.conf`, and the root file system WIC image (`.wic.qemu-sd` or `.wic.ufs`) that the emulator boots. The IDE writes your design into it when you start the emulator |
| Disk image | The root file system image (`.wic.xz`) that you program to the SD card to run on the board |
| OSPI image | The boot image you program to the OSPI flash for boards that boot from OSPI |

## 3. Install the Application SDK

Run the installer of the SDK package of your board. The installer is a self-extracting script (`amd-edf-glibc-x86_64-meta-edf-app-sdk-…-toolchain.sh`). Install it into the SDK package folder:

```bash
<sdk-installer>.sh -d ${YOCTO_ARTIFACTS}/<application-sdk-package>/sdk -y
```

The sysroot that you enter in the IDE is then:

```text
${YOCTO_ARTIFACTS}/<application-sdk-package>/sdk/sysroots/cortexa72-cortexa53-amd-linux
```

> **Note:** `LD_LIBRARY_PATH` must not be set when you run the installer.

> **Note:** Use the SDK package of your board. The VEK385 uses the Cortex-A78 SDK (`amd-cortexa78-mali-common_meta-edf-app-sdk`), and the other boards use the Cortex-A72 SDK. The name of the sysroot folder inside every EDF SDK is `cortexa72-cortexa53-amd-linux`. It is the name of the toolchain target, so it does not tell you which SDK it belongs to.

## 4. Make a Private, Writable Copy of the QEMU Prebuilt

When you start the emulator, the IDE copies the `BOOT.bin` of your design into the QEMU prebuilt (and, depending on the board, into the OSPI image and the WIC image, with `wic cp`). The shared copy in `${YOCTO_ARTIFACTS}` can be read-only, and it can be shared with other users, so use a private copy in your workspace:

```bash
export WS=<path-to-workspace>/<BOARD>          # for example .../VCK190
mkdir -p ${WS}/qemu_combined
cp -prH ${YOCTO_ARTIFACTS}/<qemu-prebuilt-package> ${WS}/qemu_combined/
chmod -R u+w ${WS}/qemu_combined
```

The QEMU config file that you select in the **Start Emulator** dialog is then:

```text
${WS}/qemu_combined/<qemu-prebuilt-package>/combined.qemuboot.conf
```

The `prepare` step of the `vitis_flow.py` script in the board folder does this copy for you.

## 5. Start the Vitis Unified IDE

```bash
vitis -w ${WS}
```

Some boards need extra variables before you start the IDE. For VRK160, see [Enabling the VRK160 Platform in the IDE](./VRK160/README.md#enabling-the-vrk160-platform-in-the-ide).

## Next Step

Continue with the [GUI flow](./gui_flow.md), and then with the guide of your board.

<p class="sphinxhide" align="center"><sub>Copyright © 2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
