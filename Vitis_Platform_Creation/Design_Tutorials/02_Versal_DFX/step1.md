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

# Step 1: Build the Boot Metadata Archive and the Hardware Designs

In this step you build everything the later steps consume:

- the Boot Metadata Archive (`metadata.bma`),
- the static and reconfigurable-partition (RP) XSAs (`static.xsa`, `rp.xsa`, `rp_abstract.xsa`), and
- the hardware emulation XSA (`hw_emu.xsa`).

The major difference between a Vitis DFX platform and a flat Vitis platform is the Vivado design. It must define a Block Design Container (BDC) for the reconfigurable partition. The BDC is the dynamic region, or Reconfigurable Partition (RP), and in this tutorial it is called `VitisRegion`. The tutorial uses the AMD Versal™ DFX Extensible Embedded Platform example design, which you can extend later for more complex requirements.

Versal devices support partial reconfiguration for almost all component types. Refer to the *Vivado Design Suite User Guide: Dynamic Function eXchange* [(UG909)](https://docs.amd.com/r/en-US/ug909-vivado-partial-reconfiguration/Design-Elements-Inside-Reconfigurable-Modules) for the supported element types. These are the common practices for partitioning the IPs of a Vitis platform design:

| IP Type | Static Region | Dynamic Region |
| :-- | :-- | :-- |
| CIPS | Y | |
| AI Engine | | Y |
| Memory | Memory controller | Export platform interfaces |
| Clock | Y | Y |
| Reset | Y | Y |
| Interrupt | Interrupt controller | Export platform interfaces |
| AXI master for IP control | | Export platform interfaces |
| Decoupling for DFX | DFX Decoupler | Register slices when required |

- **Control, Interface & Processing System (CIPS)** must stay in the static region. The hard blocks in CIPS cannot be reconfigured.
- **AI Engine** must stay in the dynamic region, because `v++` links the acceleration kernels to it during application development.
- **Memory controllers** that the Arm processors and the acceleration kernels share belong in the static region.
- The static and the dynamic region can have their own **clock** and **reset** logic. The dynamic region signals can be independent or derived from the static region.
- The **interrupt controller** belongs in the static region, so that its driver is not reloaded after a DFX configuration. The interrupt signals and the platform AXI interfaces are exported from the BDC.
- **Decoupling** logic is required on the boundary between the two regions, to help with timing closure and to prevent metastability. XRT turns on the DFX Decoupler isolation before a reconfiguration and turns it off afterwards.

## Fast Track: Makefile Flow

The scripts of the tutorial run every step on this page. For both boards, run from `ref_files`:

```bash
cd ref_files
make step1 BOARD=vck190      # or BOARD=vek280
```

The outputs are written to `ref_files/build/<board>/vivado/`. `make clean` removes them.

This page walks through the VCK190 design in the Vivado GUI. The VEK280 is built with the makefile flow only. The two flows produce the same files.

## Flow of This Step

| # | What you do | Result |
|---|---|---|
| [1](#1-build-the-boot-metadata-archive-bma) | Build the boot metadata archive | `metadata.bma` |
| [2](#2-create-the-dfx-design-in-the-vivado-gui-vck190) | Create the DFX design from the example design | Block designs `versal_dfx_platform` and `VitisRegion` |
| [3](#3-import-the-bma-into-the-dfx-project) | Import the BMA into the project | `metadata.bma` is part of the project |
| [4](#4-implement-and-export-the-dfx-xsas) | Implement the design and export the XSAs | `static.xsa`, `rp.xsa`, `rp_abstract.xsa` |
| [5](#5-create-and-export-the-hardware-emulation-xsa) | Create the emulation design, import the BMA again and export the XSA | `hw_emu.xsa` |
| [6](#6-validate-the-output-of-step-1) | Check that every XSA carries the BMA | |

The BMA has to be in the project **before** you export an XSA, and the emulation design is a separate Vivado project, so it needs its own import.

## Board Selection

`BOARD` selects the folder [`ref_files/boards/<board>`](./ref_files/boards). It holds everything that differs between the boards:

| File | Content |
|---|---|
| `board.mk` | Board name, the prebuilt-firmware folder (`vck190-versal` or `vek280-versal`) and the AI Engine example used in Step 2. |
| `board.tcl` | The device part, the board part filter and the options of the Vivado Versal DFX example design (clocks, AI Engine, DDR/LPDDR, interrupts). |
| `metadata_extracted/` | Board metadata that goes into the boot metadata archive. |

Everything else in the flow is common to both boards.


## 1. Build the Boot Metadata Archive (BMA)

The EDF flow does not build boot components from a Linux project. Instead, the boot components and the board metadata are collected in one archive, `metadata.bma`, that travels inside the XSA. `v++ --package` later reads it to build `BOOT.bin` and the device tree for your design.

The BMA is handled in four stages, and the tutorial makefiles run all of them for you:

| Stage | What happens | Where |
|---|---|---|
| 1. Build | The prebuilt boot components and the board metadata are zipped into `metadata.bma`. | `make bma`, see [Create the BMA](#create-the-bma) |
| 2. Import | The Vivado scripts import the archive into the project with `import_files`. | `static.tcl`, `hw_emu.tcl` |
| 3. Embed | `write_hw_platform` stores the archive unchanged at the root of every XSA. | [How the BMA Ends Up Inside the XSAs](#how-the-bma-ends-up-inside-the-xsas) |
| 4. Use | `v++ --package --package.bma` builds `BOOT.bin` and the device tree from it. | [Step 2](./step2.md) |

#### Choose the Boot Components and the Device Tree Files for Your Board

The archive has two halves, and the board selects both:

| Board | Folder in `soc-prebuilt-firmware` (branch `xlnx_rel_v2026.2`) | Board DTSI | Linux overlay YAML | Base YAML |
| --- | --- | --- | --- | --- |
| VCK190 | `vck190-versal` | `versal-vck190-rev1.1-x-ebm-01-reva.dtsi` | `vck190-linux-overlay.yaml` | `versal-linux-only-base.yaml` |
| VEK280 | `vek280-versal` | `versal-vek280-revb.dtsi` | `vek280-linux-overlay.yaml` | `versal-linux-only-base.yaml` |

- **Boot components** (`boot.bin-extracted/`): `base-design.pdi`, `plmfw.elf`, `psmfw.elf`, `bl31.elf`, `u-boot.elf`, `bootgen.bif` and the device tree binary. They come from the folder of your board in the [soc-prebuilt-firmware](https://github.com/Xilinx/soc-prebuilt-firmware) repository.
- **Device tree files** (`bma.json`, the board DTSI, the YAML files and `include/`): they are in `ref_files/boards/<board>/metadata_extracted` of this tutorial.

- Use the folder of your board and silicon revision, and do not mix folders: `plmfw.elf`, `base-design.pdi` and the device tree binary in a folder belong together.
- `bma.json` names the board DTSI (`main_board_dtsi`), the two YAML files (`apu_linux_yamls`) and the YAML file that defines the region for the accelerator (`domain_yaml`, `hier_name`). The names in `bma.json` must match the files in `metadata_extracted/`.
- The board DTSI and the base YAML belong to the board, not to the flow. The files in `ref_files/boards/<board>/metadata_extracted` are the ones of the official platforms in the [Vitis Embedded Platform Source](https://github.com/Xilinx/Vitis_Embedded_Platform_Source) repository (`Xilinx_Official_Platforms/vck190_base_dfx` for the VCK190 and `vek280_base` for the VEK280, folder `hw/metadata_extracted`), and the Flat platforms use the same board DTSI and base YAML. Only the overlay YAML can differ between flows: for the VCK190 DFX flow it reserves one 8 GB `zocl` region.
- For a board that this tutorial does not cover, copy the DTSI, YAML files and `include/` from the `metadata_extracted` folder of the matching platform in that repository and set the names in `bma.json` accordingly.
- The reserved-memory labels in the overlay YAML must match the device tree that Linux boots with, because the `zocl` node refers to them.

#### Create the BMA

`make bma` builds the archive in three actions:

1. `bma_comp.sh` clones the prebuilt boot components from `https://github.com/Xilinx/soc-prebuilt-firmware.git` (branch `xlnx_rel_v2026.2`). To use another location or release, set `EDF_BOOT_COMP`, for example `make step1 BOARD=vck190 EDF_BOOT_COMP=<path or URL>`.
2. The `<board>-versal` folder of that repository (see the table) is copied into `metadata_extracted/boot.bin-extracted`.
3. `metadata_extracted/` is zipped to `metadata.bma`.

#### What Is in the BMA and How `v++` Uses It

| Part | What it is | How it is used |
|---|---|---|
| `boot.bin-extracted/` | The contents of a prebuilt EDF `BOOT.bin`, unpacked: `base-design.pdi`, `plmfw.elf`, `psmfw.elf`, `bl31.elf`, `u-boot.elf`, `bootgen.bif`, the device tree binary and the other boot components | `v++ --package` builds the `BOOT.bin` from these files with `bootgen`. You do not create them: you take the folder of your board from the prebuilt firmware repository, so they are the same components that the EDF images use. |
| Board DTSI (`versal-vck190-rev1.1-x-ebm-01-reva.dtsi`, `versal-vek280-revb.dtsi`) and the `include/` folder | The base device tree source of the board. `include/` holds the header files that the DTSI includes | `v++ --package` generates the device tree of the design from it. The `zocl` node for XRT is added to this device tree. |
| Base YAML (`versal-linux-only-base.yaml`) | Describes the `APU_Linux` domain: the Arm cluster, the CPU mask, the execution level and the OS type | Tells the device tree generation which processor domain runs Linux. |
| Overlay YAML (`vck190-linux-overlay.yaml`, `vek280-linux-overlay.yaml`) | The `reserved-memory` regions and the list of regions that belong to the `APU_Linux` domain | Defines the memory that the Linux device tree reserves. This is the file to change if you need other regions or sizes. |
| `bma.json` | Names the files above: the board DTSI (`main_board_dtsi`), the two YAML files (`apu_linux_yamls`), the YAML file that defines the region for the accelerator (`domain_yaml`) and the name of that hierarchy (`hier_name`, `VitisRegion`) | `v++` reads it first to find the other files. |

The DTSI, the YAML files and `bma.json` are not downloaded: they are in `ref_files/boards/<board>/metadata_extracted`. The overlay YAML of this tutorial is customized for DFX: it keeps the 2 GB CMA pool for Linux (`cma_reserved@800000000`) and reserves the `zocl` memory for the accelerators: one 8 GB region (`zocl_reserved@50000000000`) on the VCK190 and two 4 GB regions (`zocl_reserved@50000000000` and `zocl_reserved@60000000000`) on the VEK280. If you adapt the tutorial to another board, edit the YAML files in your copy of `metadata_extracted`. Do not edit the files inside `boot.bin-extracted`.

The same archive is used for hardware and for hardware emulation, and it goes into all four XSAs.

To create the archive by hand, work in an empty directory outside of the tutorial so that the sources stay unchanged. `<tutorial>` is the path of the `02_Versal_DFX` folder:

```bash
mkdir bma_work && cd bma_work

# 1. The boot components: the prebuilt firmware, release branch of 2026.2
git clone --depth 1 -b xlnx_rel_v2026.2 https://github.com/Xilinx/soc-prebuilt-firmware.git

# 2. The device tree sources, the YAML files and bma.json of the tutorial
cp -r <tutorial>/ref_files/boards/vck190/metadata_extracted metadata_extracted      # boards/vek280 for the VEK280

# 3. The boot components go into boot.bin-extracted
cp -r soc-prebuilt-firmware/vck190-versal metadata_extracted/boot.bin-extracted     # vek280-versal for the VEK280

# 4. Zip the content of the folder, not the folder itself
cd metadata_extracted && zip -qr ../metadata.bma . && cd ..
unzip -l metadata.bma
```

`unzip -l` must list `bma.json`, the two YAML files, the DTSI, `include/` and `boot.bin-extracted/` at the top level of the archive. If they are inside a folder, `v++` cannot find `bma.json`.

#### How the BMA Ends Up Inside the XSAs

You do not add the BMA to an XSA yourself. Vivado does it when it writes the XSA:

1. The Vivado scripts import the archive into the project before the XSAs are written: `import_files -norecurse ../metadata.bma` in [`static.tcl`](./ref_files/step1_hw/static.tcl) (before the `write_hw_platform` calls) and in [`hw_emu.tcl`](./ref_files/step1_hw/hw_emu.tcl). The two scripts use two separate Vivado projects, so each one imports the archive.
2. `write_hw_platform` packs the imported archive into the XSA. It is stored unchanged at the root of the XSA as `metadata.bma`. This applies to all four XSAs of this tutorial: `static.xsa`, `rp.xsa`, `rp_abstract.xsa` and `hw_emu.xsa`. The hardware emulation XSA also keeps the project copy under `prj/`.

To check that the archive made it into an XSA:

```bash
unzip -l static.xsa | grep -i bma
```

The output lists `metadata.bma` at the root of the XSA. If nothing is listed, the BMA was not imported before the export: import it and export again. If you create the Vivado project by hand, add `metadata.bma` as a source (**Add Sources**, or `import_files -norecurse ./metadata.bma`) before you export the XSAs.

Step 2 passes the BMA from the XSA to `v++ --package` (`--package.bma`), so that the boot components and the device-tree metadata you prepared here are the ones used for `BOOT.bin`. This is why the XSAs carry their own boot data and no separate boot step is needed.


## 2. Create the DFX Design in the Vivado GUI (VCK190)

### Create the Project

1. Create a workspace and launch Vivado:

   ```bash
   mkdir WorkSpace
   cd WorkSpace
   source <Vitis_Install_Directory>/settings64.sh
   vivado
   ```

2. Select **File -> Project -> Open Example...** and click **Next**.
3. In **Select Project Template**, select **Versal DFX Extensible Embedded Platform**. If the template is not listed, click the **Refresh** button below the list to download the latest example designs. The description confirms that the platform supports Dynamic Function eXchange for the VCK190 board. Click **Next**.

   ![Select the Versal DFX Extensible Embedded Platform template](images/step1/vivado_dfx_template.png)

4. Enter the **project name** and **project location**, keep **Create project subdirectory** checked, and click **Next**.
5. Select the board in the **Default Part** page. In this example it is **Versal VCK190 Evaluation Platform**. Click **Next**.
6. Review the design options of the example design, shown in the following figure. You can enable more clocks, change the output frequencies, and define the default clock for the dynamic region; you can choose the number of interrupts (63 interrupts use two AXI interrupt controllers in cascade mode); and by default the design uses the on-board DDR4, and you can also enable the on-board LPDDR4. Keep the defaults for this tutorial.

   ![Design options of the Versal DFX Extensible Embedded Platform](./images/step1/vivado_ced_config.svg)

7. Click **Next**, review the project summary and click **Finish**. After a while Vivado shows the generated design.

At this stage the example design has already created two block designs:

- `versal_dfx_platform`, the static region. It has the CIPS, the NoC and memory controllers, the DFX Decoupler, the interrupt controller and the supporting logic. The `VitisRegion` cell is the reconfigurable partition.
- `VitisRegion`, the dynamic region. It has the AI Engine, the NoC instances that expose the memory interfaces, the control interconnect for the kernels, the clock wizard for the kernel clocks and the interrupt concat. `v++` adds the kernels here.

The generated static design looks like this:

![Block design of the static region](images/step1/vivado_versal_dfx_diagram.PNG)

The dynamic region, `VitisRegion`:

![Block design of VitisRegion](images/step1/vivado_dynamic_region_diagram.PNG)

The board presets, the block generation and the address apertures are already set. The sections [Design Details](#design-details-create-the-extensible-dfx-design-from-scratch) and [DFX Platform Design Submodule Explanation](#dfx-platform-design-submodule-explanation) describe each part.

### Select the Default Clock

`v++` needs exactly one default clock in the platform: kernels that do not name a clock are connected to it. Set it in the block design of the dynamic region:

1. In the **Sources** window, double-click `VitisRegion` to open its block design (the tab next to `versal_dfx_platform`).
2. Open the **Platform Setup** tab and select **Clock Source**.
3. For every output of `clk_wizard_0` that kernels may use, make sure **Enabled** is checked. Select **Is Default** for exactly one of them. The **ID** column is assigned by Vivado.
4. Check that AXI Port, Software Interrupt and Platform Name show a green check mark too, and that the page ends with `Info: No problems with Clock Source interfaces.` If **Is Default** is not selected for any clock, Vivado reports `Error: There must be a default clock.`

![Platform Setup of VitisRegion: Clock Source](images/step1/vitis_region_platform_setup.png)

In this screenshot `clk_out1_o3` (156.25 MHz) is the default clock. The scripted design of the makefile flow selects `clk_out1_o2` (312.5 MHz). Applications in this tutorial do not depend on the choice, because Step 2 does not set a kernel clock.

## 3. Import the BMA into the DFX Project

Import the archive from [step 1](#1-build-the-boot-metadata-archive-bma) before you export any XSA, so that every XSA carries it. In the **Tcl Console** of Vivado enter:

```tcl
import_files -norecurse <path to>/metadata.bma
```

You can also use **Add Sources -> Add or create design sources**, add `metadata.bma` (set the file filter to **All Files**) and enable **Copy sources into project**. Afterwards the **Sources** window lists the archive under **Vitis Platform Boot Metadata Archive**.

![The imported BMA in the Sources window](images/step1/import_bma.png)

If you change the hardware design and export again, make sure `metadata.bma` is still in the project before you export.

## 4. Implement and Export the DFX XSAs

The commands below follow [`static.tcl`](./ref_files/step1_hw/static.tcl). Run them in the Tcl Console, or use the GUI buttons where noted.

> **Important:** Run the steps in order. Do not write any XSA before the PR configuration exists (step 3) and the design is implemented (step 4). Without a PR configuration, `write_hw_platform -rp` fails with `No PR Configurations present for the project`. A static XSA written before implementation is incomplete (`Could not find the file: VitisRegion_inst_0.hwh`), so write it again after step 4.

1. Add the timing script that the platform needs during `opt_design`. `<tutorial>` is the path of this tutorial:

   ```tcl
   import_files -fileset utils_1 -norecurse <tutorial>/ref_files/step1_hw/data/timing.tcl
   set_property platform.run.steps.opt_design.tcl.pre [get_files timing.tcl] [current_project]
   ```

2. Validate the design, generate its output products and mark the platform as implemented:

   ```tcl
   validate_bd_design
   save_bd_design
   generate_target all [get_files versal_dfx_platform.bd]
   set_property platform.platform_state "impl" [current_project]
   ```

   > **Note:** `static.tcl` also re-applies the apertures of `VitisRegion` to the `VitisRegion` cell of the top design (`assign_bdc_apertures`), because the script creates the design in batch mode. If validation reports missing apertures in the GUI, set them as described in [Memory Access](#memory-access).

3. Create the PR configuration with `VitisRegion` as the reconfigurable partition:

   ```tcl
   create_pr_configuration -name config_1 -partitions [list versal_dfx_platform_i/VitisRegion:VitisRegion_inst_0]
   set_property PR_CONFIGURATION config_1 [get_runs impl_1]
   ```

4. Run implementation. Click **Generate Device Image** in the **Flow Navigator** and wait until it completes, then click **Open Implemented Design**. This is the longest step of the tutorial.
5. Write the XSAs for the static region and for the dynamic region:

   ```tcl
   write_hw_platform -force -fixed -static -file static.xsa
   write_hw_platform -force -rp versal_dfx_platform_i/VitisRegion rp.xsa
   write_abstract_shell -cell versal_dfx_platform_i/VitisRegion -force abstract_shell.dcp
   set_param platform.enablePRShellCheckpoint 1
   write_hw_platform -force -rp versal_dfx_platform_i/VitisRegion rp_abstract.xsa
   ```

   The static region is exported as a fixed XSA and the dynamic region as an extensible XSA, because the `v++` linker is supposed to update only the hardware of the dynamic region. All three XSAs contain the BMA from the previous step.

> **Note:** `static.tcl` uses the design name `vitis_design`; the Open Example flow names the block design `versal_dfx_platform`. Use the name that your **Sources** window shows in the commands.

## 5. Create and Export the Hardware Emulation XSA

The hardware emulation design is a separate Vivado project that is not taken through implementation. The tutorial creates it from the **Versal Embedded Extensible Platform** example design (not the DFX one) for the same VCK190 board:

1. Select **File -> Project -> Open Example...**, select the **Versal Embedded Extensible Platform** template, and finish the project as in [Create the Project](#create-the-project) with the VCK190 board.
2. Select the transaction-level simulation model, and import the BMA into this project too. Run in the Tcl Console, with `<tutorial>` as above:

   ```tcl
   set_property PREFERRED_SIM_MODEL "tlm" [current_project]
   import_files -norecurse <path to>/metadata.bma
   source <tutorial>/ref_files/step1_hw/data/questa_sim.tcl
   ```

   Vitis emulation requires the blocks with several simulation models (CIPS, NoC and AI Engine) to use the SystemC TLM model, which is their default. You can check it in the **Block Properties** of the CIPS instance: `ALLOWED_SIM_MODELS` is `tlm,rtl` and `SELECTED_SIM_MODEL` is `tlm`.

3. Generate the output products and the simulation scripts, then write the XSA:

   ```tcl
   generate_target all [get_files *.bd]
   launch_simulation -scripts_only
   launch_simulation -step compile
   launch_simulation -step elaborate
   write_hw_platform -hw_emu -force -file hw_emu.xsa
   ```

## 6. Validate the Output of Step 1

All four XSAs must contain the BMA. Check each one:

```bash
for x in static rp rp_abstract hw_emu; do echo -n "$x.xsa: "; unzip -l $x.xsa | grep -c metadata.bma; done
```

Every XSA must list `metadata.bma` at the root (`hw_emu.xsa` also lists the project copy). If one does not, the BMA was not imported into that project before the export: import it and export again.

You have completed the hardware flow. Next go to [Step 2](./step2.md) to build and run the reconfigurable modules.

## What the Scripts Do and Where Each XSA Is Used

Vivado runs two independent flows, in parallel:

| Script | Design | Output |
|---|---|---|
| [`static.tcl`](./ref_files/step1_hw/static.tcl) | Versal DFX example design, taken through synthesis and implementation to the device image. | `static.xsa`, `rp.xsa`, `rp_abstract.xsa` |
| [`hw_emu.tcl`](./ref_files/step1_hw/hw_emu.tcl) | Extensible example design for simulation. | `hw_emu.xsa` |

The static flow does the following:

1. Creates the block design from the `xilinx.com:design:versal_dfx_platform` example design with the options in `board.tcl`.
2. Re-applies the apertures of the reconfigurable partition (`VitisRegion`) to the partition cell in the top design.
3. Imports the BMA and the timing script.
4. Creates the PR configuration with `VitisRegion` as the reconfigurable partition and runs synthesis and implementation.
5. Writes the XSAs: `write_hw_platform -fixed -static` for `static.xsa`, `-rp` for `rp.xsa`, and `write_abstract_shell` followed by `-rp` for `rp_abstract.xsa`.

The static flow takes the longest; allow about 40 minutes.

| XSA | Used for |
|---|---|
| `hw_emu.xsa` | Compile and link in hardware emulation (Step 2). |
| `rp_abstract.xsa` | Compile and link for hardware (Step 2). `static.xsa` cannot be used here, because v++ rejects it as a non-accelerated platform. |
| `static.xsa` | The static design the partial xclbin loads onto; passed to the package step with `--package.static_xsa`. |
| `rp.xsa` | Reconfigurable partition description (not used by the applications). |


## Design Details: Create the Extensible DFX Design from Scratch

`static.tcl` generates the block design from the `versal_dfx_platform` example design. This section lists what that design contains, so that you can build the same design by hand or adapt it to another board. The names and values below are taken from the block designs the script generates for VCK190 (`vitis_design.bd` and `VitisRegion.bd`).

The design consists of two block designs:

| Block design | Region | Content |
|---|---|---|
| `vitis_design` (top) | Static | CIPS, the PS NoC, the DDR and LPDDR memory controllers, the DFX Decoupler, the interrupt controller, the control interconnect and the clock for the static side. It contains one hierarchical block cell, `VitisRegion`, which is the reconfigurable partition. |
| `VitisRegion` | Reconfigurable partition (RP) | The AI Engine, the NoC instances that expose the memory interfaces, the control interconnect for the kernels, the clock wizard for the kernel clocks and the interrupt concat. `v++` adds the kernels here. |

You create the RP block design first, make it a block design container (BDC) cell in the top design, and then connect the cell to the static design. Everything that `v++` uses must be marked with a platform property (`PFM.*`, see [Mark the Interfaces for v++](#mark-the-interfaces-for-v)).

### Clocks and Resets

1. **Static clock.** In the static design, take `CIPS_0/pl0_ref_clk` into a Clocking Wizard (`clk_wizard_1`, no input buffer, reset active low, one output `clk_out1` at 100 MHz driven by `BUFG`, locked output enabled). Use this clock for the control path: `CIPS_0/m_axi_fpd_aclk`, the control interconnect, the interrupt controller and the DFX Decoupler. Create a Processor System Reset (`IsoReset`) from this clock, `locked` and `CIPS_0/pl0_resetn`. Its `peripheral_aresetn` is the reset of the control path.
2. **Clock into the RP.** The clock and the reset do not cross the partition boundary directly. The DFX Decoupler passes them: the static clock enters the decoupler as a clock interface and leaves it as `rp_intf_3_CLK`, which drives `VitisRegion/ExtClk`. The reset does the same through `rp_intf_4_RST` and `VitisRegion/ExtReset`. `ExtClk` carries `ASSOCIATED_BUSIF = PL_CTRL_S_AXI` and a 100 MHz frequency.
3. **Kernel clocks.** Inside the RP, `ExtClk` is the input of a second Clocking Wizard (`clk_wizard_0`). The scripted design requests `clk_out1` at 625 MHz and `clk_out2` at 100 MHz on VCK190 (`Clock_Options` in `board.tcl`). The `clk_out1` output is split into `clk_out1_o1` ... `clk_out1_o4` (625, 312.5, 156.25 and 78.125 MHz), and `PFM.CLOCK` lists these four outputs and `clk_out2` as the clocks `v++` can use. The scripted design marks `clk_out1_o2` (312.5 MHz) as the default clock. For each output that `v++` may use, add a Processor System Reset (`proc_sys_reset_0` ... `proc_sys_reset_4`) with the output as `slowest_sync_clk`, `clk_wizard_0/locked` as `dcm_locked` and `ExtReset` as `ext_reset_in`.
4. **Declare the clocks** with `PFM.CLOCK` on `clk_wizard_0`, see below. One clock must be marked as the default.

The Clocking Wizard in the static region is required: the device tree generator uses it to describe the clock topology of the design.

### Control Path and DFX Decoupler

The control path runs from the PS through the static region into the RP:

1. `CIPS_0/M_AXI_FPD` goes to a SmartConnect (`icn_ctrl_0`, 1 slave, 3 masters, 1 clock).
2. `M00_AXI` goes to the slave AXI interface (`s_intf_0`) of the **DFX Decoupler** (`dfx_decoupler`). On the RP side, `rp_intf_0` goes to the RP port `VitisRegion/PL_CTRL_S_AXI` (AXI4 slave, 44-bit address, 32-bit data, 16-bit ID).
3. `M01_AXI` goes to the interrupt controller (`axi_intc_0/s_axi`).
4. `M02_AXI` goes to `dfx_decoupler/s_axi_reg`, the AXI4-Lite control interface of the decoupler. XRT uses it to decouple the partition before the reconfiguration and to couple it again afterwards.

Settings of the DFX Decoupler: `HAS_AXI_LITE = 1`, `HAS_SIGNAL_CONTROL = 0`, `HAS_SIGNAL_STATUS = 0`. Define one interface for each connection that crosses the boundary. On VCK190 these are the AXI4 memory-mapped slave (`intf_0`), the interrupt (`intf_1`), the clock (`intf_3`) and the reset (`intf_4`); the interface names skip `intf_2`, and the interface IDs are 0 to 3. Clock the decoupler (`aclk`, `intf_0_aclk`) from the static clock and reset it with `CtrlReset_peripheral_aresetn`.

Inside the RP, `PL_CTRL_S_AXI` goes through a register slice (`IsoRegDynamic`, AXI4, 44-bit address, 32-bit data) so that the path across the boundary is short. The register slice feeds `icn_ctrl_1`, which feeds `icn_ctrl_2` and `icn_ctrl_3`. These SmartConnects have free master ports that `v++` connects the kernel control interfaces to.

Set the aperture on `PL_CTRL_S_AXI` at the boundary so that Vivado can lock the address assignment of the partition.

### Interrupts

1. In the RP, add a Concat (`xlconcat_1`) with **32 ports** (the VCK190 option `IRQS.VALUE 32` in `board.tcl`) and connect its output to an output port, `Interrupt` (32 bits wide, level high).
2. Mark the inputs with `PFM.IRQ` (`In0` ... `In31`, ids 0 to 31), so that `v++` can connect kernel interrupts to them.
3. Put the output through the decoupler: `VitisRegion/Interrupt` goes to `dfx_decoupler/rp_intf_1_INTERRUPT`, and `dfx_decoupler/s_intf_1_INTERRUPT` goes to `axi_intc_0/intr`.
4. In the static region, `axi_intc_0` has `C_IRQ_CONNECTION = 1` (single output) and `C_ASYNC_INTR = 0xFFFFFFFF`. Its `irq` output goes to `CIPS_0/pl_ps_irq0`.

### Memory Access

Kernels reach the DDR and LPDDR through the NoC; the kernels in the RP never connect to a memory controller directly.

1. **Static side.** Two NoC instances own the memory controllers: `default_mem` (DDR4, `ddr4_dimm1`) and `additional_mem` (LPDDR4, channels 0 and 1 of the board). A third NoC, `ps_noc`, connects the PS (`FPD_CCI_NOC_0` ... `FPD_CCI_NOC_3`, `FPD_AXI_NOC_0/1`, `LPD_AXI_NOC_0`, `PMC_NOC_AXI_0`) to the memory NoCs over INI links. Slave INI ports `S04_INI` to `S07_INI` of `default_mem` and of `additional_mem` are left for the RP.
2. **RP side.** Add two NoC instances, `DDRNoC` and `LPDDRNoC`: four slave AXI interfaces, no AXI master interfaces, four NoC master (INI) interfaces and one clock (`ExtClk`). Their INI outputs leave the RP as the ports `DDR_0` ... `DDR_3` and `LPDDR_0` ... `LPDDR_3`. In the top design connect `DDR_n` to `default_mem/S0(4+n)_INI` and `LPDDR_n` to `additional_mem/S0(4+n)_INI`.
3. **Apertures.** Set the aperture property on every INI port of the RP, for example `aperture_0` at offset `0x0`, range 2 GB, on the DDR ports. Vivado then locks the address space assignment, and the RP and the static design agree on it. The reference script re-applies these apertures to the `VitisRegion` cell of the top design (`assign_bdc_apertures` in `static.tcl`).
4. **AI Engine.** The AI Engine configuration comes through `ps_noc/M08_INI` into the RP port `AIE_CTRL_INI`, and a NoC (`ConfigNoc`) inside the RP connects it to `ai_engine_0`. `ConfigNoc` is clocked from `ai_engine_0/s00_axi_aclk`.

### Mark the Interfaces for v++

`v++` knows what it may connect to from the platform properties on the cells of the RP. The generated design uses:

| Cell | Property | Meaning |
|---|---|---|
| `clk_wizard_0` | `PFM.CLOCK` | One entry per clock output: `id`, `is_default`, the matching `proc_sys_reset`, and `status`. |
| `xlconcat_1` | `PFM.IRQ` | `In0 {id 0}` ... `In31 {id 31}`. |
| `DDRNoC` | `PFM.AXI_PORT` | `S00_AXI {memport "S_AXI_NOC" sptag "DDR"}` for every slave port that kernels may use. |
| `LPDDRNoC` | `PFM.AXI_PORT` | The same with `sptag "LPDDR"`. |
| `ConfigNoc` | `PFM.AXI_PORT` | `S00_AXI {memport "S_AXI_NOC" sptag "S_AXI_AIE" auto "false" memory "ai_engine_0 AIE_ARRAY_0" is_range "true"}` for the AI Engine. |
| `icn_ctrl_1`, `icn_ctrl_2`, `icn_ctrl_3` | `PFM.AXI_PORT` | `M01_AXI {memport "M_AXI_GP" sptag "" memory ""}` for each free master port that kernel control interfaces connect to. |

### Differences on VEK280

The VEK280 design is generated from the same example design with its own options in `ref_files/boards/vek280/board.tcl`. The block designs differ from VCK190 in these points:

- The RP has two LPDDR NoC instances (`LPDDRNoC0`, `LPDDRNoC1`) and no `DDRNoC`.
- The RP has two interrupt concats (`xlconcat_1`, `xlconcat_2`), so the DFX Decoupler has two interrupt interfaces (`intf_1`, `intf_2`), and the clock and reset are `intf_3` and `intf_4`.
- The static region has two cascaded interrupt controllers (`axi_intc_parent`, `axi_intc_cascaded_1`) instead of one.
- `clk_out2` is requested at 250 MHz instead of 100 MHz.
- The RP has more control SmartConnects (`icn_ctrl_1` ... `icn_ctrl_5`).

After you finish the RP block design, create the PR configuration as described in [What the Scripts Do and Where Each XSA Is Used](#what-the-scripts-do-and-where-each-xsa-is-used): `VitisRegion` is the reconfigurable partition, and `static.xsa`, `rp.xsa` and `rp_abstract.xsa` are written from it.


## DFX Platform Design Submodule Explanation

The following sections provide the platform hardware submodule explanation with diagrams. In the diagrams, the Vitis region is the dynamic area (RP). Blocks outside of the Vitis Region are in the static region. They will be loaded at boot time and won't be reconfigured.

### Memory Subsystem

![](./images/step1/memory_subsystem.svg)

*Figure 1*

Static region and dynamic region shares the DDR memory. Use the NOC stub in the Vitis Region to export the memory interface for the platform. V++ linker can connect the PL kernel memory interfaces to the NoC stub to access memory.  

For the interfaces from NoC stub to DDR Memory Controller, set up the aperture property so that Vivado can lock the address space assignment.

### Control Subsystem

![](./images/step1/control_interfaces.svg)

*Figure 2*

The control path needs a DFX Decoupler IP. The DFX decoupler can turn off the channels during reconfiguration  to prevent unexpected requests from the static region cause invalid status on AXI interface and prevent random toggles generated by RP reconfiguration cause unexpected side-effects in static region. XRT will turn on DFX decoupler before the reconfiguration process and turn off after the reconfiguration completes. It needs to work with the Register Slice inside Vitis Region to ensure shortest path across the boundary.

The SmartConnect in Vitis Region can export control interfaces for the platform. V++ linker would connect PL kernel control interface to the SmartConnect.

For the control AXI interface across the boundary, you need to set up the aperture property so that Vivado can lock the address space assignment.

### AI Engine Subsystem

![](./images/step1/aie_subsystem.svg)

*Figure 3*

CIPS needs to control the AI Engine. AI Engine generates a clock which feedbacks to NoC for the AXI interfaces between NoC and AI Engine.

You create an NoC specific for AI Engine in the Vitis Region. `PS_NOC` and `AIE_NOC` communicates with NoC INI.

### Interrupt Subsystem

![](./images/step1/intr_diagram.svg)

*Figure 4*

The platform exports interrupt signals through the concat IP in the Vitis Region. Concat and the interrupt controller in the static region are connected through the DFX_Decoupler IP. Interrupt Controller outputs to CIPS IRQ.

### Clock and Reset

![](./images/step1/clock_reset.svg)

*Figure 5*

Static region and dynamic region can have their own clock and reset signals.

The Clock Wizard in static region is required so that the device tree generator (DTG) can generate correct device tree to describe this clock topology.

## Next Step

Continue with [Step 2: Build and Run the Reconfigurable Modules](./step2.md). It uses the XSAs and the `metadata.bma` that you created here.

## References

- [Vivado Design Suite User Guide: Dynamic Function eXchange (UG909)](https://docs.amd.com/r/en-US/ug909-vivado-partial-reconfiguration)
- *Vitis Acceleration Flow User Guide* [(UG1701)](https://docs.amd.com/r/en-US/ug1701-vitis-accelerated-embedded/Creating-and-Using-Vitis-Platforms)

<p class="sphinxhide" align="center"><sub>Copyright © 2020–2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>

