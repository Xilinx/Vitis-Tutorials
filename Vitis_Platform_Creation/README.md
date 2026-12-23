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

# Vitis Platform Creation Tutorials

## The Platform Creation Flow

An extensible design describes the hardware that your acceleration kernels connect to (clocks, resets, AXI interfaces and interrupts), together with the boot components and Linux software that run on it. The 2026.2 Design Tutorials build it in two steps:

1. **Hardware design (Step 1)**: In the AMD Vivado™ tool, build the extensible hardware design. Vivado exports the extensible XSAs (hardware and hardware emulation) together with the boot metadata archive (BMA), which carries the boot components.
2. **Applications (Step 2)**: Use the extensible XSAs directly. The Vitis compiler (`v++`) compiles the kernels, links them with the XSA and packages the result, together with the BMA, into the host application, the `xclbin` and `BOOT.bin`.

The Linux kernel, root file system, QEMU files and cross-compile sysroot come from the AMD Embedded Development Framework (EDF) Yocto artifacts. You download them, and you can customize them with EDF/Yocto if needed.

![Vitis Platform Creation flow](flow.svg)

### Platform Creation Example Quick Access

- For a **Versal** custom board (VCK190 and VEK280), refer to [Versal custom platform creation tutorial](./Design_Tutorials/01_Versal_Flat/)
- For the **DFX** flow (VCK190 and VEK280), refer to [DFX tutorial](./Design_Tutorials/02_Versal_DFX/)
- For the **Segmented Configuration** flow (VEK385 and VRK160), refer to [Segmented Configuration tutorial](./Design_Tutorials/03_Versal_Seg_Conf/)
- For the **PetaLinux** customization, refer to [PetaLinux customization](./Feature_Tutorials/02_petalinux_customization/)

## Platform Creation Tutorials

The tutorials under the Vitis Platform Creation category help you learn how to develop an extensible platform for your own board or customize the Vitis platform on AMD demo boards.

- The **[Design Tutorials](./Design_Tutorials/)** showcase the end-to-end workflow, from the extensible hardware design to applications running in hardware emulation and on the board, for different device families and boards. Applications are built directly from the extensible XSAs and the boot metadata archive (BMA).
- The **[Feature Tutorials](./Feature_Tutorials/)** highlight specific features and flows that help develop the platform.


### Design Tutorials

<table style="width:100%">
 <tr>
  <th width="21%" align="center"><b>Tutorial</b></td>
  <th width="8%" align="center"><b>Device Family</b></td>
  <th width="8%" align="center"><b>Board</b></td>
  <th width="6%" align="center"><b>Platform Type</b></td>
  <th width="12%" align="center"><b>IDE Flow</b></td>
  <th width="45%" align="center"><b>Design Target</b></td>
 </tr>

 <tr>
  <td align="center"><a href="./Design_Tutorials/01_Versal_Flat/README.md">Versal Custom Platform Creation Tutorial</a></td>
  <td>Versal AI Core and Versal AI Edge</td>
  <td>VCK190 and VEK280</td>
  <td>Flat</td>
  <td>Vivado &<br>Vitis IDE (VCK190)<br>Makefile (VEK280)</td>
  <td><b>Highlights</b>: Custom board bring-up, from the hardware design to applications.
      <ul>
        <li><b>Hardware design</b>: Extensible XSA and BMA in Vivado.</li>
        <li><b>Applications</b>: Built directly from the XSAs.</li>
        <li><b>Verification</b>: Hardware emulation and board.</li>
      </ul>
      <b>Note</b>: VCK190 has the GUI walkthrough, VEK280 is Makefile-only.
  </td>
 </tr>

 <tr>
  <td align="center"><a href="./Design_Tutorials/02_Versal_DFX/README.md">Versal Custom DFX Platform Creation Tutorial</a></td>
  <td>Versal AI Core and Versal AI Edge</td>
  <td>VCK190 and VEK280</td>
  <td>DFX</td>
  <td>Vivado &<br>Makefile</td>
  <td>
    <b>Highlights</b>: DFX design with one reconfigurable partition and two reconfigurable modules (vadd and AI Engine).
      <ul>
        <li><b>Hardware design</b>: Static, reconfigurable partition and abstract XSAs.</li>
        <li><b>Verification</b>: Hardware emulation and board.</li>
      </ul>
  </td>
 </tr>

 <tr>
  <td align="center"><a href="./Design_Tutorials/03_Versal_Seg_Conf/README.md">Versal Segmented Configuration Tutorial</a></td>
  <td>Versal AI Edge Gen2 and Versal RF Series</td>
  <td>VEK385 and VRK160</td>
  <td>Segmented configuration</td>
  <td>Vivado &<br>Makefile</td>
  <td>
    <b>Highlights</b>: Segmented configuration: <code>BOOT.bin</code> holds the PS part, and the PL and AI Engine part is loaded at run time.
      <ul>
        <li><b>Hardware design</b>: Base and extensible parts in Vivado.</li>
        <li><b>Verification</b>: AI Engine and PL application in hardware emulation and on the board.</li>
      </ul>
  </td>
 </tr>


</table>

### Feature Tutorials

These tutorials illustrate various platform features and how you can incorporate them into your own custom platforms.

<table style="width:100%">
 <tr>
  <th width="21%" align="center"><b>Tutorial</b></td>
  <th width="8%" align="center"><b>Device Family</b></td>
  <th width="8%" align="center"><b>Board</b></td>
  <th width="6%" align="center"><b>Platform Type</b></td>
  <th width="12%" align="center"><b>IDE Flow</b></td>
  <th width="45%" align="center"><b>Design Target</b></td>
 </tr>
 <tr>
 <td align="center"><a href="./Feature_Tutorials/01_platform_creation_streaming_ip/">Incorporating Stream Interfaces</a></td>
  <td>Generic, but using Versal AI Core as example</td>
  <td>VCK190</td>
  <td>Flat</td>
  <td>Vivado &<br>Vitis IDE</td>
  <td>
      <b>Highlights</b>:
      <ul>
        <li>Adding custom IP into the platform hardware</li>
        <li>Using AXI Stream IP in platform and kernel</li>
      </ul>
  </td>
 </tr>
 <tr>
    <td align="center"><a href="./Feature_Tutorials/02_petalinux_customization/">PetaLinux Building and System Customization</a></td>
    <td>ZYNQ UltraScale+ MPSoC and Versal AI Core</td>
    <td>ZCU104 and VCK190</td>
    <td>Flat</td>
    <td>Vivado &<br>Vitis IDE</td>
    <td>
      <b>Highlights</b>: Customize the software components with PetaLinux
    </td>
  </tr> 
  <tr>
    <td align="center"><a href="./Feature_Tutorials/03_Vitis_Export_To_Vivado/">Hardware Design Fast Iteration with Vitis Export to Vivado</a></td>
    <td>Versal AI Core</td>
    <td>VCK190</td>
    <td>Block Design Container</td>
    <td>Vivado &<br>Vitis IDE</td>
    <td>
      <b>Highlights</b>:
      <ul>
        <li>Skip creating the platform before v++ linking</li>
        <li>Using Vivado to do design implementation and timing closure</li>
        <li>Fast iteration for hardware design</li>
      </ul>
    </td>
  </tr>  
  <tr>
    <td align="center"><a href="./Feature_Tutorials/04_platform_validation/">Hardware Design Validation</a></td>
    <td>Versal AI Core</td>
    <td>VCK190</td>
    <td>Flat & Block Design Container</td>
    <td>Vivado &<br>Vitis IDE</td>
    <td>
      <b>Highlights</b>:
      <ul>
        <li>Link kernel with XSA directly</li>
        <li>Validation against hardware platform interfaces</li>
        <li>Validate the hardware design with bare-metal application</li>
      </ul>
    </td>
  </tr>
</table>

## Abbreviation

- **XSA**   : Vivado exported archive file that contains hardware information required for Vitis and EDF
- **DFX**   ：Dynamic Function eXchange
- **SOM**   : System-on-Modules
- **DTB**   : Device Tree Binary
- **DTBO**  : Device Tree Binary Overlay




<p class="sphinxhide" align="center"><sub>Copyright © 2020–2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
