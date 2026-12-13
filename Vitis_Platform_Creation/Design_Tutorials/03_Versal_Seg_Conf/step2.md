<table class="sphinxhide" width="100%">
 <tr width="100%">
    <td align="center"><img src="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/xilinx-logo.png" width="30%"/><h1>Versal™ Segmented Configuration Tutorial (VEK385 and VRK160)</h1>
    <a href="https://www.xilinx.com/products/design-tools/vitis.html">See Vitis Development Environment on xilinx.com</br></a>
    </td>
 </tr>
</table>

# Step 2: Build and Run the Application

In this step you build an application for the extensible hardware of [Step 1](./step1.md) and run it. The application sends 128 integers from the host through a GMIO port to an AI Engine kernel that squares them, and a PL kernel (`s2mm`) writes the result to memory. The host compares the result with a golden output.

No Vitis platform (`.xpfm`) is created. `aiecompiler` and `v++` take the XSA that matches the target: `<board>_hw_emu.xsa` for hardware emulation and `<board>_hw.xsa` for hardware. `<board>` is `vek385` or `vrk160`, selected with `BOARD=`. The files of this step are common to both boards; the board specific settings are in `boards/<board>/board.mk`.

| Part | Source |
|---|---|
| AI Engine graph and kernel | [`src/graph.cpp`](./ref_files/step2_application/src/graph.cpp), [`src/graph.h`](./ref_files/step2_application/src/graph.h), [`src/kernels/mysquare.cc`](./ref_files/step2_application/src/kernels/mysquare.cc) |
| PL kernel | [`pl_kernel/s2mm.cpp`](./ref_files/step2_application/pl_kernel/s2mm.cpp) |
| Host application | [`host_src/host.cpp`](./ref_files/step2_application/host_src/host.cpp) |
| Link and package options | [`cfg/`](./ref_files/step2_application/cfg) |

## Hardware Emulation

```bash
cd ref_files
make all BOARD=<vek385|vrk160> YOCTO_ARTIFACTS=<path to EDF artifacts>
```

This runs `make step1` (if not done yet) and `make step2`. The sections below describe what `step2_application/Makefile` does.

### 1. Compile the AI Engine Graph

```bash
aiecompiler --platform <board>_hw_emu.xsa --output-archive=libsdf.a ... src/graph.cpp
```

`aiecompiler` accepts the XSA directly as the platform. The output is the AI Engine archive `libsdf.a` and the work directory `_aie`.

### 2. Compile the PL Kernel

```bash
v++ -t hw_emu --platform <board>_hw_emu.xsa -c -k s2mm --config cfg/s2mm.cfg -o s2mm.xo pl_kernel/s2mm.cpp
```

### 3. Link

```bash
v++ -t hw_emu --platform <board>_hw_emu.xsa -l -o sys_gm2aie_hw_emu.xsa s2mm.xo libsdf.a --config cfg/binary_container_1-link.cfg
```

The link configuration connects the kernels to the extensible regions of the XSA:

```ini
[connectivity]
nk=s2mm:1:s2mm
stream_connect=ai_engine_0.DataOut:s2mm.s
```

The output of the link is a new, fixed XSA (`sys_gm2aie_hw_emu.xsa`) that holds the base design and your kernels.

### 4. Package

```bash
v++ -t hw_emu -p -f sys_gm2aie_hw_emu.xsa libsdf.a --package.defer_aie_run \
    --config cfg/package.cfg --package.bma metadata.bma --package.out_dir package -o gm2aie.xclbin
```

- `-f` packages against the linked XSA.
- `--package.bma` supplies the boot components and the board metadata from the BMA of Step 1, so no root file system, `bl31` or U-Boot options are needed.
- `--package.defer_aie_run` keeps the AI Engine stopped until the application starts the graph.

The package folder contains the segmented configuration files:

| File | Content |
|---|---|
| `gm2aie.pdi` | the PL and AI Engine part of the design, loaded at run time |
| `gm2aie.dtbo` | the device tree overlay for the PL and AI Engine part (with the `zocl` node) |
| `gm2aie.xclbin` | the XRT container the application opens |
| `BOOT.bin` | the boot image for the base part, built from the BMA |
| `launch_hw_emu.sh` | the script that starts the hardware emulation |

### 5. Build the Host Application

The host application is cross compiled with the `aarch64` compiler of Vitis against the EDF sysroot, together with `aie_control_xrt.cpp` that `aiecompiler` generated.

### 6. Run in QEMU

The makefile creates a QEMU image set from the EDF artifacts, copies the application files into partition 2 of the root file system image (`wic cp`) and starts the emulation. The root partition is `/dev/sda2` for VEK385 (UFS image) and `/dev/mmcblk0p2` for VRK160 (SD image); it is set by `SD_ROOT_PART` in `board.mk`.

```bash
launch_hw_emu.sh -qemu-config combined.qemuboot.conf -login amd-edf -password amd-edf \
    -aie-sim-options aiesim_options.txt \
    -run-app "mount <root partition> /media; cd /media; ./run_app_hw_emu.sh"
```

Files copied to the image: `run_app_hw_emu.sh`, `application`, `gm2aie.xclbin`, `gm2aie.pdi`, `gm2aie.dtbo` and `emconfig.json`.

> **Note:** The boot image that QEMU uses depends on the board.
>
> - **VEK385:** QEMU boots the stock `BOOT.bin` of the EDF QEMU prebuilt package. Do not replace it with the `BOOT.bin` that `v++` created: the emulation then does not boot.
> - **VRK160:** the makefile replaces the stock `BOOT-versal-vrk160-multidomain.bin` (and the copy in `qemu-ospi.bin`) with the `BOOT.bin` that `v++` created (`SWAP_BOOT_BIN` in `board.mk`). Its device tree comes from the BMA and holds the `zocl_reserved_*` memory regions that the overlay needs. With the stock image `fpgautil` reports `Failed to apply Overlay`.
>
> In both cases the design is not in the boot image: that is the point of segmented configuration. The emulation loads the PL and AI Engine part at run time.

`run_app_hw_emu.sh` runs inside the emulated Linux:

```bash
fpgautil -b gm2aie.pdi -o gm2aie.dtbo     # load the PL and AI Engine part (segmented configuration)
# wait for the zocl DRM render node that the overlay creates
for i in {1..60}; do ls /dev/dri/by-path/platform*zyxclmm_drm-render >/dev/null 2>&1 && break; sleep 1; done
export XCL_EMULATION_MODE=hw_emu
./application ./gm2aie.xclbin
```

`fpgautil` loads the PDI through the FPGA manager and applies the device tree overlay, which creates the `zocl` device that XRT opens. The emulation of the whole system takes several minutes. When the application finishes, the log ends with:

```
GMIO 2020.2 Native XRT Testcase...
TEST PASSED
INFO: Embedded host run completed.
```

If the overlay cannot be applied, `fpgautil` prints `Failed to apply Overlay` and XRT reports `No such device with index '0'`. The labels in the device tree overlay do not match the device tree that Linux booted with, see the note in [Step 1](./step1.md).

## Hardware

```bash
cd ref_files
make sd_card BOARD=<vek385|vrk160> YOCTO_ARTIFACTS=<path to EDF artifacts>
```

This builds Step 1 and the application with the hardware XSA and BMA, and collects the files for the board in `build/<board>/hw_run`:

| File | Purpose |
|---|---|
| `BOOT.bin` | boot image, boots only the PS and LPDDR |
| `gm2aie.pdi`, `gm2aie.dtbo` | PL and AI Engine part, loaded at run time |
| `gm2aie.xclbin` | XRT container |
| `application` | host application |
| `embedded_exec.sh` | script that loads the PDI and starts the application on the board |

1. Program `BOOT.bin` to the boot device of the board (OSPI), and write the EDF root file system image (`edf-platform-disk-image-*.rootfs.wic*` of the disk-image package of your board) to the boot media. See the [EDF documentation](https://edf.docs.amd.com/en/latest/) for the board setup.
2. Boot the board and log in to Linux. Copy the files of `hw_run` to the board, for example with `scp`.
3. Run the script:

   ```bash
   ./embedded_exec.sh
   ```

   The script loads the second segment with `fpgautil -b gm2aie.pdi -o gm2aie.dtbo` and starts `./application gm2aie.xclbin`.

> **Note:** The hardware flow takes longer than hardware emulation because `v++` implements the design when it links the kernels.

## Using the Vitis IDE

You can also build and run the application in the Vitis IDE. The steps are the same as above, and no platform component is created: every component takes an XSA as input. For a detailed walkthrough of the Vitis IDE GUI flow, refer to the Getting Started tutorials for [VEK385](../../../Getting_Started/VEK385/README.md) or [VRK160](../../../Getting_Started/VRK160/README.md).

1. Create the HLS component (`s2mm`) and the AI Engine component (`gm2aie`) from the XSA of Step 1.
2. Create the integration project with the XSA, the PL kernel and the AI Engine graph. The input XSA decides the target: `<board>_hw_emu.xsa` creates a hardware emulation project and `<board>_hw.xsa` creates a hardware project. The link configuration is the one of [`cfg/binary_container_1-link.cfg`](./ref_files/step2_application/cfg/binary_container_1-link.cfg).
3. The IDE has no option for the boot metadata archive. Add the BMA from Step 1 to the `package.cfg` of the system project yourself, which is the same as `--package.bma` on the command line:

   ```ini
   [package]
   bma=<path to>/metadata.bma
   ```

4. Create the application component from the linked (fixed) XSA that the integration project builds. The wizard asks for the sysroot of the EDF application SDK, and it does not ask for a device tree overlay. Add `aie_control_xrt.cpp` and the host sources, as in the command line flow.
5. For hardware emulation, start the emulator from the system project. Select the `combined.qemuboot.conf` of the EDF QEMU prebuilt package as **QEMU Config File**. The IDE fills in the **Pre-Emulator Command**, which copies the files into the root file system image, so no separate step is needed to update the image.

   ![Start Emulator](images/step2/start_emulator.png)

<p class="sphinxhide" align="center"><sub>Copyright © 2020–2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
