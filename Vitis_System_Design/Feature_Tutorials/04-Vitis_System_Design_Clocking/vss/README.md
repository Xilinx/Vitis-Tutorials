<table class="sphinxhide" style="width:100%;">
  <tr>
    <td align="center">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/logo-white-text.png">
        <img alt="AMD logo" src="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/xilinx-logo.png" width="30%">
      </picture>
      <h1>AMD Vitis™ System Design Tutorials</h1>
      <a href="https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vitis.html">See Vitis™ Development Environment on amd.com</a>
    </td>
  </tr>
</table>


# Preparing Vitis Subsystem components and building a VSS deliverable


## VSS design description
This tutorial reuses blocks from [06-versal-system-design-clocking-tutorial](https://github.com/Xilinx/Vitis-Tutorials/tree/2026.1/AI_Engine_Development/AIE/Feature_Tutorials/06-versal-system-design-clocking-tutorial).
From that design, the polar clip and AI Engine graph are moved into the Vitis Subsystem. For design details, check out the descriptions from the previous design.

Components used for the VSS region:
| Component                        | Type   | Description
| ---------------------------------|--------|-------------------------------------------------
| [polar_clip](./ip/polar_clip/)  | HLS    | Polar clip HLS kernel
| [aie](./ip/aie/)        | AIE    | AI Engine graph consisting of a interpolator filter and a classifier kernel


 - [Return to top](../README.md)


<p class="sphinxhide" align="center"><sub>Copyright © 2020–2026 Advanced Micro Devices, Inc</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
