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

# Versal Platform Creation with Custom IP

***Version: Vitis 2026.2***

This tutorial explains how to add custom IPs into a Versal™ adaptive SoC platform. This tutorial is an 'add-on' to the basic [Versal platform creation tutorial](../../Design_Tutorials/03_Edge_VCK190/README.md). Therefore, for each step, there is a pointer to the corresponding part of that tutorial, as required.

This tutorial targets the Versal board.

## Overview

The tutorial is structured as follows:
- [Versal Platform Creation with Custom IP](#versal-platform-creation-with-custom-ip)
  - [Overview](#overview)
    - [Step 1: Create a Hardware Platform](#step-1-create-a-hardware-platform)
    - [Step 2: Add Custom IP into the Block Design](#step-2-add-custom-ip-into-the-block-design)
    - [Step 3: Prepare the Boot Metadata Archive (BMA) and Re-export the Extensible XSAs](#step-3-prepare-the-boot-metadata-archive-bma-and-re-export-the-extensible-xsas)
    - [Step 4: Test the Extensible XSA](#step-4-test-the-extensible-xsa)
  - [Fast Track](#fast-track)
    - [Support](#support)

### Step 1: Create a Hardware Platform

In this tutorial, you use the prebuilt example design for Versal to build the hardware platform. This method saves time instead of manually creating the IP integrator block design.

Follow the instructions in [Versal platform creation tutorial-Step1](../../Design_Tutorials/03_Edge_VCK190/step1.md). You may skip the optional steps.


### Step 2: Add Custom IP into the Block Design

In this step, you add a DDS compiler IP into the platform design that you created in the last step. The DDS compiler IP is provided in the AMD IP catalog in the Vivado Design Suite. For more details, see [PG141](https://www.xilinx.com/support/documentation/ip_documentation/dds_compiler/v6_0/pg141-dds-compiler.pdf). Because it is a publicly available IP, it supports simulation inherently. If you want to add your own IP cores, you must provide simulation models to support simulation.

1. Reopen the system block design that was created in last step if you have already closed it.

2. Click the **Add IP** (plus icon) button and search for **dds**. Double click the DDS compiler IP to add it to the canvas.

   ![missing image](images/addip.png)

3. Configure the DDS IP as follows. Be aware that some of the settings are not a hard requirement and are just for the purpose of this design. The only hard requirement is that there is only a single AXI4-Stream interface for this IP and therefore the phase output port is disabled.

    a. Configuration Tab Settings:

    ![missing image](images/dds_config.png)

    b. Implementation Tab Settings:

    ![missing image](images/dds_impl.png)

    c. Detailed Implementation Tab Settings:

    Keep the default settings for this page.

    d. Output Frequency Tab Settings:

    You can adjust the frequency value but keep the sample rate in mind. The clocking rate is 300 MHz. If there are too few samples within one cycle, the sine wave cannot be sampled correctly.

    ![missing image](images/dds_freq.png)

4. Exit the configuration page and connect the `aclk` port to the `clk_out1` signal of clocking wizard.

5. Now the block design should look like the following:

  ![missing image](images/212_ipi_fully_connection_dds.png)

6. Open up platform setup window and enable the M_AXIS_DATA port. Set the SP Tag to `AXIS` - this will be used by the Vitis™ linker to connect to the accelerator.

  ![missing image](images/dds_if.png)  

7. Regenerate the block design output products.

8. Export the hardware platform. In the platform type selection page, choose **Hardware and hardware emulation** so that you get both a hardware XSA (`custom_hardware_platform_hw.xsa`) and a hardware-emulation XSA (`custom_hardware_platform_hwemu.xsa`). You export them again in step 3, after the boot metadata archive is added.


### Step 3: Prepare the Boot Metadata Archive (BMA) and Re-export the Extensible XSAs

From 2026.2 the Versal platforms are EDF (Yocto based) platforms, and you do **not** create a Vitis platform component or an XPFM. `v++` takes the extensible XSAs that you export from Vivado directly. The boot components that `v++ --package` needs reach it through a *boot metadata archive* (BMA, `metadata.bma`) that you import into the Vivado project, so that it is embedded in both XSAs.

1. Download the EDF Yocto artifacts (see [Fast Track](#fast-track) for the list) and locate the boot-artifacts package `<yocto_artifacts>/versal-vck190-multidomain_packagegroup-boot-artifacts/`. It contains a `boot.bin-extracted/` folder.

2. Build the archive from two parts. Both are required:

   | Part | Source |
   | --- | --- |
   | Board metadata: `bma.json`, `versal-vck190-reva.dtsi`, `vck190-linux-overlay.yaml`, `versal-linux-only-base.yaml`, `include/` | `ref_files/zocl_dtsi_extracted/` in this tutorial |
   | `boot.bin-extracted/` *(as a subdirectory)* | `<yocto_artifacts>/versal-vck190-multidomain_packagegroup-boot-artifacts/` |

   ```bash
   cp -r <tutorial>/ref_files/zocl_dtsi_extracted .
   cp -r <yocto_artifacts>/versal-vck190-multidomain_packagegroup-boot-artifacts/boot.bin-extracted zocl_dtsi_extracted/
   (cd zocl_dtsi_extracted && zip -r ../metadata.bma .)
   ```

   > **Note:** `boot.bin-extracted/` must stay a *subdirectory* of the archive. If it is flattened, or the board metadata is missing, `v++` skips `BOOT.BIN` with only a warning (`[v++ 82-12113] Failed to generate BOOT.bin`), and the application later fails on the target with `No such device with index '0'`.

3. In the Vivado Tcl console, import the archive into the project and export both extensible XSAs again:

   ```tcl
   import_files -norecurse ./metadata.bma
   write_hw_platform -force ./custom_hardware_platform_hw.xsa
   write_hw_platform -hw_emu -force ./custom_hardware_platform_hwemu.xsa
   ```

4. Check that the archive is embedded in the XSAs:

   ```bash
   unzip -l custom_hardware_platform_hw.xsa | grep metadata.bma
   unzip -l custom_hardware_platform_hwemu.xsa | grep metadata.bma
   ```

The scripted equivalent of steps 1 to 3 is `ref_files/run.tcl`, run by `make hw`.


### Step 4: Test the Extensible XSA

In this step, you build a simple `vadd` application directly from the extensible XSA and run hardware emulation to test the design. Follow the instructions of Application1 in [Versal platform creation tutorial-Step3](../../Design_Tutorials/03_Edge_VCK190/step3.md) along with the following modifications. No Vitis platform or XPFM is involved, so use these settings in place of the platform selection described there:

- On the hardware page of the project creation wizard, select **Hardware Design (XSA)** instead of a platform, and browse to the **hardware-emulation** XSA from step 3: `custom_hardware_platform_hwemu.xsa`. Select the XSA that matches the target you build: `..._hwemu.xsa` for hardware emulation and `..._hw.xsa` for hardware.
- Leave **Kernel Image** and **Root FS** empty. Under EDF they come from the Yocto disk image, not from the application package.
- Set **Sysroot** to `<yocto_artifacts>/amd-cortexa72-common_meta-edf-app-sdk/sdk/sysroots/cortexa72-cortexa53-amd-linux`.
- Pass the BMA to the package step. In the `vadd` system project, open **Settings** → `package.cfg`, and add the following under the `[package]` section. It is the same as the `--package.bma` option of the `v++ --package` command line:

  ```
  bma=<path-to>/metadata.bma
  ```

  Without it, `v++` may skip `BOOT.bin` and the application fails on the target with `No such device with index '0'`.

After creating the `vadd` system project, make the following changes.

1. Open up the `vadd.cpp` file under the `src` folder of the `vadd_vadd` HLS kernel component. Add the following header files at the beginning of this file. These are used to support the AXIS data type and HLS stream data type.

```
#include "ap_int.h"
#include "ap_axi_sdata.h"
```
2. Define a type named `pkt` before the kernel function definition.

```
typedef ap_axis<15, 0, 0, 0> pkt;
```

3. In this design, the data from the DDS IP is not processed. It is only passed on to the DDR. To do that, add a function similar to the following:

```
static void dss_process( int *wave, hls::stream<pkt> &s_in) {
    for (int i = 0; i < 1024; i++) 
    {
        #pragma HLS PIPELINE II = 1
        pkt value = s_in.read();
        wave[i] = value.data;
    }
}
```

4. Add two ports into the top level function. The `dds_in` port is an AXI4-Stream type and the `wave_out` port is an AXI-MM type.

```
void vadd(uint32_t* in1, uint32_t* in2, uint32_t* out, int size, int *wave_out, hls::stream<pkt> &dds_in) 
```

5. Declare the two ports added in step4 in the `vadd` function.

```
#pragma HLS INTERFACE m_axi port = wave_out bundle = gmem2
#pragma HLS INTERFACE axis port = dds_in
```

6. Add one line to call the `dss_process` function in the `vadd` function.

```
dss_process(wave_out,dds_in);
```

Now the kernel code modification is complete. Save your work and close the file.

> Note: For the complete modification code reference on the  `vadd` kernel, see [kernel code modifications](./code_modification_guide/kernel_modifications.md).


5. To direct the Vitis linker to correctly link the kernel's AXI stream port with the corresponding interface of the platform, add the following lines to the link configuration file of the `vadd` component, `hw_link/vadd-link.cfg`, in the Vitis Unified IDE.

```
[connectivity]
nk=vadd:1:vadd_1
stream_connect = AXIS:vadd_1.dds_in
```

The `nk` option sets the number of compute units of the `vadd` kernel and names the instance `vadd_1`. The `stream_connect` option refers to the kernel through this instance name, so the two lines must use the same name.

The `stream_connect` command indicates the connections between two AXI4-Stream ports. The name before the colon must be the master interface while the latter is the name of the slave interface. In this design, the AXIS sptag from platform represents the AXI master side therefore we put it in the front. Here you just need to specify the `sptag` that was defined in the platform setup of the block design (step 2) and the Vitis linker detects it automatically.

The link configuration file is listed under **Sources** > `hw_link` of the `vadd` link component in the Vitis Explorer. Open it and add the `[connectivity]` section as shown below. The linker picks the file up automatically, so no further setting is needed.

  ![missing image](images/212_config_file.png)

6. Now modify the host code to read back the data from the DDR. Open up the `vadd.cpp` file under the `src` folder of the `vadd` project and modify the following items.

    a.  Add header files.

    ```
    #include "ap_int.h"
    #include <stdio.h>
    ```

    b. Create a new `cl_mem buffer` for the DDS output data.

    ```
    cl::Buffer buffer_waveout(context, CL_MEM_WRITE_ONLY, 1024*sizeof(int));
    ```

    c. Bond the buffer with the kernel.

    ```
    krnl_vector_add.setArg(narg++,buffer_waveout);
    ```

    d. Map the host buffer with the device buffer.

    ```
    int *ptr_waveout = (int *) q.enqueueMapBuffer (buffer_waveout , CL_TRUE , CL_MAP_READ , 0, 1024*sizeof(int));
    ```

    e. Read the data from the DDR.  

    ```
    q.enqueueMigrateMemObjects({buffer_waveout},CL_MIGRATE_MEM_OBJECT_HOST);
    ```

    f. Save the data into a file. The data is left shifted by 17 bits because the DDS compiler IP output is 16-bit signed data and the host buffer 32-bit integer data. This is to remove the extra signed bits and keep the actual payload data.

    ```
     FILE *fp_dout;
     fp_dout=fopen("wave_out.txt","w");

     for (int i = 0; i < 1024; i++) {
       fprintf(fp_dout,"%d\n",ptr_waveout[i]<<17);
     }

     fclose(fp_dout);
    ```

    g. Unmap the buffer.

     ```
     q.enqueueUnmapMemObject(buffer_waveout , ptr_waveout);
     ```

    > Note: For the complete modification code reference on the `vadd` host application, see [host code modifications](./code_modification_guide/host_modifications.md).

7. Now run emulation on the modified `vadd` application. Follow the instructions in [Versal platform creation tutorial-Step3 Emulation](../../Design_Tutorials/03_Edge_VCK190/step3.md#optional-test-the-application-on-hardware-emulation).

  Under the EDF flow, emulation boots the EDF rootfs WIC image under QEMU instead of an `sd_card.img` assembled by `v++`. The application, xclbin and run script are injected into the WIC with `wic cp`, and QEMU is driven by the EDF `combined.qemuboot.conf`. The scripted flow in [Fast Track](#fast-track) does all of this; log in as `amd-edf` / `amd-edf`.

8. After the 'Test Passed' pop-up appears in the console window, copy the generated `wave_out.txt` file from the QEMU target. First, launch the XSCT console window from `AMD` menu if you have not already done so.

  Connect to the `tcf` target using the following command:

  ```
  connect -host 127.0.0.1 -port 1440
  ```

  Copy the `wave_out.txt` file from the `tcf` target to the host machine using the following command:

  ```
  tfile copy -to-host /media/wave_out.txt $(YOUR_DIR)/wave_out.txt
  ```

  > Note: Under the EDF flow the application runs from `/media`, where the rootfs partition `/dev/mmcblk0p2` is mounted, rather than from the `/run/media/mmcblk0p1` FAT partition used by the older PetaLinux SD-card image.

  The wave_out.txt file will be copied over to $(YOUR_DIR). Choose a tool to plot the data. A possible option is the tool `gnuplot` which is an open source tool and easy to use it to print out the sine wave.

  ![missing image](images/sinewave.png)

## Fast Track

Scripts are provided to re-create the project end to end.

This flow uses the **Embedded Development Framework (EDF)** Yocto artifacts rather than the legacy PetaLinux common image. Download them from the [AMD downloads page](https://www.xilinx.com/support/download.html) and extract them into a single directory, referred to below as `<path/to/yocto_artifacts/>`. That directory is expected to contain at least:

```
amd-cortexa72-common_meta-edf-app-sdk/        # application SDK (sysroot)
amd-cortexa72-common_edf-platform-disk-image/ # rootfs WIC image
amd-cortexa72-common_vck190_qemu_prebuilt/    # QEMU prebuilt boot artifacts
versal-vck190-multidomain_packagegroup-boot-artifacts/   # boot.bin-extracted/, Image
```

1. Run build

  ```bash
  # cd to the step directory, e.g.
  cd ref_files/
  make all YOCTO_ARTIFACTS=<path/to/yocto_artifacts/>
  ```

  This builds the Vivado design, exports the extensible XSAs with the embedded BMA, and builds and runs the vadd application in hardware emulation directly from the hardware-emulation XSA. No Vitis platform or XPFM is created.

  ```bash
  make sd_card YOCTO_ARTIFACTS=<path/to/yocto_artifacts/>
  ```

  This builds the same design for the `hw` target and packages it for the board.

2. To clean the generated files, please run

  ```bash
  make clean        # remove build outputs, keep the Vivado project and the XSAs
  make ultraclean   # also remove build/ and the staged sample sources
  ```

### About the EDF flow

Starting in 2026.2 the Versal platforms are EDF (Yocto based) platforms. The boot chain (`BOOT.BIN`, `Image`, the device tree including the `zocl` node, and the rootfs) comes from the EDF image instead of a PetaLinux common image plus a platform-generated DTB. Two consequences are visible in `ref_files/`:

- **`makefile_vadd`** builds the application directly from the extensible XSAs, with no Vitis platform component and no XPFM. `v++ -c` and `v++ -l` take the XSA that matches the build target as `--platform`: the hardware-emulation XSA for `hw_emu` and the hardware XSA for `hw`. A bare XSA is validated against the requested target, so passing the hardware XSA to a `hw_emu` build fails with `[v++ 60-2453] This platform does not support the 'hw_emu' target`. `v++ -p` takes no `--platform`: it packages the linked XSA with `-s -f` and receives the archive with `--package.bma`.

- **`run.tcl`** embeds a *boot-metadata archive* (`metadata.bma`) in the hardware XSA. It is built from two parts, and both are required:

  | Part | Source |
  | --- | --- |
  | `bma.json`, `versal-vck190-reva.dtsi`, `vck190-linux-overlay.yaml`, `versal-linux-only-base.yaml`, `include/` | checked in under `ref_files/zocl_dtsi_extracted/` |
  | `boot.bin-extracted/` *(subdirectory)* | `$YOCTO_ARTIFACTS/versal-vck190-multidomain_packagegroup-boot-artifacts/` |

  `v++ --package` reads that archive (passed with `--package.bma`), substitutes this design's PDI and its generated device tree for the EDF reference design's placeholders, and runs `bootgen` to produce `BOOT.BIN`. The overlay YAML is what makes the generated device tree contain a `zyxclmm_drm` (`xlnx,zocl-versal`) node, so `zocl` binds and XRT finds the device.

  > **Note:** `boot.bin-extracted/` must stay a *subdirectory* of the archive. If it is flattened, or the board metadata is missing, `v++` skips `BOOT.BIN` with only a warning —
  > `[v++ 82-12113] Failed to generate BOOT.bin: A required data directory does not exist in bma from XSA`
  > — the board then boots the generic EDF `BOOT.BIN`, whose device tree has no `zocl` node, and the application fails with `No such device with index '0'`.

### Support

GitHub issues will be used for tracking requests and bugs. For questions go to [forums.xilinx.com](https://support.xilinx.com).


<p class="sphinxhide" align="center"><sub>Copyright © 2020–2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
