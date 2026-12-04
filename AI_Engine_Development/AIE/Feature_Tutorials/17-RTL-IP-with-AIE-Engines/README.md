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

# Using RTL IP with AI Engines

***Version: Vitis 2026.2***

## Introduction

This tutorial demonstrates the following features of the Vitis™ unified software platform flow:

1. Reusing an AXI-based **RTL** IP.
2. Controlling the platform, and converting an RTL IP to a kernel for integration to the platform.

**IMPORTANT**: Before you begin make sure you have installed the Vitis 2026.2 software. The Vitis release includes the embedded base platforms, including the VCK190 EDF base platform (`vck190_base`). This is the Embedded Development Framework (EDF) platform which is Yocto based.

You must acquire the EDF artifacts for VCK190 (2026.2) from the EDF download page or the secure site. These artifacts provide the cross-compilation SDK sysroot and the Linux disk image used for packaging and emulation.

Before starting, run the following steps:

1. Go to the directory where you have unzipped the EDF artifacts and set `YOCTO_ARTIFACTS` to that directory.
2. Decompress the VCK190 platform disk image into a directory you can write to (the artifacts directory is often read-only):

    ```bash
    mkdir -p $HOME/edf
    xz -dkc $YOCTO_ARTIFACTS/versal-vck190-multidomain_edf-platform-disk-image/edf-platform-disk-image-amd-cortexa72-common+versal-vck190-multidomain.rootfs.wic.xz > $HOME/edf/edf-platform-disk-image-amd-cortexa72-common+versal-vck190-multidomain.rootfs.wic
    ```

3. In a Bash shell run the `$YOCTO_ARTIFACTS/amd-cortexa72-common_meta-edf-app-sdk/sdk/environment-setup-cortexa72-cortexa53-amd-linux` script. This script sets up the `SDKTARGETSYSROOT` and `CXX` variables.
4. Set your `ROOTFS` environment variable to the absolute path of the decompressed `.wic` disk image from step 2:

    ```bash
    export ROOTFS=$HOME/edf/edf-platform-disk-image-amd-cortexa72-common+versal-vck190-multidomain.rootfs.wic
    ```

    If `ROOTFS` is not set, `make package` decompresses the image from `YOCTO_ARTIFACTS` into the tutorial's `edf/` directory on first use.
5. Set up your `PLATFORM_REPO_PATHS` (or use the `PLATFORM` variable) to point to `$XILINX_VITIS/base_platforms/vck190_base/vck190_base.xpfm`.

This tutorial targets the VCK190 production board for the 2026.2 version.

## Objectives

In this tutorial you will learn:

* How to create a custom RTL kernel for the fabric and connect it to the ADF graph.
* How to modify the ADF graph code to define PLIO between AIE and RTL kernels.

## Tutorial Overview

**Step 1**: Create custom RTL kernels with the Vivado&trade; Design Suite.

**Step 2**: Create HLS kernels with Vitis&trade; compiler.

**Step 3**: Interface ADF graph to Programmable Logic.

**Step 4**: Build XCLBIN.

**Step 5**: Build Host Application.

**Step 6**: Package.

**Step 7**: Run Emulation.

The design that will be used is shown in the following figure:

![System Diagram](./images/system_diagram.png)

|Kernel|Type|Comment|
|  ---  |  ---  |  ---  |
|MM2S|HLS|Memory Map to Stream HLS kernel to feed input data from DDR to AI Engine interpolator kernel via a PL DMA.|
|Interpolator|AI Engine|Half-band 2x up-sampling FIR filter with 16 coefficients. Its input and output are cint16 window interfaces and the input interface has a 16 sample margin. |
|Polar_clip|RTL Engine| Determines the magnitude of the complex input vector and clips the output magnitude if it is greater than a threshold. The polar_clip has a single input stream of complex 16-bit samples, and a single output stream whose underlying samples are also complex 16-bit elements.|
|Classifier |AI Engine|This kernel determines the quadrant of the complex input vector and outputs a single real value depending which quadrant. The input interface is a cint16 stream and the output is a int32 window.  |
|S2MM|HLS|Stream to Memory Map HLS kernel to feed output result data from AI Engine classifier kernel to DDR via a PL DMA.|


## Step 1 - Create custom RTL kernels with the Vivado Design Suite

Package your RTL code as a Vivado IP and generate a Vitis RTL kernel.

1. Open the `polar_clip_rtl_kernel.tcl` file.
2. This Tcl script creates an IP following the Vivado IP Packaging flow as described in the [Creating and Packaging Custom IP User Guide (UG1118)](https://docs.amd.com/r/en-US/ug1118-vivado-creating-packaging-custom-ip/Creating-and-Packaging-Custom-IP).

    Note the following points:

    * The script creates a Vivado Design Suite project; this is required to create any IP because all source and constraint files need to be local to the IP.
    * Lines 34 and 35 are used to associate the correct clock pins to the interfaces. This is required for the Vitis compiler which links those interfaces to the platform clocking.

        ```tcl
        ipx::associate_bus_interfaces -busif in_sample -clock ap_clk [ipx::current_core]
        ipx::associate_bus_interfaces -busif out_sample -clock ap_clk [ipx::current_core]
        ```
    * On lines 38 and 39 the `FREQ_HZ` bus parameter is removed. This parameter is used in Vivado IP integrator to ensure correct association of the clock interface. The Vitis compiler sets this during the compilation process, and having it set in the IP may cause the compiler to incorrectly link the clocks.

        ```tcl
        ipx::remove_bus_parameter FREQ_HZ [ipx::get_bus_interfaces in_sample -of_objects [ipx::current_core]]
        ipx::remove_bus_parameter FREQ_HZ [ipx::get_bus_interfaces out_sample -of_objects [ipx::current_core]]
        ```

    * At the end of the script notice the `package_xo` command. This command analyzes the newly created IP to make sure it contains the proper AXI interfaces. It then creates the XO file in the same location as the IP repository. A key function used in this command is the `-output_kernel_xml`. The `kernel.xml` file is key to the RTL kernel as it describes to the Vitis tool how the kernel should be controlled. You can find more information on [RTL kernels and their requirements](https://docs.amd.com/r/en-US/ug1701-vitis-accelerated-embedded/Packaging-the-RTL-Code-as-a-Vitis-XO).

        ```tcl
        package_xo -kernel_name $kernelName \
            -ctrl_protocol ap_ctrl_none \
            -ip_directory [pwd]/ip_repo/$kernelName \
            -xo_path [pwd]/ip_repo/${kernelName}.xo \
            -force -output_kernel_xml [pwd]/ip_repo/kernel_${kernelName}_auto.xml
        ```

3. To complete this step run the following command:

    ```bash
    vivado -source polar_clip_rtl_kernel.tcl -mode batch
    ```

    or

    ```bash
    make polar_clip.xo
    ```

## Step 2 - Create HLS kernels with Vitis compiler
The `mm2s` and `s2mm` are HLS-based kernels that the Vitis compiler packages into XO files. 

To build these kernels run the following commands:

```bash
v++ -c --platform <path_to_platform/platform.xpfm> -k mm2s pl_kernels/mm2s.cpp -o pl_kernels/mm2s.xo
v++ -c --platform <path_to_platform/platform.xpfm> -k s2mm pl_kernels/s2mm.cpp -o pl_kernels/s2mm.xo
```

or

```bash
make kernels
```

## Step 3 - Interface ADF graph to Programmable Logic
To interface the ADF graph to the `polar_clip` RTL kernel and the `mm2s` and `s2mm` HLS kernels, you must add connections between PLIOs and the corresponding PL kernels IOs.

1. The following `graph.h` shows how to connect to the RTL kernel.

    ```cpp
      adf::source(interpolator) = "kernels/interpolators/hb27_2i.cc";
      adf::source(classify)    = "kernels/classifiers/classify.cc";
      
      //Input PLIO object that specifies the file containing input data
      in = adf::input_plio::create("DataIn1", adf::plio_32_bits,"data/input.txt");
      clip_out = adf::input_plio::create("clip_out", adf::plio_32_bits,"data/input2.txt");
      
      //Output PLIO object that specifies the file containing output data
      out = adf::output_plio::create("DataOut1",adf::plio_32_bits, "data/output.txt");
      clip_in = adf::output_plio::create("clip_in",adf::plio_32_bits, "data/output1.txt");

      connect(in.out[0], interpolator.in[0]);
      connect(interpolator.out[0], clip_in.in[0]);
      connect(clip_out.out[0], classify.in[0]);
      connect(classify.out[0],out.in[0]);

    ```

2. Note the following:
   * Two additional `PLIO` objects `clip_in` and `clip_out` are added. These hook up to the `polar_clip` RTL kernel.
   * There are additional net objects to hook up the RTL kernel to the rest of the platform object.

For more information on RTL kernels in the AI Engine see: [Integrating AIE and PL Components](https://docs.amd.com/r/en-US/ug1701-vitis-accelerated-embedded/Integrating-AIE-and-PL-Components).

3. Compile the graph using the following command:

   ```bash
   v++ --mode aie -c  --target=hw --include="/include" --include="./aie" --include="./data" --include="./aie/kernels" --include="./"  --aie.workdir=./Work --platform=${XILINX_VITIS}/base_platforms/vck190_base/vck190_base.xpfm aie/graph.cpp
   ```

   or

   ```bash
   make aie
   ```

## Step 4 - Build XCLBIN
Check the `system.cfg` file, which determines connectivity.

1. Open the `system.cfg` file and review the `sc` (stream connectivity) options and note that there are two lines specific to the `polar_clip` kernel. The names of the interfaces are the same as defined previously in the code snippet for the `graph.h` file where the first parameter of the PLIO object is instantiated.

    ```yaml
    [connectivity]
    sc=mm2s.s:ai_engine_0.DataIn1
    sc=ai_engine_0.clip_in:polar_clip.in_sample
    sc=polar_clip.out_sample:ai_engine_0.clip_out
    sc=ai_engine_0.DataOut1:s2mm.s
   ```
2. Close `system.cfg`.
3. Build the emulation design using the following command:

    ```bash
    v++ -l --platform ${XILINX_VITIS}/base_platforms/vck190_base/vck190_base.xpfm pl_kernels/s2mm.xo pl_kernels/mm2s.xo ip_repo/polar_clip.xo libadf.a -t hw_emu --save-temps -g --config system.cfg -o tutorial.xsa
    ```

    or

   ```bash
   make xclbin
   ```

## Step 5 - Build Host Application
Make sure the `SYSROOT` path is set.

Build the host application. Source the SDK environment script first (it sets `SDKTARGETSYSROOT`), then run these commands from the `sw` directory, where `host.cpp` is located:

```bash
cd sw
aarch64-linux-gnu-g++ -Wall -c -std=c++17 -Wno-int-to-pointer-cast \
    --sysroot=${SDKTARGETSYSROOT}  \
    -I${SDKTARGETSYSROOT}/usr/include/xrt \
    -I${SDKTARGETSYSROOT}/usr/include \
    -o host.o host.cpp
aarch64-linux-gnu-g++ *.o -lxrt_coreutil \
    --sysroot=${SDKTARGETSYSROOT} \
    -std=c++17 -o host.exe
```

or

```bash
make host
```

## Step 6 - Package
When packaging the design, make sure that the `rootfs` points to the decompressed EDF VCK190 disk image (`.wic`) from the EDF artifacts, and that `platform` points to the `vck190_base` platform. If these items are not correct, packaging can throw an error, or, if it does package, then the emulation will malfunction.

To package the design run:

```bash
cd ./sw
v++ -p -t hw_emu \
    -f ${XILINX_VITIS}/base_platforms/vck190_base/vck190_base.xpfm \
    --package.rootfs=${ROOTFS} \
    --package.image_format=ext4 \
    --package.boot_mode=sd \
    --package.defer_aie_run \
    --package.sd_file embedded_exec.sh \
    --package.sd_file host.exe ../tutorial.xsa ../libadf.a
cd ..
```

Note: in Vitis 2026.2 the `package.rootfs`, `package.image_format`, `package.boot_mode`, and `package.sd_file` options are marked deprecated. The EDF platform handles SD card generation through the EDF/Yocto flow. These options still work for this tutorial, and the warnings do not stop packaging.

or

```bash
make package
```

## Step 7 - Run Emulation
After packaging, everything is ready to run emulation or to run on hardware.

1. To run emulation use the following command:

    ```bash
    make run_emu
    ```

    or

    ```bash
    cd ./sw
    ./launch_hw_emu.sh
    cd ..
    ```

When launched, use the Linux prompt to run the design.

2. Execute the following command when the emulated Linux prompt displays:


    ```bash
    ./host.exe a.xclbin
    ```

You should see an output displaying **TEST PASSED**. When this is shown, run the keyboard command: `Ctrl+A x` to end the QEMU instance.

### To View Emulation Waveforms
The following image shows a debug waveform to show the data movement through the system. The general flow of data is as follows:

* Data goes from DDR memory to the AI Engine through the `mm2s` kernel.
* The ADF graph processes the data and sends data to the `polar_clip` kernel.
* The `polar_clip` kernel processes data and sends it back to the ADF graph.
* The AI Engine sends the resulting graph output to the `s2mm` kernel to store in DDR memory.

![xsim block diagram](./images/block_diagram.png)

![xsim waveform](./images/xsim_waveform.png)

1. Launch the emulation from the `sw` directory with `./launch_hw_emu.sh -g` command. The `-g` option tells the script to launch the Vivado Simulator (`xsim`) Waveform GUI as shown in the preceding image.
2. When the GUI opens up, add waveforms to the waveform viewer or you can use the existing `.wcfg` file in the repo by selecting **File > Simulation Waveform > Open Configuration**, locate the `custom.wcfg`, and click **OK**.
3. Click **Run > Run All** or **F3**.

### Summary

This tutorial shows how to:
* Create a custom RTL kernel from a Vivado IP.
* Modify the ADF graph to handle more PLIO interfacing.
* Build and execute the design in emulation.


<p class="sphinxhide" align="center"><sub>Copyright © 2020–2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/corporate/copyright">Terms and Conditions</a></sup></p>
