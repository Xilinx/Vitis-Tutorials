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

# Step 1: Create a Hardware Platform for the Customer's VCK190

In this step, you will create a hardware design using the AMD Versal™ Adaptive SoC Extensible Embedded Part Support Example Platform for the customer's VCK190 board (as mentioned, you will regard VCK190 as a customer's board). As a part support design for Versal adaptive SoCs, it has already added the CIPS, NOC, NOC DDR, AI Engine, and other platform required IPs. And board-level configurations are reserved, e.g., PS side peripherals, clock, and DDR-related parameters for you to configure due to different boards have different peripherals. After you configure the PS side CIPS, DDR-related parameters, and other platform related properties, the XSA file will be exported.

## Create the Vivado Project

1. Create workspace and launch the AMD Vivado™ Design Suite.

   Run the following command to create a workspace and launch Vivado in the console.

   ```bash
   mkdir WorkSpace #create workspace
   cd WorkSpace
   source <Vivado_Install_Directory>/settings64.sh
   ```

2. Download the Versal Customer Extensible Embedded Platform Example.

   - Click menu **Tools -> Vivado Store..**.
   - Click **OK** to agree to download open source examples from web.
   - Select **Example Designs ->Platform -> Versal Extensible Embedded Platform part_support** , and click the download button on the tool bar.
   - Click **Close** after the installation is complete.

      ![STEP1](images/step1/vivado_download_example.png)

3. Create the Versal Extensible Embedded Part Support Platform Example project.

   - Click **File -> Project -> Open Example..**.
   - Click **Next**.
   - Select **Versal Extensible Embedded Platform (Part based)** in Select Project Template window. Then click **Next**.
   - In Project Name dialog set Project name to **custom_hardware_platform**, and confirm your project location is in **Workspace** directory. Keep **Create project subdirectory** option checked. Then, click **Next**.
   - In default part dialog, select the silicon model. Select **XCVC1902-vsva2197-2MP-e-S** as the chip on VCK190 board is `XCVC1902-vsva2197-2MP-e-S`, which you can find on board user manual.

      ![STEP1](./images/step1/vivado_project_silicon.PNG)

   - Click **Next**. The following table displays.

      ![STEP1](./images/step1/vivado_ced_config.png)

   - Configure the Clocks Settings. You can enable more clocks, update output frequency, and define default clock in this view. In this example, you can keep the default settings.
   - Configure the Interrupt Settings. You can choose how many interrupt should this platform supports. 63 interrupts mode will use two `AXI_INTC` in cascade mode. In this example, you can keep the default setting.
   - Enable AIE or not. In this example, you can keep the default setting.
   - Click **Next**.
   - Review the new project summary and click **Finish**.
   - After a while, you will see the design example has been generated.

   The generated design is similar to the following:

   ![Vivado Design Block Diagram](images/step1/vivado_design_diagram.PNG)

   At this stage, the Vivado block automation has added a Control, Interface & Processing System (CIPS) block, AXI NOC block, AI Engine, and all supporting logic blocks to the diagram. However, board level-related configurations are not set as different board has different resources. Then you will configure the CIPS PS part and DDR related parameters according to the board.

### Configure the Block

1. Configure the Versal_cips IP.

   This step is mainly to configure the peripherals according to your board.

   - Double-click `CIPS_0` in the Block Diagram window. Click **Next**, then click **PS PMC** to config the PS-PMC parts one by one.
  
     - Go to **Boot Mode**, and select the supported boot interface according to your board. In this case, you use the default selection **SD1/eMMC1** boot as VCK190 support **SD1/eMMC1** boot. Then choose slot type as **SD3.0** by clicking the drop-down button. Enable **Detect Location** and **Bus Power Location**. The configured setting look similar to the following:

         ![STEP0](./images/step1/vivado_project_cipsbootmode.PNG)

     - Go to **Peripherals**, select the peripherals according to your board. In this case we select several interfaces like the following. Please enable the **MDIO** support when you select **GEM0**.

         ![STEP0](./images/step1/vivado_project_cipsperpherial.PNG)

         >**NOTE:** When you configure the peripherals, there are some red warnings about pin conflicts. In this case, just ignore it; you will resolve it in IO configuration tab.  

     - Go to **IO**, select the corresponding IO pins according to your board. In this case, you configure the IO pins like the following:

         ![STEP0](./images/step1/vivado_project_cipisio.PNG)

         - Click **Finish** to exit PS PMC configuration.
         - Click **Finish** to exit Versal_cips configuration.

         >**NOTE:**
         >
         >- Select the peripherals, boot mode, and IO pin-group according to your own board.
         >- Regarding the clock, you use the default configuration. If you have other configurations for your board, go to clocking part to configure it.

2. Configure the noc_ddr4 IP.

   This step is to configure the DDR-related parameters.

   - Double-click the noc_ddr4 IP. Click **DDR Basic** tab, and configure the following settings for this tab.

      ![STEP0](./images/step1/vivado_project_noc0ddrbasic.PNG)

      >**NOTE:** Set the input system clock period according to your board. In this case, you change the input system clock period to 5000 as the input frequency is 200M on VCK190 board.

   - Click **DDR Memory** tab, configure the following settings for this tab.

      ![STEP0](./images/step1/vivado_project_noc0ddrpara.PNG)

      >**NOTE:** Set the DDR memory parameters according to the DDR on your board.

   - Also, double-click the external port `sys_clk0_0`, and change the value of Frequency to **200**M HZ because the 200M HZ is provided for DDR4 on a VCK190 board.

      Now you have configured the PS side peripherals and DDR-related parameters. But the external DDR port connection is not set. Therefore, you will add the DDR constraint file to set the DDR PIN placement.

3. Config the noc_lpddr4 IP. This step is to config the LPDDR4 related parameters.

   - Double-click the noc_lpddr4 IP, click the **General** tab, and configure the following settings for this tab.
  
      ![STEP0](./images/step1/vivado_project_noc0lpddr4general.PNG)

   - Click the **DDR Basic** tab, configure the following settings for this tab.

      ![STEP0](./images/step1/vivado_project_noc0lpddr4basic.PNG)

   - Click the **DDR Memory** tab, enable the **Flipped Pinout** option like the following:

      ![STEP0](./images/step1/vivado_project_noc0lpddr4memory.PNG)

   - Click **OK** to confirm and exit the configuration.
   - Click **Run Connection Automation**, select all the interfaces, then click **OK**.

      ![STEP0](./images/step1/vivado_project_noc0lpddr4automation.PNG)

   - Double-click the external port `sys_clk0_1`, and change the value of Frequency to **200.321** M HZ.

      >**NOTE:** Set the LPDDR memory parameters according to the LPDDR4 on your board.

### Add the Constraint File

   As customer board has no ready-made board file, which contains the pin placement data. Pin location file in XDC file format, which contains the DDR, clocks, and resets-related pin placement, is required for the hardware design. In this case, you have two external ports related to DDR on your design which should be declared about the PIN connections. Therefore, a [ddr.xdc](./ref_files/step1_vivado/ddr.xdc) file for DDR pin placement is prepared in advance to illustrate how to prepare the XDC file. Use the following steps to add the XDC format constraint file.

- Copy the DDR.xdc file to the **WorkSpace** directory
  - Click the **source** under the **BLOCK DESIGN** dialog, select the **constraints** by clicking your right button on your mouse, select **Add source**.
  - In Add source set dialog, click **Next**.
  - Click **Add files**, then browse to **WorkSpace** directory and select **ddr.xdc file**
  - Keep the option of **copy the constraint files into  project** checked.

      ![STEP0](./images/step1/vivado_project_addxdcfile.PNG)

  - Click **Finish**

Now you have completed the hardware design. In the coming steps, you will review the platform-related property settings.

### Modify the IP address in address editor (Optional)

   >Note: This step is not mandatory for platform creation. Please refer to it according to your requirement.

   If users need to modify the IP address please go through following steps.
   1. Check the location address space of your IP 
   2. Go to address editor by clicking **Window**-> **Address editor** to open it.

   Next, we will use the example of modifying the interrupt controller IP address to illustrate how to modify the IP address in the address editor.

   - As the interrupt controller is connected with **M_AXI_FPD** domain, we need check FPD domain supported address space. Please check the Versal Adaptive SoC Technical Reference Manual ([AM011](https://docs.amd.com/go/en-US/am011-versal-acap-trm)). You could find following address range. That means the IP connected to FPD domain could be placed in 0xA400_0000-0xAFFF_FFFF or 0xB000_0000-0xBFFF_FFFF address space. But conflict is not allowed.

      ![Platform Setup - AXI Ports](images/step1/FPD.PNG)

   - Go to address editor, modify the interrupt controller IP base address according to your requirement. Following is just an example.

      ![Platform Setup - AXI Ports](images/step1/versal_address.PNG)
      
   >Note: The modified base address should be in the LPD address space and the high address should also be in the LPD address space.
### Review the Versal Extensible Platform Example Part_base Platform Setup

1. (Optional) Export block diagram Tcl to cross check the Tcl commands, or recreate design in the future.

   - Click **File -> Export -> Export Block Diagram**.
   - Check the Tcl file location, and click **OK**.
   - Open the exported tcl file

2. Go to the **Platform Setup** tab.

   - If the tab is not open, click menu **Window -> Platform Setup** to open it.

      > **NOTE:** If you cannot find Platform Setup tab, make sure your design is a Vitis platform project. Open **Settings** in **Project Manager**, go to **Project Settings -> General** tab, and make sure **Project is an extensible Vitis platform** is enabled.

3. Review the AXI port settings.

   - In **axi_noc_ddr4**, S00_AXI to S13_AXI are enabled. **SP Tag** is set to **DDR**.

      ![STEP1](images/step1/vivado_platform_setup.PNG)

      >**NOTE:** Vitis emulation automation scripts require that AXI slave interfaces on Versal platforms to have SP Tag as either **DDR** or **LPDDR**.

   - In **icn_ctrl**, M01_AXI to M15_AXI are enabled. Memport is set to M_AXI_GP. SP Tag is empty. These ports provide the AXI master interfaces to control PL kernels. In the block diagram, icn_ctrl connects to an AXI Verification IP because the AXI SmartConnect IP requires a load. The AXI Verification IP is used here as a dummy.

      ![STEP1](images/step1/vivado_platform_setup_axi_master.PNG)

      >**NOTE:** SP Tag for AXI Master does not take effect.

4. Review the clock settings.

   - In Clock tab, `clk_out` is the default clock. V++ linker will use this clock to connect the kernel if link configuration doesn't specify any clocks.
   - The Proc Sys Reset property is set to the synchronous reset signal associated with each clock.

      ![STEP1](./images/step1/vivado_platform_setup_clock.PNG)

5. Review the Interrupt tab.

   - In Interrupt tab, **intr** is enabled.

      ![STEP1](./images/step1/vivado_platform_setup_irq.PNG)

### Review the Simulation Model

The Versal Extensible Platform Example has set up the simulation model of each IP properly. You will review the settings in this session. If you created the block design by yourself, ensure these settings are applied before running emulation on your platform.

Some blocks in the block design has multiple types of simulation models. Vitis emulation requires these blocks to use the SystemC transaction-level modeling (TLM) model when available. TLM is the default simulation model for CIPS, NOC, and AI Engine. Review them to make sure they are correct before exporting the hardware.

1. Review CIPS simulation model settings.

   - In Vivado GUI, select the CIPS instance.
   - Check the ***Block Properties*** window.
   - In **Properties** tab, it shows **ALLOWED_SIM_MODELS** is `tlm,rtl`, **SELECTED_SIM_MODEL** is `tlm`. It means this block supports two simulation models. You selected to use `tlm` model.

       ![STEP1](./images/step1/vivado_cips_tlm.PNG)

2. Review the simulation model property for NOC and AI Engine in the block design.

### Prepare and Import the Boot Metadata Archive (BMA)

#### What is the BMA?

Under the 2026.2 EDF flow the platform carries no boot BSP, BIF or pre-built image directory. Instead, the XSA carries a **boot metadata archive (BMA)**, `metadata.bma`: a zip file with everything `v++ --package` needs to build `BOOT.BIN` and a device tree for your design. `v++` takes your design's PDI and the board metadata from it, regenerates the device tree (including the `zocl` node that XRT needs), and runs `bootgen` with the EDF boot components.

The BMA has two halves and **both are required**:

| Content in the archive | What it is | Where to get it |
| --- | --- | --- |
| `bma.json`, `versal-vck190-reva.dtsi`, `vck190-linux-overlay.yaml`, `versal-linux-only-base.yaml`, `include/` | Board metadata: the VCK190 board DTSI, the APU Linux overlay YAML files and the device-tree `include/` tree. They tell `v++` how to generate the `zocl` (`zyxclmm_drm`) node. | Provided with this tutorial in [`ref_files/step1_vivado/zocl_dtsi_extracted`](./ref_files/step1_vivado/zocl_dtsi_extracted). See [Choose the device tree files for your board](#choose-the-device-tree-files-for-your-board). |
| `boot.bin-extracted/` (a *subdirectory*) | Boot components: `bl31.elf`, `u-boot.elf`, `plmfw.elf`, `psmfw.elf`, `bootgen.bif`, `base-design.pdi`, `cortexa72-linux.dtb` | The `vck190-versal` folder of the [soc-prebuilt-firmware](https://github.com/Xilinx/soc-prebuilt-firmware) repository, branch `xlnx_rel_v2026.2`, copied and renamed to `boot.bin-extracted`. |

The BMA is handled in four stages. The scripts of the tutorial (`run.tcl`) run the first three, and you run them by hand in the GUI flow:

| Stage | What happens | Where |
|---|---|---|
| 1. Build | The boot components and the board metadata are zipped into `metadata.bma`. | [Create the BMA](#create-the-bma) |
| 2. Import | The archive is imported into the Vivado project with `import_files`. | [Import the BMA into the Vivado Project](#import-the-bma-into-the-vivado-project) |
| 3. Embed | `write_hw_platform` stores the archive unchanged at the root of each XSA. | [How the BMA Ends Up Inside the XSA](#how-the-bma-ends-up-inside-the-xsa) |
| 4. Use | `v++ --package --package.bma` builds `BOOT.bin` and the device tree from it. | [Step 2](./step2.md) |

The same archive goes into the hardware and the hardware-emulation XSA.

#### What Is in the BMA and How `v++` Uses It

| Part | What it is | How it is used |
| --- | --- | --- |
| `boot.bin-extracted/` | The contents of a prebuilt EDF `BOOT.bin`, unpacked: `base-design.pdi`, `plmfw.elf`, `psmfw.elf`, `bl31.elf`, `u-boot.elf`, `bootgen.bif`, `cortexa72-linux.dtb` and the other boot components | `v++ --package` builds the `BOOT.bin` from these files with `bootgen`. You do not create them: you take the folder of your board from the prebuilt firmware repository, so they are the same components that the EDF images use. |
| Board DTSI (`versal-vck190-reva.dtsi`, `versal-vek280-revb.dtsi`) and the `include/` folder | The base device tree source of the board. `include/` holds the header files that the DTSI includes | `v++ --package` generates the device tree of the design from it. The `zocl` node for XRT is added to this device tree. |
| Base YAML (`versal-linux-only-base.yaml`) | Describes the `APU_Linux` domain: the Arm cluster, the CPU mask, the execution level and the OS type | Tells the device tree generation which processor domain runs Linux. |
| Overlay YAML (`vck190-linux-overlay.yaml`, `vek280-linux-overlay.yaml`) | The `reserved-memory` regions and the list of regions that belong to the `APU_Linux` domain: a 2 GB CMA pool for Linux (`cma_reserved`) and two 4 GB `zocl` regions (`cma_reserved_50000000000`, `cma_reserved_60000000000`) | Defines the memory that the Linux device tree reserves. This is the file to change if you need other regions or sizes. |
| `bma.json` | Names the files above: the board DTSI (`main_board_dtsi`), the two YAML files (`apu_linux_yamls`), the YAML file that defines the region for the accelerator (`domain_yaml`) and the name of that hierarchy (`hier_name`, `VitisRegion`) | `v++` reads it first to find the other files. |

The DTSI, the YAML files and `bma.json` are not downloaded: they are in [`ref_files/step1_vivado/zocl_dtsi_extracted`](./ref_files/step1_vivado/zocl_dtsi_extracted) (VCK190) and `ref_files/vek280/step1_vivado/zocl_dtsi_extracted` (VEK280). The region labels of the tutorial's overlay YAML match the device tree that the EDF image boots with, so the `zocl` node finds them. If you adapt the tutorial to another board, edit the YAML files in your copy of this folder. Do not edit the files inside `boot.bin-extracted`.

#### Choose the Boot Components and the Device Tree Files for Your Board

Both halves are specific to the board. Take them from the folder and files that match your board:

| Board | Folder in `soc-prebuilt-firmware` (branch `xlnx_rel_v2026.2`) | Board DTSI | Linux overlay YAML | Base YAML |
| --- | --- | --- | --- | --- |
| VCK190 | `vck190-versal` | `versal-vck190-reva.dtsi` | `vck190-linux-overlay.yaml` | `versal-linux-only-base.yaml` |
| VEK280 | `vek280-versal` | `versal-vek280-revb.dtsi` | `vek280-linux-overlay.yaml` | `versal-linux-only-base.yaml` |

- The folder of the repository is named after the board. Use the folder of your board and silicon revision, and do not mix folders: the `plmfw.elf`, `base-design.pdi` and `cortexa72-linux.dtb` in it belong together.
- `bma.json` names the board DTSI (`main_board_dtsi`), the two YAML files (`apu_linux_yamls`) and the YAML file that defines the region for the accelerator (`domain_yaml`, `hier_name`). The file names in `bma.json` must match the files in the archive.
- The board DTSI and the base YAML belong to the board, not to the flow. The official Flat and DFX platforms of the [Vitis Embedded Platform Source](https://github.com/Xilinx/Vitis_Embedded_Platform_Source) repository (`Xilinx_Official_Platforms/vck190_base`, `vck190_base_dfx` and `vek280_base`, folder `hw/metadata_extracted`) use the same board DTSI and base YAML, so the files of the [02 Versal DFX](../02_Versal_DFX/README.md) tutorial work here too. Only the overlay YAML differs: the DFX flow reserves one 8 GB `zocl` region where this tutorial reserves two 4 GB regions.
- The official VCK190 platforms use `versal-vck190-rev1.1-x-ebm-01-reva.dtsi` as the board DTSI. This tutorial ships the older `versal-vck190-reva.dtsi`. For a board that this tutorial does not cover, copy the DTSI, YAML files and `include/` from the `metadata_extracted` folder of the matching platform in that repository and set the names in `bma.json` accordingly.
- The reserved-memory labels in the overlay YAML must match the device tree that Linux boots with, because the `zocl` node refers to them.

#### Create the BMA

1. Clone the boot components. You need the folder of your board only:

   ```bash
   cd WorkSpace
   git clone --depth 1 -b xlnx_rel_v2026.2 https://github.com/Xilinx/soc-prebuilt-firmware.git
   export BOOT_COMP=$PWD/soc-prebuilt-firmware/vck190-versal    # vek280-versal for the VEK280
   ```

   If you already followed the [Prerequisites](./README.md#prerequisites-edf-yocto-artifacts-and-sysroot), the same folder is in `yocto_artifacts/versal-vck190-multidomain_packagegroup-boot-artifacts/boot.bin-extracted`, and you can use it instead.

2. Stage the two halves in one folder and zip it. Replace `<tutorial>` with the path to this tutorial in your clone of the repository:

   ```bash
   mkdir bma_staging
   # 1. Board metadata (device tree files)
   cp -r <tutorial>/ref_files/step1_vivado/zocl_dtsi_extracted/. bma_staging/
   # 2. Boot components, as the subdirectory boot.bin-extracted
   cp -r ${BOOT_COMP} bma_staging/boot.bin-extracted

   # Zip the content of the folder (not the folder itself) into metadata.bma
   cd bma_staging
   zip -r ../metadata.bma .
   cd ..
   ```

3. Check the layout of `metadata.bma`. `bma.json` must be at the root of the archive, and `boot.bin-extracted/` must be a subdirectory:

   ```text
   metadata.bma
   ├── bma.json
   ├── versal-vck190-reva.dtsi
   ├── vck190-linux-overlay.yaml
   ├── versal-linux-only-base.yaml
   ├── include/
   └── boot.bin-extracted/
       ├── base-design.pdi
       ├── bl31.elf
       ├── bootgen.bif
       ├── cortexa72-linux.dtb
       ├── plmfw.elf
       ├── psmfw.elf
       └── u-boot.elf
   ```

   ```bash
   unzip -l metadata.bma | head -30     # check the layout
   ```

   > **Important:** If `boot.bin-extracted/` is flattened into the archive root, or the board metadata is missing, `v++` skips `BOOT.BIN` with only a warning (`[v++ 82-12113] Failed to generate BOOT.bin: A required data directory does not exist in bma from XSA`). The board then boots the generic EDF `BOOT.BIN`, which has no `zocl` node, and the application fails with `No such device with index '0'`.

   The fast-track script (`ref_files/step1_vivado/run.tcl`) performs these same steps automatically. It takes `boot.bin-extracted` from `yocto_artifacts/versal-<board>-multidomain_packagegroup-boot-artifacts`, which you prepared in the Prerequisites.

#### Import the BMA into the Vivado Project

Import the archive into the Vivado project **before** you export the XSAs, so that both XSAs carry it.

1. In the Vivado **Flow Navigator**, click **Add Sources** (or select **File -> Add Sources...**).
2. Select **Add or create design sources** and click **Next**.
3. Click **Add Files**, browse to `WorkSpace/metadata.bma` (set the file filter to **All Files**), and click **OK**.
4. Make sure **Copy sources into project** is enabled, and click **Finish**.
5. Confirm that `metadata.bma` is listed in the **Sources** window.

   Vivado lists the archive under **Vitis Platform Boot Metadata Archive** in the **Sources** window.

   ![The imported BMA in the Sources window](images/step1/import_bma.png)

   The equivalent Tcl command is `import_files -fileset sources_1 -norecurse ./metadata.bma`.

If you change the hardware design and export again, make sure `metadata.bma` is still in the project before you export.

#### How the BMA Ends Up Inside the XSA

You do not add the BMA to the XSA yourself. Vivado does it when it writes the XSA:

1. `import_files -fileset sources_1` copies `metadata.bma` into the Vivado project, as a source file (`prj/project_1.srcs/sources_1/imports/vivado/metadata.bma`).
2. `write_hw_platform` (the **Export Hardware** wizard, or `write_hw_platform -hw_emu` for the emulation XSA) packs the imported archive into the XSA. It is stored unchanged at the root of the XSA as `metadata.bma`. The XSA also keeps the project copy.

Both XSAs of this tutorial carry the same BMA, so you export the hardware and the hardware-emulation XSA from the same project after a single import. To check that the archive made it into an XSA:

```bash
unzip -l custom_hardware_platform_hw.xsa | grep -i bma
```

The output lists `metadata.bma` at the root of the XSA and the project copy under `prj/`. If nothing is listed, the BMA was not imported before the export. Import it and export again.

When you build an application from the XSA in [Step 2](./step2.md), `v++` reads the BMA that the XSA carries. Step 2 also passes the same file to `v++ --package` with `--package.bma`, so that the boot components and device-tree metadata you prepared are the ones used for `BOOT.bin`.

### Export Hardware XSA

1. Validate the block design by clicking ***Validate Design*** button

   - There should be only one interrupt controller related Critical Warning in the above design, because intr is floating and v++ will be responsible to connect it during acceleration application compiling.

      ```
      [BD 41-759] The input pins (listed below) are either not connected or do not have a source port, and they don't have a tie-off specified. These pins are tied-off to all 0's to avoid error in Implementation flow.
      Please check your design and connect them as needed: 
      /axi_intc_0/intr
      ```

2. Update the module wrapper file.

   Because you have changed the block design, the top module wrapper file should be updated.

   - In **Sources** tab, right-click the **ext_platform_part_wrapper** file.
   - Select **Remove file from project** and select **also delete the project local file from disk** and click **OK**.

      ![STEP1](./images/step1/update_wrapper.PNG)

   - Right-click **ext_platform_part.bd** in Design Sources group.
   - Select **Create HDL Wrapper...**.
   - Select **Let Vivado manage wrapper and auto-update**.
   - Click **OK** to generate wrapper for block design.

3. Select **Generate Block Design** from Flow Navigator. Set **Synthesis Options** to **Global**. It will skip IP synthesis during generation. Then, click **Generate**.

4. Export hardware platform. Make sure you have imported `metadata.bma` as described in [Import the BMA into the Vivado Project](#import-the-bma-into-the-vivado-project) before you export.

   - Click **File -> Export -> Export Platform**. Alternative ways are: **Flow Navigator** window: **IP Integrator -> Export Platform**, or the **Export Platform** button on the bottom of **Platform Setup** tab.
   - Click **Next** on Export Hardware Platform page.
   - Select **Hardware**. If there are any IP that doesn't support simulation, we need to generate Hardware XSA and Hardware Emulation XSA separately. Click **Next**
   - Select **Pre-synthesis**, because we're not making an DFX platform. Click **Next**
   - Keep it as it is in **Platform properties** setup dialog, click **Next**
   - Input XSA file name to **custom_hardware_platform_hw**, click Next.
   - Review the summary. Click **Finish**.
   - **custom_hardware_platform_hw.xsa** file will be generated in `custom_hardware_platform` directory.

   Rerun the Export Platform wizard again, and export the XSA for hardware emulation.

   - Click **File -> Export -> Export Platform**. Alternative ways are: **Flow Navigator** window: **IP Integrator -> Export Platform**, or the **Export Platform** button on the bottom of **Platform Setup** tab.
   - Click **Next** on Export Hardware Platform page
   - Select **Hardware emulation**. If there are any IP that doesn't support simulation, we need to generate Hardware XSA and Hardware Emulation XSA separately. Click **Next**
   - Select **Pre-synthesis**, because we're not making an DFX platform. Click **Next**
   - Keep it as it is in **Platform properties** setup dialog, click **Next**
   - Input XSA file name to **custom_hardware_platform_hwemu**, click Next.
   - Review the summary. Click **Finish**. **custom_hardware_platform_hwemu.xsa** file will be generated in `custom_hardware_platform` directory.
  
   You can also execute the following scripts to export the platform.

   ```tcl
   # Import the BMA before exporting either XSA. The fast-track script creates
   # metadata.bma from the board metadata and the boot artifacts of `soc-prebuilt-firmware`.
   import_files -fileset sources_1 -norecurse ./metadata.bma

   # Setting platform properties
   set_property pfm_name {xilinx:vck190_es:VCK190_Custom_Platform:0.0} [get_files -norecurse *.bd]
   set_property platform.default_output_type "sd_card" [current_project]
   set_property platform.design_intent.embedded "true" [current_project]
   set_property platform.design_intent.server_managed "false" [current_project]
   set_property platform.design_intent.external_host "false" [current_project]
   set_property platform.design_intent.datacenter "false" [current_project]
   # Export Expandable XSA with PDI
   write_hw_platform -hw -force -file ./custom_hardware_platform_hw.xsa
   write_hw_platform -hw_emu -force -file ./custom_hardware_platform_hwemu.xsa
   ```

### Validate the Output of Step 1

   Refer to [Platform Validation Example](../../Feature_Tutorials/04_platform_validation/README.md)

### Fast Track

Scripts are provided to recreate projects, and generate outputs in each step. To use these scripts, run the following steps.

1. Run build.

   ```bash
   # cd to the step directory, e.g.
   cd step1_vivado
   make all
   ```

2. To clean the generated files, run:

   ```bash
   make clean
   ```

This script creates the same design, generate block diagram and export XSA.

A top level all in one build script is also provided. To build everything (step 1 and step 2) with one command, go to ***ref_files*** directory and run:

```bash
cd ref_files
make all YOCTO_ARTIFACTS=<path/to/yocto_artifacts/>  #Specify the path of the EDF Yocto artifacts
```

This command builds the hardware design with the EDF software components and runs the vadd and aie_adder applications in hardware emulation to test it.

```
make sd_card YOCTO_ARTIFACTS=<path/to/yocto_artifacts/>  #Specify the path of the EDF Yocto artifacts
```

This command builds the hardware design and packages the vadd and aie_adder applications for the board (hardware build). Write the result to an SD card to run them on the board, as described in [Step 2](./step2.md).

To clean all the generated files, run:

```bash
make clean
```

### Next Step

Now you have a hardware design. Next, you will go to [Step 2: Run Applications from the Extensible XSA](./step2.md).

<p class="sphinxhide" align="center"><sub>Copyright © 2020–2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
