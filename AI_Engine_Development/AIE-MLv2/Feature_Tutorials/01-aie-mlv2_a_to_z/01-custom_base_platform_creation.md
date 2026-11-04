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

# Custom Platform Creation

## Platforms

A platform is the starting point of your design and will be used to build Vitis software platform applications.

In this first section of the tutorial, an example of how to create a new platform is shown. This starts with building the hardware system using the AI Engine in the AMD Vivado™ Design Suite.

This is in most ways a traditional AMD Vivado™ design. You are building the platform, that is, the part of the design that you do not want the Vitis tools to configure or modify. This can include completely unrelated logic, any hierarchy you want to have in the design, but there are some rules that you must follow:

- Your design must contain an IP integrator block diagram containing the CIPS, NOC, and other infrastructure IP.
- Your design must have at least one clock that you will expose to Vitis for use with any kernels that it adds.
This clock must have an associated `proc_sys_reset` block.

This tutorial targets the VEK385 board

### Step 1: Build the AMD Versal™ Extensible Embedded Platform Example Design in Vivado

1. Launch Vivado IDE, and select ***Example Project*** from the Welcome window. You can also do it by clicking ***File*** from the menu, and select ***Project*** and then ***Open Example***.

2. Click ***Next*** to skip the first page of the wizard. In the template selection page, select the ***Versal Embedded Extensible Platform*** template. Click ***Next***.

3. Name this project as ***custom_pfm_vek385*** and click ***Next***.

4. In the part selection page, select the **VEK385 Evaluation Platform**. Click ***Next***.

5. Click ***Finish*** to complete the example design creation phase, and this will open up the Vivado project with the template design you just created. You can open the block design to view the details of the platform design. By using the pre-built template, you can easily get a validated hardware design of the platform to move on to the next step. In your real design development procedure, you can use this as a baseline design and make further modifications on top of it.

      ![missing image](images/261_block_design_complete.jpg)


6. Click ***Generate Block Design*** from the Flow Navigator panel on the left, click ***Generate***, and wait for the process to complete.

>**NOTE**: A critical warning is displayed by Vivado when generating the Block Design. This is due to the fact that the Interrupt Controller IP has an unconnected input. This can be ignored as this input will be connected automatically by Vitis later in the flow.

7. Click ***File*** from the menu, and select ***Export*** > ***Export Platform***.

   a. On the second page, select ***Hardware and hardware emulation*** as the platform type.

      ![missing image](images/261_export_xsa_pg1.jpg)

   b. On the third page select ***Pre-synthesis***.

      ![missing image](images/261_export_xsa_pg2.jpg)

   c. On the fourth page, add the name of the platform.

      ![missing image](images/261_platform_properties_vek385.jpg)

   d. On the fourth page, set the name of the XSA **custom_platform_vek385_1.xsa**, and click ***Finish***.

      ![missing image](images/261_platform_properties_vek385_2.jpg)

9. Close the Vivado project after platform export process finishes.

> Note:  The vivado platform creation can be automated by running "make vivado_platform"


In the next step, you will build an AI Engine application using this xsa.

<p align="center"><b><a href="./README.md">Return to Start of Tutorial</a> — <a href="./02-aie_application_creation.md">Go to AI Engine Development</a></b></p>

<p class="sphinxhide" align="center"><sub>Copyright © 2025 - 2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
