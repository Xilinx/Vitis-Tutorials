<table class="sphinxhide" width="100%">
 <tr width="100%">
    <td align="center"><img src="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/xilinx-logo.png" width="30%"/><h1>Versal™ Segmented Configuration Tutorial (VEK385 and VRK160)</h1>
    <a href="https://www.xilinx.com/products/design-tools/vitis.html">See Vitis Development Environment on xilinx.com</br></a>
    </td>
 </tr>
</table>

# Step 1: Build the Boot Metadata Archive and the Extensible Hardware

In this step you build the hardware side of the design for the selected board (`BOARD=vek385` or `BOARD=vrk160`):

- one Boot Metadata Archive (BMA), `metadata.bma`,
- two extensible XSAs, `<board>_hw.xsa` and `<board>_hw_emu.xsa`, each with the BMA embedded.

The XSAs contain the base part of the design (PS, NoC, LPDDR) and the extensible regions (PL and AI Engine) that you fill with your kernels in [Step 2](./step2.md).

Run the step from `ref_files`:

```bash
cd ref_files
make step1 BOARD=<vek385|vrk160>
```

`make step1` runs `make -C step1_hw all`, which executes the three parts described below. The results are in `ref_files/build/<board>/vivado`.

If you prefer to create the design in the Vivado GUI, build the BMA first and follow [Create the Hardware in the Vivado GUI](#create-the-hardware-in-the-vivado-gui) at the end of this step.

## 1. Build the Boot Metadata Archive

The BMA is a zip archive that tells `v++ --package` how to build `BOOT.bin` and the device tree for the board:

| Content | Where it comes from |
|---|---|
| `bma.json`, the device tree sources (board `.dtsi`, the Linux overlay and base `.yaml` files) | `ref_files/boards/<board>/metadata_extracted` in this tutorial ([vek385](./ref_files/boards/vek385/metadata_extracted), [vrk160](./ref_files/boards/vrk160/metadata_extracted)) |
| `boot.bin-extracted/` with `base-design.pdi`, `plmfw.elf`, `bl31.elf`, `u-boot.elf` and the other boot components | the `vek385-versal_2ve_2vm` (VEK385) or `vrk160-versal` (VRK160) folder of the [soc-prebuilt-firmware](https://github.com/Xilinx/soc-prebuilt-firmware) repository, branch `xlnx_rel_v2026.2` |

#### Choose the Boot Components and the Device Tree Files for Your Board

The boot components and the device tree files are specific to the board:

| Board | Folder in `soc-prebuilt-firmware` (branch `xlnx_rel_v2026.2`) | Board DTSI | Linux overlay YAML | Base YAML |
| --- | --- | --- | --- | --- |
| VEK385 (Rev B) | `vek385-versal_2ve_2vm` | `versal2-vek385-revb.dtsi` | `vek385-revb-linux-overlay.yaml` | `versal-2ve-2vm-linux-only-base.yaml` |
| VRK160 | `vrk160-versal` | `versal-vrk160-reva.dtsi` | `vrk160-linux-overlay.yaml` | `versal-linux-only-base.yaml` |

- Use the folder of your board and silicon revision, and do not mix folders: `plmfw.elf`, `base-design.pdi` and the device tree binary in a folder belong together.
- `bma.json` names the board DTSI (`main_board_dtsi`), the two YAML files (`apu_linux_yamls`) and the YAML file that defines the region for the accelerator (`domain_yaml`, `hier_name`). The names in `bma.json` must match the files in `metadata_extracted/`.
- The DTSI and YAML files are the ones that the Xilinx official platforms use for their own BMA. For a board that this tutorial does not cover, copy them from the `Xilinx_Official_Platforms/<platform>` folder of the [Vitis Embedded Platform Source](https://github.com/Xilinx/Vitis_Embedded_Platform_Source) repository, together with the `include/` folder that they refer to, and set the names in `bma.json` accordingly.
- The reserved-memory labels in the overlay YAML must match the device tree that Linux boots with, because the `zocl` node refers to them.
- The repository has folders for other revisions too (`vek385-revA-versal_2ve_2vm`, `vrk160-revb-versal`). This tutorial uses the folders in the table, which match the boards and the Vivado board parts of `board.tcl`.

#### What Is in the BMA and How `v++` Uses It

| Part | What it is | How it is used |
|---|---|---|
| `boot.bin-extracted/` | The contents of a prebuilt EDF `BOOT.bin`, unpacked: `base-design.pdi`, `plmfw.elf`, `bl31.elf`, `u-boot.elf`, `tee-raw.bin`, `cortexa78-linux.dtb` (VEK385), `bootgen.bif` and the other boot components | `v++ --package` builds the `BOOT.bin` from these files with `bootgen`. You do not create them: you take the folder of your board from the prebuilt firmware repository, so they are the same components that the EDF images use. |
| Board DTSI (`versal2-vek385-revb.dtsi`, `versal-vrk160-reva.dtsi`) and the `include/` folder | The base device tree source of the board. `include/` holds the header files that the DTSI includes | `v++ --package` generates the device tree of the design from it. The `zocl` node for XRT is added to this device tree. |
| Base YAML (`versal-*-linux-only-base.yaml`) | Describes the `APU_Linux` domain: the Arm cluster, the CPU mask, the execution level and the OS type | Tells the device tree generation which processor domain runs Linux. |
| Overlay YAML (`*-linux-overlay.yaml`) | The `reserved-memory` regions and the list of regions that belong to the `APU_Linux` domain. On VEK385 these are the PLM and TF-A regions and three CMA pools (`cma_reserved_800000000`, `cma_reserved_50000000000`, `cma_reserved_60000000000`) | Defines the memory that the Linux device tree reserves, including the CMA pools for buffers. This is the file to change if you need other regions or sizes. |
| `bma.json` | Names the files above: the board DTSI (`main_board_dtsi`), the two YAML files (`apu_linux_yamls`), the YAML file that defines the region for the accelerator (`domain_yaml`) and the name of that hierarchy (`hier_name`, `VitisRegion`) | `v++` reads it first to find the other files. |

The DTSI, the YAML files and `bma.json` are not downloaded: they are in `ref_files/boards/<board>/metadata_extracted` ([vek385](./ref_files/boards/vek385/metadata_extracted), [vrk160](./ref_files/boards/vrk160/metadata_extracted)). The tutorial's YAML files are customized for the EDF images:

- **VEK385:** the overlay YAML uses the region labels of the device tree that the EDF image boots with, so the `zocl` node of the device tree overlay in [Step 2](./step2.md) finds them.
- **VRK160:** hardware emulation boots with the `BOOT.bin` that `v++` builds, so the YAML keeps the `zocl_reserved_*` labels.

If you adapt the tutorial to another board, edit the YAML files in your copy of `metadata_extracted`. Do not edit the files inside `boot.bin-extracted`.

#### Create the BMA

`step1_hw/bma_comp.sh` clones the repository and the makefile zips the folder. To use your own boot components instead, pass a local directory: `make step1 EDF_BOOT_COMP=<dir>`.

To create the archive by hand, for example before you use the Vivado GUI, work in an empty directory outside of the tutorial so that the sources stay unchanged. `<tutorial>` is the path of the `03_Versal_Seg_Conf` folder:

```bash
mkdir bma_work && cd bma_work

# 1. The boot components: the prebuilt firmware, release branch of 2026.2
git clone --depth 1 -b xlnx_rel_v2026.2 https://github.com/Xilinx/soc-prebuilt-firmware.git

# 2. The device tree sources, the YAML files and bma.json of the tutorial
cp -r <tutorial>/ref_files/boards/vek385/metadata_extracted metadata_extracted      # boards/vrk160 for the VRK160

# 3. The boot components go into boot.bin-extracted
cp -r soc-prebuilt-firmware/vek385-versal_2ve_2vm metadata_extracted/boot.bin-extracted   # vrk160-versal for the VRK160

# 4. Zip the content of the folder, not the folder itself
cd metadata_extracted && zip -qr ../metadata.bma . && cd ..
unzip -l metadata.bma
```

`unzip -l` must list `bma.json`, the two YAML files, the DTSI, `include/` and `boot.bin-extracted/` at the top level of the archive. If they are inside a folder, `v++` cannot find `bma.json`.

The same archive is used for hardware and for hardware emulation. In hardware emulation, QEMU runs the platform loader (`plmfw.elf`) from the `BOOT.bin` that `v++` builds from this archive, so no separate loader is needed.

> **Note:** The reserved-memory regions in the Linux overlay yaml must have the same labels as the device tree that Linux boots with. The `zocl` node in the device tree overlay of [Step 2](./step2.md) refers to them. If a label is missing, `fpgautil` reports `Failed to apply Overlay` on the target. For VEK385, Linux boots with the device tree of the EDF image, so the yaml uses its labels (`cma_reserved_800000000`, `cma_reserved_50000000000`, `cma_reserved_60000000000`). For VRK160, hardware emulation boots with the `BOOT.bin` that `v++` builds (see [Step 2](./step2.md)), so the yaml keeps the `zocl_reserved_*` labels.

## 2. Create the Extensible Hardware Design

[`step1_hw/hw.tcl`](./ref_files/step1_hw/hw.tcl) is run by Vivado in batch mode, once per target (`hw` and `hw_emu`). The board specific parts are in `boards/<board>/board.tcl`, which `hw.tcl` sources. It performs these steps:

1. Creates a project for the board part from the board files shipped with Vivado: `xilinx.com:vek385_1:part0` (VEK385 Rev B) or `xilinx.com:vrk160:*` (VRK160).
2. Creates a block design and instantiates an example design in it (`board_create_bd`). For VEK385 this is the **Versal Embedded Extensible Platform** (`xilinx.com:design:base_ext_platform`):

   ```tcl
   instantiate_example_design -template xilinx.com:design:base_ext_platform:* -design $bd_name -options { Include_AIE.VALUE true }
   ```

   The example design includes the AI Engine by default and uses **segmented configuration** on the `Master_NoC`. For VRK160, `board.tcl` first enables the early-access device (`enable_beta_device`), instantiates the `xilinx.com:design:edf_base` example design and then sources [`bd_update.tcl`](./ref_files/boards/vrk160/bd_update.tcl), which adds the AI Engine, the NoC connections and the extensible platform properties. The PS and the PS-to-NoC LPDDR path are configured to the settings that the EDF images expect. The example design is delivered with Vivado (`XilinxCEDStore`), so you do not need to download it from the Vivado Store.

   ![Application development](images/ced_structure.svg)

3. Validates and generates the block design, and imports the BMA into the project (`import_files -norecurse`), so that it is embedded in the XSA.
4. Exports the platform.

The platform properties that the example design sets, and that `v++` uses when it links kernels, are:

| Property | Setting |
|---|---|
| NoC AXI slave ports (`NoC_C0_C1`, `NoC_C2_C3`) | `S00_AXI` to `S29_AXI` enabled, SP tag `LPDDR01` and `LPDDR23` |
| Control AXI master ports (`ctrl_smc`) | `M01_AXI` to `M15_AXI`, used to control PL kernels |
| Clocks | `clk_wizard_0` provides `clk_out1_o1` (625 MHz), `clk_out1_o2` (312.5 MHz, the default clock for kernels that do not request a clock), `clk_out1_o3` (156.25 MHz), `clk_out1_o4` (78.125 MHz) and `clk_out2` (100 MHz) |
| Interrupts | `axi_intc_0/intr` is enabled |

You can inspect the generated design by opening `build/<board>/vivado/hw/project_1/project_1.xpr` in the Vivado GUI. For platform clocks see [Platform Clock Setting in UG1393](https://docs.amd.com/r/en-US/ug1393-vitis-application-acceleration/Platform-Clock-Setting).

## 3. Export the XSAs

The two XSAs are exported differently:

| XSA | Export | Why |
|---|---|---|
| `<board>_hw_emu.xsa` | `write_hw_platform -hw_emu` after the simulation scripts are generated and the simulation is compiled and elaborated | hardware emulation needs the simulation models |
| `<board>_hw.xsa` | `write_hw_platform -hw` with the platform state `pre_synth` (VEK385 also uses the golden NoC solution `vek385_revb_*.ncr`) | the design is implemented later, when `v++` links the kernels, so it is exported pre-synthesis (this is not a DFX platform) |

When Step 1 finishes you have:

```
build/<board>/vivado/
  metadata.bma            boot metadata archive (hardware and hardware emulation)
  <board>_hw.xsa
  <board>_hw_emu.xsa
```

> **Note:** A hardware XSA cannot be used for a hardware emulation build. `v++` stops with `[v++ 60-2453] This platform does not support the 'hw_emu' target`. Step 2 selects the XSA that matches the target.

## Create the Hardware in the Vivado GUI

The scripts above are the tested path. You can also create the same design in the Vivado GUI. The BMA cannot be added from a wizard page, so you build it first and import it from the Tcl console.

1. Build the BMA first, as described in [Create the BMA](#create-the-bma). Either run `make -C step1_hw bma BOARD=<vek385|vrk160> ROOT_DIR=$PWD` from `ref_files`, which creates `build/<board>/vivado/metadata.bma`, or create it by hand.
2. Start Vivado and select **File > Project > Open Example**. Select the **Versal Embedded Extensible Platform** template:

   ![Select the Versal Embedded Extensible Platform template](images/step1/open_example.png)

   Select your board in the wizard and finish it. The template always includes the AI Engine, so there is no option for it.
3. Open the **Platform Setup** tab of the block design and check the interfaces that the platform offers to `v++`. The **AXI Port** page lists the NoC slave ports that kernels use to reach the LPDDR memory:

   ![AXI Port page of Platform Setup](images/step1/platform_axi_port.png)

   The **Clock Source** page lists the clocks of the Clocking Wizard. `clk_out1_o2` is the default clock:

   ![Clock Source page of Platform Setup](images/step1/platform_clock.png)

   The **Software Interrupt** page lists the interrupt input of the AXI interrupt controller:

   ![Software Interrupt page of Platform Setup](images/step1/platform_interrupt.png)

4. Click **Generate Block Design** in the Flow Navigator.
5. Import the BMA in the Tcl console. This is the `import_files` command of `hw.tcl`:

   ```tcl
   import_files -norecurse -force <path to>/metadata.bma
   ```

   The archive appears in the **Sources** window as **Vitis Platform Boot Metadata Archive**:

   ![The imported BMA in the Sources window](images/step1/import_bma.png)

6. Click **Export Platform**. Export the design for hardware to get `<board>_hw.xsa`, and for hardware emulation to get `<board>_hw_emu.xsa`, as described in [Export the XSAs](#3-export-the-xsas). The XSA contains the imported BMA, so [Step 2](./step2.md) uses it in the same way.

The extensible hardware is finished. Continue with [Step 2: Build and Run the Application](./step2.md).

<p class="sphinxhide" align="center"><sub>Copyright © 2020–2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
