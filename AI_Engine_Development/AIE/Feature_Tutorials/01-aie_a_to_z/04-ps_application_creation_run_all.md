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

# Introduction: PS Application Creation and Run

In this section of the tutorial, learn how to build a PS bare-metal application using the XSA created in the previous step, and then build and run the complete system.

## Step 1: Create a New Platform in the Bare-metal Domain

1. In the Vitis Unified IDE with the same workspace directory as the previous step. Click ***File → New Component →  Platform***.

2. Set the Platform Project Name to **AIE_A-to-Z_pfm_vck190**, and click **Next**.

3. Use the XSAs generated in the previous step that you can find in the following locations:
- `workspace/simple_aie_application_integration_project/build/hw/hw_link/integration_platform.xsa`
- `workspace/simple_aie_application_integration_project/build/hw_emu/hw_link/integration_platform.xsa`

   ![missing image](images/262_ps_pfm.jpg)

4. Set **standalone** as the **Operating system**, **psv_cortexa72_0** as the **Processor** and **GCC Compiler** as the **Compiler**, and click **Finish**.

   ![missing image](images/252_ps_os.jpg)

5. Open the platform configuration file **vitis-comp.json** and go to the Board Support Package section for the standalone_psv_cortexa72_0 domain. Enable the **aiebaremetal** library.

   ![missing image](images/262_bsp.jpg)

6. Build the platform.

## Step 2. Build the Bare-metal AI Engine Control Application

1. Create a new application by clicking ***File → New Component → Application***.

2. Set the name for the application to `A-to-Z_app` and click ***Next***.

3. Select **AIE_A-to-Z_pfm_vck190** as the platform and click ***Next***.

4. Select the A72_0 processor domain (`standalone_psv_cortexa72_0`), and click ***Next*** and then ***Finish***.

5. Right-click the `src` folder under the **A-to-Z_app** project, and click ***Import → Files***.

6. Import the `baremetal_metadata_compile.cpp` file from the AI Engine application project (`simple_aie_application/build/hw/Work/baremetal_metadata_compile.cpp`).

7. Import `main.cpp` from the `src` folder from the git repository.

      Go through the `main.cpp` file. You can see that the code is initializing the input data and the memory space for the output data. One thing to note is the use of the `.run()` and `.end()` APIs to control the AI Engine.

      ```cpp
      printf("Running Graph for 4 iterations\n");
      gr.run(4);
      ```

      There are two options to enable an AI Engine graph from a system:

      * Enable the graph in the PDI. This means that the graph starts during BOOT and runs forever.
      * Enable the AI Engine graph from the PS program using `<graph>.run()` APIs. This is what you are using in this case.

8. Under the **A-to-Z_app component** open **UserConfig.cmake** under **Settings**. In the **Symbols** section add `__PS_BARE_METAL__`.

   ![missing image](images/251_ps_app_cfg3.jpg)

9. Modify the Linker Script to increase the heap size for AIE library.

      * In the Project Explorer, expand the A-to-z_app component.
      * In the src directory, double-click `lscript.ld` to open the linker script for this project.
      * In the linker script modify the Heap size to `0x100000` (1 MB).

    ![missing image](images/232_heapsize.jpg)

10. Build the A72 PS component (`A-to-Z_app`).

>**Note**: You can automate the creation of the Vitis fixed platform and the PS application by running "make ps_app."

## Step 3: Package the Full System

1. Create a new System Project component by clicking ***File > New Component > System Project*** and call it **A-to-Z_system_project**. Select the **AIE_A-to-Z_pfm_vck190** platform as target and click **Finish**

2. Open the settings file **vitis-sys.json** for the **A-to-Z_system_project** and add the **simple_aie_application** and **A-to-Z_app** under **Components** using the **Add Existing Component** option.

   ![missing image](images/262_sys_proj_components.jpg)

3. Open the settings file **vitis-sys.json** for the **simple_aie_application_system_project** and click the **package.cfg** config file under **Package Settings**.

   ![missing image](images/262_package_option_1.jpg)

4. In the **AI Engine section** select the option **Do not enable cores**.

   ![missing image](images/232_package_option_3.jpg)

      >**NOTE:** The option adds the line `--package.defer_aie_run` in the package configuration file. The system requires this when running the AI Engine graph from the PS (refer to the [Versal adaptive SoC AI Engine Programming Environment User Guide (UG1076)](https://docs.amd.com/r/en-US/ug1076-ai-engine-environment/Integrating-the-Application-Using-the-Vitis-Tools-Flow)).

      If you are looking for a free running graph, turn off this option.

5. Change the view to **Source editor** and add the following line under **[package]**:
   ```cpp
   generate_sdcard=true
   ```

6. Build the **A-to-Z_system_project** project targetting Hardware emulation (Click ***Build All*** under **HARDWARE EMULATION** in the Flow navigator) and targetting Hardware  (Click ***Build All*** under **HARDWARE** in the Flow navigator).

## Step 6: Run the System in Hardware Emulation

1. In the FLOW navigator with the **A-to-Z_system_project** component selected, click on **Start Emulator** under **HARDWARE EMULATION**

2. Open the launch.json file located under setttings in the **A-to-Z_system_project** component and click **New Launch configuration** > **HW Emulation**

3. Wait for the message `Emulator Ready (halted). Use Run or Debug` then click on the Run Icon

   ![missing image](images/262_run_emu.jpg)

4. You should see the PLM then the application output displayed in the console

   ![missing image](images/262_run_emu_2.jpg)

## Step 7A: Run the System in Hardware with SD Boot

Use the SD card to run the application.

   1. Set up your board with proper connection of power cable, JTAG USB cable, UART USB cable, and set the BOOT MODE to SD Boot.

   2. In `workspace/A-to-Z_system_project/build/hw/package/package` find the `container.pdi` file.

      ![missing image](images/232_package_sd_card.jpg)

        > **NOTE:** You can find the `container.pdi` file in **package** and **package_aie_debug** directories. The `container.pdi` in **package_aie_debug** directory is for hardware debug purpose. It does not contain the .elf for the PS application and it stops AI Engine after loading and waits for the run instruction from the debugger. The one in the **package** directory is for free running. So choose `container.pdi` in **package** directory for SD card free running.

   3. Copy `container.pdi` file to the SD Card and rename it to `BOOT.BIN`.

   4. Start a UART terminal connected to the COM ports of the VCK190.

   5. Insert your SD card into your board, and power on your board. The console shows the application running successfully with no error.

         ![missing image](images/232_hw_output.jpg)

## Step 7B: Run or Debug the System in Hardware using JTAG

To run the system in HW using JTAG through the Vitis IDE, create a second system project. As this is a bare-metal system, include only the AI Engine application and the PS application.

   1. Open the launch.json file located under setttings in the **A-to-Z_system_project** component and create a **New Launch configuration** > **Hardware*

   2. Change the target connection based on your setup

   3. Start a UART terminal connected to the COM ports of the VCK190.

   4. Run the application through the `launch.json` page. The console shows the application running successfully with no error.

## Summary

In this tutorial, you have performed an end-to-end flow to create a platform based on the VCK190 board. You added an AI Engine kernel and PL kernels into the system, and built a PS bare-metal application to control the system. Then you ran the system in hardware emulation and hardware.

<p class="sphinxhide" align="center"><sub>Copyright © 2020–2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
