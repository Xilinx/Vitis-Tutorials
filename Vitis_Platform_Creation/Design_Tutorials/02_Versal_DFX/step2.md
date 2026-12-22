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

# Step 2: Build and Run the Reconfigurable Modules

[Back to Step 1](./step1.md) | [Overview](./README.md)

In this step you build two reconfigurable modules (RMs) for the DFX design of Step 1 and run them:

| RM | Content | Application |
|---|---|---|
| RM1 | PL vector-addition kernel `vadd` | `simple_vadd` |
| RM2 | AI Engine graph with PL data movers (`aie_sys_design` on VCK190, `aie-ml_sys_design` on VEK280) | `aie_adder` (VCK190) or `aieml_system` (VEK280) |

Both examples are copied from the Vitis installation (`$XILINX_VITIS/samples`). Both RMs are loaded into the same reconfigurable partition; the static design and `BOOT.bin` are shared.

The applications are built directly from the XSAs of [Step 1](./step1.md). No Vitis platform or `.xpfm` is used.

> **Scope.** This tutorial shows how to create and run the two reconfigurable modules with `v++` and XRT. It covers the DFX design built in Step 1 only. It does not cover segmented configuration (see [03_Versal_Seg_Conf](../03_Versal_Seg_Conf)), where the PL and AI Engine PDI is loaded explicitly with `fpgautil`.

## Inputs from Step 1

Everything in this step starts from the files that Step 1 leaves in `build/<board>/vivado/`:

| File | Used for |
|---|---|
| `hw_emu.xsa` | Compile, link and package for hardware emulation (flat design, no DFX). |
| `rp_abstract.xsa` | Compile and link of each RM for hardware. |
| `static.xsa` | `--package.static_xsa`: the static design that the partial xclbin loads onto. |
| `metadata.bma` | `--package.bma`: boot components and board metadata for `BOOT.bin`. The same archive is embedded in each XSA (checked at the end of Step 1). |

## Fast Track: Makefile Flow

```bash
cd ref_files
make step2   BOARD=vck190 YOCTO_ARTIFACTS=<path to EDF artifacts>   # hardware emulation of both RMs (or BOARD=vek280)
make sd_card BOARD=vck190 YOCTO_ARTIFACTS=<path to EDF artifacts>   # partial xclbins and BOOT.bin for the board
```

`YOCTO_ARTIFACTS` is the directory prepared in the [Prerequisites](./README.md#prerequisites-edf-yocto-artifacts-and-sysroot). (`make all BOARD=<board> YOCTO_ARTIFACTS=<path>` runs Step 1 and then hardware emulation.) The sections below show the commands that the makefiles `step2_validate/makefile_vadd` and `makefile_aie` run, so you can run them one at a time.

## Build the Reconfigurable Modules in Hardware Emulation

> **Hardware emulation is not a DFX run.** Hardware emulation of DFX designs is not supported in 2026.2. The `hw_emu.xsa` from Step 1 is therefore a flat design with the same PL and AI Engine content, without a reconfigurable partition. Hardware emulation checks that the application of each RM works. It does not exercise the swap of RM1 and RM2. Run the swap on the board, see [Run on the Board](#run-on-the-board).

### RM1: PL Kernel `vadd`

1. **Compile the kernel** with the XSA as the platform:
   ```bash
   v++ -c -t hw_emu --platform hw_emu.xsa -k vadd --temp_dir _x.hw_emu -o _x.hw_emu/vadd.xo src/vadd.cpp
   ```
   The XSA must match the target. Handing the hardware XSA to a `hw_emu` build fails with `[v++ 60-2453] This platform does not support the 'hw_emu' target`.
2. **Link** the kernel into the extensible region:
   ```bash
   v++ -l -t hw_emu --platform hw_emu.xsa --temp_dir _x.hw_emu -o build_dir.hw_emu/krnl_vadd.link.xsa _x.hw_emu/vadd.xo
   ```
   The output is a new, fixed XSA that holds the platform and the kernel.
3. **Build the host application** with the cross compiler and the sysroot from the [Prerequisites](./README.md#prerequisites-edf-yocto-artifacts-and-sysroot):
   ```bash
   $XILINX_VITIS/gnu/aarch64/lin/aarch64-linux/bin/aarch64-linux-gnu-g++ -o simple_vadd src/host.cpp src/cmdlineparser.cpp src/logger.cpp \
       -I$SYSROOT/usr/include/xrt -I$SYSROOT/usr/include -std=c++17 \
       -L$SYSROOT/usr/lib -luuid -lxrt_coreutil -lxilinxopencl -lpthread -lrt -lstdc++ --sysroot=$SYSROOT
   ```
4. **Package** the linked XSA with the BMA:
   ```bash
   v++ -p -t hw_emu --package.bma metadata.bma --package.out_dir package.hw_emu \
       -s -f build_dir.hw_emu/krnl_vadd.link.xsa -o build_dir.hw_emu/krnl_vadd.xclbin
   ```
   - `-f` packages against the linked (fixed) XSA.
   - `--package.bma` supplies the boot components and the board metadata. `v++` combines them with the PDI and the device tree of your design into `BOOT.bin`, so no `--package.rootfs`, `--package.bl31` or `--package.uboot` option is needed. They are deprecated for EDF platforms.

### RM2: AI Engine Graph with PL Data Movers

The example is `aie_sys_design` on VCK190 and `aie-ml_sys_design` on VEK280. Its makefile runs these steps:

1. **Compile the graph.** `aiecompiler` takes the XSA directly as the platform:
   ```bash
   aiecompiler --platform hw_emu.xsa --target=hw --pl-freq=100 --workdir=Work --output-archive=libadf.a <graph>.cpp
   ```
2. **Compile the PL kernels** with `v++ -c -t hw_emu --platform hw_emu.xsa -k <kernel> ...`, as for `vadd`.
3. **Link** the kernels and the graph archive. The connectivity of the data movers is in `system.cfg`:
   ```bash
   v++ -l -t hw_emu --platform hw_emu.xsa <kernels>.xo libadf.a --config system.cfg -o build_dir.hw_emu/<rm>.link.xsa
   ```
4. **Package.** The emulation package keeps the AI Engine stopped until the application starts the graph:
   ```bash
   v++ -p -t hw_emu --package.bma metadata.bma --package.defer_aie_run --package.out_dir package.hw_emu \
       -s -f build_dir.hw_emu/<rm>.link.xsa libadf.a -o build_dir.hw_emu/<rm>.xclbin
   ```
5. **Build the host application** as for `vadd`.

### Run in QEMU

For each RM the makefile then does the following:

1. **Prepare the QEMU image.** The EDF root file system image and the board's QEMU prebuilt from `YOCTO_ARTIFACTS` are combined. The new `BOOT.bin` from `package.hw_emu` replaces the prebuilt one, and the application, xclbin and `emconfig.json` are copied into the image with `wic cp`. Only the new `BOOT.bin` has the device tree node for `zocl`. With the stock one XRT reports `No such device with index '0'`.
2. **Run.** `launch_hw_emu.sh` boots the image under QEMU with the simulated hardware, logs in as `amd-edf` and runs the application. A successful run ends with `TEST PASSED`.

## Build for Hardware

The hardware flow differs from emulation in three ways:

- **Link against `rp_abstract.xsa`.** `v++ -c` and `v++ -l -t hw` take the abstract shell of the reconfigurable partition. `static.xsa` is rejected with `[v++ 60-1606] ... non-accelerated platform`. The link implements only the RM, so it is much shorter than the static build of Step 1:
  ```bash
  v++ -l -t hw --platform rp_abstract.xsa _x.hw/vadd.xo -o build_dir.hw/krnl_vadd.link.xsa
  ```
- **DFX packaging options.** The package step adds `--package.static_xsa static.xsa` (the static design the partial xclbin loads onto) and `--package.include_dtbo` (the device tree overlay for the RM):
  ```bash
  v++ -p -t hw --package.bma metadata.bma --package.static_xsa static.xsa --package.include_dtbo \
      --package.out_dir package.hw -s -f build_dir.hw/krnl_vadd.link.xsa [libadf.a] -o build_dir.hw/krnl_vadd.xclbin
  ```
- **Do not defer the AI Engine run in the package step.** With `--package.defer_aie_run`, `v++` ignores `--package.static_xsa` and `--package.include_dtbo` (warnings `82-2052` and `82-12498`) and no overlay is created. The hardware package step of the AI Engine example therefore omits that option; the emulation package step keeps it.

Each RM produces a partial `<rm>.xclbin`, a `<rm>.dtbo` overlay and its host application. The `BOOT.bin` of the static design is the same for both RMs.

`make sd_card` assembles `build/<board>/sd_card/` with:

| File | Purpose |
|---|---|
| `BOOT.bin` | Static design and boot components. |
| `krnl_vadd.xclbin`, `krnl_vadd.dtbo`, `simple_vadd` | RM1. |
| AI Engine `.xclbin`, `.dtbo`, host application (and `data/`) | RM2. |
| `run_dfx_swap.sh` | Runs RM1, then swaps in RM2 and runs it. |

## Using the Vitis IDE

You can build the `vadd` RM in the Vitis IDE as well. The steps match the command line above. No platform component is created: every component takes an XSA as input. Replace `<path to>` with the location of the Step 1 files, for example a copy in `build/<board>/vivado/`.

1. **Create the components.** Create the HLS component (`vadd_vadd`) and the application component (`vadd_host`) as usual. For the system project, choose **File > New Component > System Project** and name it. The input XSA decides the target: `hw_emu.xsa` creates a hardware emulation project, `rp_abstract.xsa` creates a hardware project for the RM.

   ![Create System Project](images/step2/create_system_project.png)

2. **Hardware emulation.**
   - The IDE has no option for the BMA. Add it to the `package.cfg` of the system project, which is the same as `--package.bma`:
     ```ini
     [package]
     bma=<path to>/metadata.bma
     ```
   - Build All, then start the emulator from the system project. The IDE copies the application and the xclbin into the EDF image. The run ends with `TEST PASSED`.

   ![Hardware emulation run](images/step2/hw_emu_run.png)

3. **Hardware.** The hardware system project takes `rp_abstract.xsa`. In its `package.cfg`, add the BMA, the static design and the device tree overlay, the same as `--package.bma`, `--package.static_xsa` and `--package.include_dtbo`:

   ```ini
   [package]
   bma=<path to>/metadata.bma
   static_xsa=<path to>/static.xsa
   include_dtbo=true
   ```

   Do not set `defer_aie_run` here. Build All. The package step ends with `Bootimage generated successfully`.

   ![Package configuration for hardware](images/step2/package_cfg_hw.png)

   Without the `static_xsa` and `include_dtbo` lines the package is not a DFX package: `v++` reports `82-12113 Failed to generate BOOT.bin` and creates no overlay.

> **Note:** The IDE names the output `container.xclbin`. The scripts of this tutorial use `krnl_vadd.xclbin`. Rename the file, or use the IDE name when you copy it to the board.

## Run on the Board

1. Copy `BOOT.bin` to the boot partition of the SD card and boot the board with the EDF image from the EDF artifacts.
2. Copy the other files of `build/<board>/sd_card/` to the board, for example into `/home/amd-edf`.
3. Run `./run_dfx_swap.sh`.

The script runs `simple_vadd`, which loads `krnl_vadd.xclbin`. It then runs the AI Engine application, which loads its own xclbin. Loading the second xclbin reconfigures the partition at run time while the static design keeps running. Both applications print `TEST PASSED`.

**How the RM is loaded.** The applications do not call `dfx-mgr` or `fpgautil`. XRT reads the xclbin and asks the Linux FPGA manager to apply the partition's device-tree overlay (`.dtbo`). The stock EDF image already contains the reconfigurable partition node, so you do not write an overlay yourself. At its start, `run_dfx_swap.sh` waits until the zocl DRM device is ready, so that the first load does not fail.

## Next Steps

- [Iteration Guidelines](./Iteration_guideline.md)
- [Frequently Asked Questions](faq.md)

<p class="sphinxhide" align="center"><sub>Copyright © 2020–2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
