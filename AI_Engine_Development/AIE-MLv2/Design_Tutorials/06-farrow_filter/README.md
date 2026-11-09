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

# Migrating Fractional Delay Farrow Filter from AIE-ML to AIE-ML v2 Architecture

***Version: Vitis 2026.2***

## Introduction

The *Fractional Delay Farrow Filter* design already exists for the AIE and AIE-ML architectures. This tutorial shows you how to migrate the global memory input/output (GMIO)-based design from the AIE-ML architecture to the AIE-ML v2 architecture.

A fractional delay filter is a common digital signal processing (DSP) algorithm used in many applications, including digital receivers in modems, for timing synchronization.

Before porting to the AIE-ML v2 architecture, learn the Farrow Filter and its implementation details with the AIE architecture.

Study the tutorial **[Fractional Delay Farrow Filter Targeting AIE Architecture](../../../AIE/Design_Tutorials/15-farrow_filter/README.md)** to understand the following:

1. What is a farrow filter?
2. Requirements and AIE system partitioning
3. AI Engine implementation and optimization

Review **[Migrating Fractional Delay Farrow Filter from AIE to AIE-ML Architecture](../../../AIE-ML/Design_Tutorials/06-farrow_filter/README.md)**  to learn migration methods. Port the GMIO-based farrow filter design from the AIE-ML tutorial to the AIE-ML v2 architecture.

The GMIO-based farrow filter design from AIE-ML makes use of the GMIO ports. A GMIO port attribute creates external memory‑mapped connections to or from global memory. These connections link AI Engine kernels to logical global memory ports within a hardware platform design. To learn more about how to implement the GMIO interface, review the kernel written in the graph and test bench (`farrow_graph.h` and `farrow_app_adf.cpp`) located in the `<path-to-tutorial>/designs/aie_ml/` directory.

After reviewing the background on the farrow filter design in AIE and AIE-ML, begin porting the design to the AIE-ML v2 architecture. The design requirements remain identical because you are migrating the design to AIE-ML v2 architecture:

|Requirements| |
|---|---|
| Sampling rate | 1 GSPS |
| I/O data type | `cint16` |
| Coefficients data type | `int16` |
| Delay input data type | `int16` |

**IMPORTANT**: Before starting the tutorial, read and follow the *Vitis Software Platform Release Notes* (v2026.2) to set up the software and install the VEK385 base platform.

Run the following steps:

1. Set the `YOCTO_ARTIFACTS` environment variable to the AMD EDF from the embedded platforms download page [EDF Packages](https://www.xilinx.com/support/download/index.html/content/xilinx/en/downloadNav/embedded-design-tools.html).
2. Set the `PLATFORM_REPO_PATHS` environment variable to the location where you downloaded the platform.

Follow these instructions to port the design from AIE-ML on VEK280 to AIE-ML v2 on VEK385:

* Change `platform` in [Top Makefile](Makefile) from `xilinx-vek280_base` to `vek385_base`.
* For Versal AI Edge Series Gen 2, AMD tools default to [Segmented Configuration](https://docs.amd.com/r/en-US/ug1273-versal-acap-design/Segmented-Configuration) and [AMD Embedded Development Framework (EDF)](https://docs.amd.com/r/en-US/ug1304-versal-acap-ssdg/Embedded-Development-Framework-for-Versal-Prime-Series-Gen-2-and-Versal-AI-Edge-Series-Gen-2-Devices).
* Segmented configuration boots processors in a Versal device and accesses double data rate (DDR) memory before configuring the programmable logic (PL). Boot using a primary firmware image, such as the BOOT.bin generated with v++ package command. Use JTAG boot mode to load the primary firmware image.
* Use a secondary image built with Yocto Linux or use the prebuilt VEK385 WIC Image. 
* v++ package command generates the device tree overlay `pl.dtbo`. 
* After completing these steps, copy the necessary files into the prebuilt wic image to boot and run the design on hardware. 
* Load `pl-aie.pdi` and the device tree using `fpgautil`. Execute the host program, pointing to `dut.xclbin`, to run the design on hardware.

## Table of Contents

- [Migrating the Design from AIE-ML to AIE-ML v2 architecture](#migrating-the-design-from-aie-ml-to-aie-ml-v2-Architecture)
- [Analyze the Reports](#analyze-the-reports)
- [Building and Running the Design on the Board](#building-and-running-the-design-on-the-board)

### Objectives

* Migrate the farrow filter from AIE-ML to AIE-ML v2 architecture
* Analyze the design to demonstrate enhancements in AIE-ML v2
* Implement the design using the Vitis tool
* Run the design on the board

### Migrating the Design from AIE-ML to AIE-ML v2 Architecture

#### Change the Project Path

Switch the device from AIE-ML to AIE-ML v2. Compile the design to confirm it compiles without errors. Enter the following command to navigate to the project path of the final AIE-ML design:

```
cd <path-to-tutorial>/designs/farrow_final_aie-ml
```

Make sure to set the `PLATFORM_REPO_PATHS` environment variable.

#### Source the Vitis Tool

Enter the following command to source the Vitis tool:

```
source /<TOOL_INSTALL_PATH>/Vitis/2026.2/settings.sh
```

#### Update the Makefile to switch the device from AIE-ML to AIE-ML v2

Open the Makefile and modify the platform as shown in the following:

```
PLATFORM_USE	  := vek385_base
```

Save the file. 

Note: Set the platform for the appropriate board revision. Your revision can be different than the one in this tutorial. 

#### Compile and Simulate the Design

Enter the following command to navigate to the aie-ml directory to compile and simulate the design:

```
cd aie-ml
```

Enter the following command to compile (x86compile) and simulate (x86sim) to verify the functional correctness of the design:

```
$ make x86compile
$ make x86sim
$ make check_sim_output
```

After running the last command, view the console output shown in the following example:

```
Max error LSB = 1
```

In this GMIO-based design, write data to memory. First, read the output from global memory and then write it to a file. Perform AI Engine emulation using the SystemC simulator by running the following sequence of commands:

```
$ make compile
$ make sim
$ make check_sim_output
```

After running the last command, view the console output shown in the following example:

```
Max error LSB = 1
```

Because the AIE-ML v2 architecture supports the API functions and data-types used in the farrow filter design from the AIE-ML tutorial, no code changes were necessary to compile and simulate the ported design.

The following figure shows the supported parameters type (coeff x data) for AIE and AIE-ML architecture. **coeff** is *int16* and **data** is *cint16*.

![AIE API Parameters](./images/AIE_API_Parameters.png)

Review the simulation results to determine if we need to make changes to the code to satisfy the design requirements listed in the Introduction.

### Analyze the Reports
Enter the following command to launch Vitis Analyzer and review the reports:

```
$ vitis_analyzer aiesimulator_output/default.aierun_summary
```

![Farrow_AIE-MLv2_Graph](./images/Farrow_AIE-MLv2_Graph.png)
Graph view shows the five kernels (four for filters and one for final computation). Select the I/O tabs as shown in the above diagram. Observe the Throughput column in the I/O tab.

The output GMIO port throughput shows the value 7831.7397. Divide this throughput value by four because the data type used is `cint16`, which is four bytes in size. The result for the throughput value is 1957.53 MSPS.

Make a more accurate throughput measurement by measuring the steady state achieved in the final graph iteration. In `vitis_analyzer`, select the trace view and set markers to measure the throughput of this final iteration. 

Because each graph iteration processes 1024 samples, throughput is 1024/0.5582 = **1834.47 MSPS**.

Note: In the graph, select the output port that shows the net name, which in this case is net9.
![Farrow_AIE-MLv2_Trace](./images/Farrow_AIE-MLv2_Trace.png)

The design was able to meet the desired 1 GSPS by ~2x. This is because of the increase in compute capacity as there are more multipliers in the AIE-ML v2 architecture compared to previous architectures. No additional code changes are necessary to meet the design requirements.

After reviewing the report, close Vitis Analyzer.

Run the script which reads the II from the compiler log for each tiles.

```
$ make get_II
```

The following is the console outputs:

```
*** [LOOP_II] *** Tile 19_1 minII = 3 achieves II = 3
*** [LOOP_II] *** Tile 19_1 minII = 3 achieves II = 3
*** [LOOP_II] *** Tile 19_1 minII = 3 achieves II = 3
*** [LOOP_II] *** Tile 19_3 minII = 16 achieves II = 16
*** [LOOP_II] *** Tile 20_0 minII = 16 achieves II = 16
*** [LOOP_II] *** Tile 20_1 minII = 16 achieves II = 16
*** [LOOP_II] *** Tile 20_2 minII = 16 achieves II = 16
```

The implementation of `farrow_kernel1.cpp` spans across tiles 19_1, 19_3, 20_0, 20_1, and 20_2. Based on the previous results, these tiles achieved an II of 16 for each of their respective for loops. Without any code optimizations, upgrading the AIE architecture results in almost 1/2 the II from AIE-ML.

### Building and Running the Design on the Board

#### Review of Tool Flow 

The following diagram shows the EDF flows. The flow we use in this tutorial called "Hardware Development in Vitis tool flow." This flow covers the development stages for AI kernels, PL kernels, and PS code. After you complete the development of AIE kernels and PL kernels, the subsequent step involves linking `libadf.a` and all `.xo` kernels with the designated platform. You then package the linker output (including `.xsa` and `host.exe`) together. This generate `.xclbin`, `.dtbo`, and `.pdi` files you need to program the board.
  
![Tool_Flow](./images/Tool_Flow_EDF.png)

#### Setup and Initialization


> [!NOTE]
> This tutorial has only been tested and verified on a **Rev-B VEK385** board.
> Other board revisions may require different image files or adjustments to these steps. 


IMPORTANT: This tutorial uses the EDF flow. Before building the tutorial, verify you have:

* Installed AMD Vitis™ 2026.2 software and set `PLATFORM_REPO_PATHS` to the value `<Vitis_tools>/base_platforms`.
* Created directory `<path-to-design>/yocto_artifacts` and set environment variable YOCTO_ARTIFACTS to that path:
```
[shell]% export YOCTO_ARTIFACTS=<path-to-design>/yocto_artifacts
```
* From [AMD Embedded Development Framework Documentation downloads page](https://edf.docs.amd.com/en/latest/downloads-and-release-notes.html):
  * Download `amd-edf-glibc-x86_64-meta-edf-app-sdk-cortexa72-cortexa53-amd-cortexa78-mali-common-toolchain`, run script on terminal and set path output to `<path-to-design>/yocto_artifacts/amd-cortexa78-mali-common_meta-edf-app-sdk/sdk`.
  


```
[shell]% ./amd-edf-glibc-x86_64-meta-edf-app-sdk-cortexa72-cortexa53-amd-cortexa78-mali-common-toolchain-26.11+development-S10101031.sh 
AMD Embedded Development Framework Linux distribution SDK installer version 26.11+development-S10101031
=======================================================================================================
Enter target directory for SDK (default: /opt/amd-edf/26.11+development-S10101031): <path-to-design>/yocto_artifacts/amd-cortexa78-mali-common_meta-edf-app-sdk/sdk/
```

  * Download and extract VEK385 QEMU prebuilt image `amd-cortexa78-mali-common_vek385revb_qemu_prebuilt.tar.gz` and move into `<path-to-design>/yocto_artifacts/`. 
  * Download and move VEK385 prebuilt EDF image `edf-platform-disk-image-amd-cortexa78-mali-common.rootfs.wic.xz` into `<path-to-design>/yocto_artifacts/amd-cortexa78-mali-common_edf-platform-disk-image`. 

##### Folder structure

```
[shell]% cd $YOCTO_ARTIFACTS
[shell]% tree -L 2 .
.
├── amd-cortexa78-mali-common_edf-platform-disk-image
│   └── edf-platform-disk-image-amd-cortexa78-mali-common.rootfs.wic.xz
├── amd-cortexa78-mali-common_meta-edf-app-sdk
│   └── sdk
│       ├── environment-setup-cortexa72-cortexa53-amd-linux
│       ├── site-config-cortexa72-cortexa53-amd-linux
│       ├── sysroots
│       └── version-cortexa72-cortexa53-amd-linux
└── amd-cortexa78-mali-common_vek385revb_qemu_prebuilt
    ├── boot.bin -> BOOT-versal-2ve-2vm-vek385-revb-multidomain-20261026205616.bin
    ├── BOOT-versal-2ve-2vm-vek385-revb-multidomain-20261026205616.bin
    ├── BOOT-versal-2ve-2vm-vek385-revb-multidomain-20261026205616.qemuboot.conf
    ├── BOOT-versal-2ve-2vm-vek385-revb-multidomain.bin -> BOOT-versal-2ve-2vm-vek385-revb-multidomain-20261026205616.bin
    ├── BOOT-versal-2ve-2vm-vek385-revb-multidomain.qemuboot.conf -> BOOT-versal-2ve-2vm-vek385-revb-multidomain-20261026205616.qemuboot.conf
    ├── combined.qemuboot.conf
    ├── edf-platform-disk-image-amd-cortexa78-mali-common.rootfs-20261026205616.qemuboot.conf
    ├── edf-platform-disk-image-amd-cortexa78-mali-common.rootfs-20261026205616.wic.ufs
    ├── edf-platform-disk-image-amd-cortexa78-mali-common.rootfs.qemuboot.conf -> edf-platform-disk-image-amd-cortexa78-mali-common.rootfs-20261026205616.qemuboot.conf
    ├── edf-platform-disk-image-amd-cortexa78-mali-common.rootfs.wic.ufs -> edf-platform-disk-image-amd-cortexa78-mali-common.rootfs-20261026205616.wic.ufs
    ├── qemu-hw-devicetrees
    ├── qemu-ospi.bin -> qemu-ospi-versal-2ve-2vm-vek385-revb-multidomain-20261026205616.bin
    ├── qemu-ospi-versal-2ve-2vm-vek385-revb-multidomain-20261026205616.bin
    └── qemu-ospi-versal-2ve-2vm-vek385-revb-multidomain.bin -> qemu-ospi-versal-2ve-2vm-vek385-revb-multidomain-20261026205616.bin
```

##### Host Code with XRT APIs

The recommendation is to use the XRT APIs for the host code. Review the code to view the XRT APIs and then build the project and run it on board. Run the following command to change project path:

```
$ cd ../ps_apps/hw_emu
```

Review the `host.cpp` file. The XRT profiling API is also used to measure the throughput of the design.

###### Hardware Emulation

Enter the following command to build the design for hardware emulation:

```
$ cd <path-to-tutorial>/designs/farrow_final_aie-ml/
$ make clean all TARGET=hw_emu
```

This takes about 20 minutes to run.

```
...
PASSED:  auto xclbin_uuid = my_device.load_xclbin(dut.xclbin)
PASSED:  auto my_graph  = xrt::graph(my_device, xclbin_uuid, "aie_dut")
PASSED:  my_graph.reset()
GMIO::malloc completed
PASSED:  xrt::aie::profiling handle(my_device);

INFO:    Started profiling timers...

PASSED:  my_graph.run( ITERATION=4 )
Throughput of the graph: 7787.07 MB/s
Throughput of the graph: 1946.77 MSPS
--- PASSED ---
GMIO transactions finished
INFO: Embedded host run completed.
...
```

Note: You can ignore the warnings.

To exit the QEMU, press Ctrl A + X. After the hardware emulation run is complete, you can analyze the reports in Vitis Analyzer.

###### Hardware Run

Enter the following command to build the design for hardware validation:

```
$ cd <path-to-tutorial>/designs/farrow_final_aie-ml/
$ make clean all TARGET=hw
```

The build process generates all the design specific files needed to run the design on hardware in the ```<path-to-design>/vitis/base_camp_images/``` folder. The design files are written into the `storage` partition of the SD card image, so there is nothing to copy onto the board after it boots.

1. Write `<path-to-design>/vitis/base_camp_images/edf-platform-disk-image-amd-cortexa78-mali-common.rootfs.wic` to sd_card using your favorite SD imaging tool (Balena Etcher and Win32DiskImager seem to work well).
2. Put the sd_card into the board.
3. Set Boot mode to JTAG and boot the device using `<path-to-design>/vitis/base_camp_images/BOOT.bin`.
    * 3.a. Use XSDB to load the `BOOT.bin`.

      ```
      [shell]% cd <path-to-design>/vitis/base_camp_images
      [shell]% xsdb
      xsdb% connect -url <hw_server_host>:3121
      xsdb% ta
      xsdb% targets -set -filter {name =~ "Versal*"}
      xsdb% rst -system
      xsdb% device program BOOT.bin
      xsdb% ta
      ```
4. Log in, `sudo su`, `cd /storage`, and run the design: `./embedded_exec.sh`

```
AMD Embedded Development Framework Linux distribution 26.11+release-S10262056 amd-edf ttyAMA1

amd-edf login: amd-edf
You are required to change your password immediately (administrator enforced).
New password:
Retype new password:
AMD Embedded Development Framework

WARNING: Embedded Development Framework is a reference Yocto Project
distribution intended for testing and development purposes only.

amd-edf:~$ sudo su -

We trust you have received the usual lecture from the local System
Administrator. It usually boils down to these three things:

    #1) Respect the privacy of others.
    #2) Think before you type.
    #3) With great power comes great responsibility.

For security reasons, the password you type will not be visible.

Password:
root@amd-edf:~# cd /storage/
root@amd-edf:/storage# ls
dut.dtbo  dut.pdi  dut.xclbin  embedded_exec.sh  host.exe
root@amd-edf:/storage# ./embedded_exec.sh
INFO: Load the pdi and dtbo using fpgautil
Time taken to load BIN is 1004.000000 Milli Seconds
BIN FILE loaded through FPGA manager successfully
PASSED:  auto my_device = xrt::device(0)
XAIEFAL: INFO: Resource group Avail is created.
XAIEFAL: INFO: Resource group Static is created.
XAIEFAL: INFO: Resource group Generic is created.
PASSED:  auto xclbin_uuid = my_device.load_xclbin(dut.xclbin)
PASSED:  auto my_graph  = xrt::graph(my_device, xclbin_uuid, "aie_dut")
PASSED:  my_graph.reset()
GMIO::malloc completed
PASSED:  xrt::aie::profiling handle(my_device);

INFO:    Started profiling timers...

PASSED:  my_graph.run( ITERATION=4 )
Throughput of the graph: 8536.89 MB/s
Throughput of the graph: 2134.22 MSPS
--- PASSED ---
GMIO transactions finished
INFO: Embedded host run completed.
```

Note: You can ignore the warnings.

## Comparison of AIE & AIE-ML vs AIE-ML v2 Farrow Filter Design Implementation

The following table compares the farrow filter implementation across AIE, AIE-ML, and AIE-ML v2 architectures. Notice that AIE-ML v2 requires about twice the tiles for kernel computation compared to AIE. It needs two more tiles than AIE-ML architecture, yet delivers almost twice the performance.

| Design                  | Tiles for AIE Kernels | Tiles for Buffers | Total Tiles |  Throughput         | Relative MSPS per tile |
|-------------------------|-----------------------|-------------------|-------------|---------------------|------------------------|
| farrow - AIE (PLIO)     |       2               | 5                 | 5           | 1135 MSPS (HW_EMU)  | 227.6                  |
| farrow - AIE-ML (GMIO)  |       5               | 8                 | 8           | 1063 MSPS (HW_EMU)  | 132.9                  |
| farrow - AIE-MLv2 (GMIO)|       5               | 10                | 10          | 1947 MSPS (HW_EMU)  | 194.7                  |

```Total Tiles: Represents the total count of tiles, including those that have both kernels and buffers within the same tile.```

## Conclusion

This tutorial has demonstrated the following:

- How to migrate the design from AIE-ML Engine to AIE-ML v2 architecture.
- How to analyze the design implementation and throughput with Vitis Analyzer and Hardware Emulation
- Running the design on the board.

<hr class="sphinxhide"></hr>

<p class="sphinxhide" align="center"><sub>Copyright © 2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
