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

# Iteration Guidelines

Iterate in the following order. Each change only needs the steps after the one you changed.

1. **Hardware updates** (Vivado design, `board.tcl`)
   - Edit the design options in `ref_files/boards/<board>/board.tcl` or the scripts in `step1_hw`.
   - Rebuild with `make clean BOARD=<board>` followed by `make step1 BOARD=<board>`. This regenerates all XSAs and the boot metadata archive.
   - Rebuild the applications of [Step 2](step2.md). The makefiles rebuild the kernels, the link and the package when an XSA changes.

2. **Boot component updates**
   - Boot components come from the boot metadata archive. To use other components, point `EDF_BOOT_COMP` to them, remove `build/<board>/vivado/metadata.bma` and rebuild Step 1 (see [Step 1](step1.md)).
   - Rebuild the applications of Step 2 so that `v++ --package` creates a new `BOOT.bin`.

3. **Application updates**
   - Host code: rebuild the application and copy the new executable to the board.
   - Kernel code: rebuild the kernel, link and package, then copy the new partial `.xclbin` (and `.dtbo`) to the board. The static design and `BOOT.bin` do not change.
   - Run `make clean BOARD=<board>` in `step2_validate` to start the application builds from scratch.

<p class="sphinxhide" align="center"><sub>Copyright © 2020–2026 Advanced Micro Devices, Inc.</sub></p>
