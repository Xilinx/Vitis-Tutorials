<table class="sphinxhide" style="width:100%;">
  <tr>
    <td align="center">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/logo-white-text.png">
        <img alt="AMD logo" src="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/xilinx-logo.png" width="30%">
      </picture>
      <h1>AMD Vitis™ Embedded Software Tutorials</h1>
      <a href="https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vitis.html">See Vitis™ Development Environment on amd.com</a>
    </td>
  </tr>
</table>

# Debugging Linux Applications

***Version: Vitis 2026.2***

The AMD Vitis™ IDE provides a familiar environment for debugging Linux applications for a target platform. This section covers the following Linux application debug features:

- Setting breakpoints
- Stepping through program execution
- Viewing program variables, memory contents, and the stack 

The following diagram illustrates the general Linux application debug flow. The Vitis Debugger an integrated debugger supporting AMD Zynq™ 7000 SoC, AMD Zynq™ UltraScale+™ MPSoC, and MicroBlaze™ and AMD Versal™ processors.

![](images/Linux_debug_flow.png)


## Getting Started

Linux debug setup is a mandatory step. Setup allows you to create platform and application projects in the Vitis Unified IDE. There is a script attached to this tutorial that users can use to generate a demo XSA, Sysroots and Vitis Workspace.

1. Open a terminal and navigate to the script’s directory, and source the Petalinux tool.
2. Run the command *make all*. This will take some time.
3. Launch the Vitis IDE **unified_workspace** workspace. 

**Note:** The scripts above will generate the HW and SW images automatically for a ZCU102 board. However, users can refer to the [Appendix](#appendix) section for supplementary information about creating a hardware design and building software boot images manually.

## Error 1: Failed in Validating the test connection


1. In the Vitis workspace under `FLOW`, select the `Build` and click the `Open Settings` icon to open the `Launch Configurations`.
2. Select `Debug` icon


   ![](images/TCF-connection.PNG)

### Setting Up the Ethernet Connection

Select the settings based on your connection

## Connecting to Physical Board


- Set your host machine's Ethernet address to a static IP (suggested: 192.168.1.10).
- Using the serial terminal, configure the board's IP address to 192.168.1.11:

  ```
  ifconfig eth0 192.168.1.11
  ```
  **Note:** This can be any address other than the one that the host is configured to on the same Subnet LAN.

- Ping the host machine using the terminal to verify connectivity.

  ```
  ping 192.168.1.10 –c 1
  ```
## Connecting to QEMU

QEMU (Quick EMUlator) lets you boot Linux without a physical board — useful if you do not have hardware access. The EDF Yocto build (see the [EDF Yocto Build](#edf-yocto-build) appendix) produces a `*.rootfs.wic.qemu-sd` image and a matching `qemuboot.conf` that `runqemu` uses to launch the emulator with the correct SD, network, and kernel arguments.

1. Make sure the QEMU boot mode matches the ZCU102 SD slot. The board uses **SD1**, but `gen-machine-conf` sets `DEFAULT_HW_BOOT_MODE = "3"` (SD0) in the machine conf (which overrides `local.conf`), so QEMU prints `MMC: no card present`. Patch the deployed `qemuboot.conf` to SD1:

    ```sh
    QBCONF=/tmp/${USER}/edf-tmp/deploy/images/<MACHINE>/edf-linux-full-cmdline-<MACHINE>.rootfs.qemuboot.conf
    sed -i 's/-boot mode=3 /-boot mode=5 /; s/if=sd,index=0,file=@ROOTFS@/if=sd,index=1,file=@ROOTFS@/' "$QBCONF"
    ```

    > Durable fix: set `DEFAULT_HW_BOOT_MODE = "5"` in `build/conf/machine/<MACHINE>.conf` and rebuild (re-apply after any `parse-sdt`).

2. Boot in QEMU:

    ```sh
    runqemu "$QBCONF" wic.qemu-sd nographic slirp
    ```

Log in as `amd-edf` (set a password on first login). Use **Ctrl-A x** to exit QEMU.

### Setting Up the TCF Agent


## Physical Board Linux Agent

- **Vitis -> Target Connections**.
- Right click on **Linux TCF Agent** option and select **New Target**. 
- Change the host IP address to 192.168.1.11.
- Click **OK**.

![](images/Linux-Agent.PNG)

## QEMU Linux Agent

- **Vitis -> Target Connections**.
- Right click on **Linux TCF Agent** option and select **New Target**.
- Change the host IP address to localhost or 127.0.0.1.
- change the Port to 1540
- Click **OK**.

![](images/Linux-Agent-QEMU.PNG)

## Error 2: Multithread Application Debug

Enable the `_ERROR5_` macro in the application source file `linux_test_application.c` and disable `_ERROR3_` and `_ERROR6_` as shown below.

```
//#define _ERROR3_
#define _ERROR5_
//#define _ERROR6_
```

The goal of multithread application debugging is to make the application thread-safe. You need to debug the application and identify the locations to protect read/write operations.

2. Under `FLOW`, highlight the `linux_test_app`, and Build.
3. Under `FLOW`, highlight the `linux_test_app`, and Debug to launch a Launch Configuration. 
4. Select, the Target Connection; either `physical_zcu102`, or `qemu_zcu102` and the Work Directory to /home/petalinux`

![](images/launch_config.PNG)

4. The code stops at the program entry. There are various debugging techniques such as breakpoints, stepping, and so on to identify the data that must be protected. This example will use the breakpoint inside thread function.
5. Put a breakpoint at below two lines.

    ```
    printf("\n Job %d started\n", counter);
    .......
    .......
    printf("\n Job %d finished\n", counter);
    ```
5. Click **Resume** and check the Job ID printed in the console. Here, the job to be done is not thread-safe.
6. Open the **Variables** view to track the counter variable value.
7. Use a synchronization mechanism (mutex, for example) to ensure that two or more concurrent threads do not simultaneously execute read/writes.

8. Uncomment the mutex code lines listed below from the application to make it thread-safe.

    ```
    ............................
    ............................

    #ifdef _ERROR5_
    void* doSomeThing(void *arg)
    {
      //  pthread_mutex_lock(&lock);
      .................
      .................
      // pthread_mutex_unlock(&lock);
      .................
    }
    #endif
    ............................
    ............................
    #ifdef _ERROR5_
    /* if (pthread_mutex_init(&lock, NULL) != 0)
        {
            printf("\n mutex init failed\n");
            return 1;
        }
    */
    ...............
    ...............
    ...............
    //    pthread_mutex_destroy(&lock);
    ```
9. Rebuild the application.
10. Relaunch the `Launch Configuration`
11. Observe the output.


## Error 3 : Dynamic Memory Allocation

Enable the `_ERROR6_` macro in the application source file `linux_test_application.c` and disable `_ERROR3_` and `_ERROR5_` as shown below.

```
//#define _ERROR3_
//#define _ERROR5_
#define _ERROR6_
```
The goal of dynamic memory allocation debugging is to understand memory management.

1. Under `FLOW`, highlight the `linux_test_app`, and Build.
2. Under `FLOW`, highlight the `linux_test_app`, and Debug to launch a Launch Configuration. 
3. Select, the Target Connection; either `physical_zcu102`, or `qemu_zcu102` and the Work Directory to /home/petalinux`

![](images/launch_config.PNG)

4. The code stops at the program entry.
5. Use debugging techniques such as the Variables view, step over, breakpoints, and so on to identify the incorrect memory assignment.
6. Place a breakpoint at the following lines.

    ```
    *ptr = i + 1;
    ptr++;
    ```         
7. Click **Resume** and let the tool stop at the breakpoint.
8. Open **Variables** view to check the **ptr** value. Observe that a value is not correctly assigned to a pointer.
9. Comment out the following code lines:

    ```
    #ifdef _ERROR6_
    ................
    ................
    ................
    //ptr = i + 1;
    //ptr++;
    ................
    ```

10. Uncomment the following line of code to make the appropriate pointer assignment.

    ```
    #ifdef _ERROR6_
    ................
    ................
    ................
    ................
    ptr[i] = i + 1;
    ................
    ```

11. Rebuild the application.
12. Relaunch the `Launch Configuration`
13. Observe the output.

## Appendix

[Vivado Design](#Vivado-Design) explains how to use a Vivado example design to create a Vivado project. This set of steps gives you the XSA file from Vivado to export. You can skip the manual steps and use this Tcl script to create an XSA directly.

[EDF Yocto Build](#edf-yocto-build) explains how to build the Linux boot image (SD card and QEMU) with the AMD EDF Yocto flow. 

### Vivado Design

**Note**: You can skip these steps by running the [automation steps](#automation-steps) instead. 

#### Creating the Block Design

The first step is to create a block design. You can create this according to your specific requirements, but here you will create a Zynq UltraScale+ MPSoC based example project using a template, as explained below.

1. On the Welcome screen, navigate to **Quick Start** and click **Open Example Project**.

   ![](images/Create-Example-Project.PNG)

2. The Create Example Project wizard will be launched. Click **Next**.

3. In the Select Project Template window, click **Refresh** to install templates.

   ![](images/Install-Update_Example-Designs.PNG)
 
4. You will now be able to see the **Zynq UltraScale+ MPSoC Design Presets** template. Select the template and click **Next**.

   ![](images/ZynqMPSoC-Preset-Template.PNG)

6. Update the Project Name to "zcu102" and update the path.

7. In the next window, select **Zynq UltraScale+ MPSoC ZCU102 Evaluation Board** and click **Next**. Here, you can see two preset designs. Select the second option (**Processing System and Programmable Logic (PS+PL) with GPIO and Block RAM**) and click **Finish**.

   ![](images/PS-PL.PNG)

  The block design you have created for the example project is shown in the following figure.

  ![](images/ZynqMP-Block-Design.PNG)

#### Generating the Bitstream
The preset example creates an HDL wrapper and also generates output products. You can directly perform synthesis and implementation, and you can generate a bitstream. To generate a bitstream, click **Generate Bitstream**. 

#### Exporting the XSA

After successful bitstream generation, navigate to **File > Export > Export Hardware** to launch the Export Hardware Platform wizard. 
Click **Next** and export the hardware with the **Include bitstream** option. Enter the desired XSA name and complete the wizard.

![](images/Include-Bitstream.PNG)


#### Automation Steps

Launch the Vivado Tcl console. Source `scripts/create_xsa.tcl`. 

### EDF Yocto Build

Petalinux has been deprecated and therefore we will build linux using the AMD Embedded Development Framework (EDF). We will build the Yocto project (release **rel-v2026.2**) and the `edf-linux-full-cmdline` image, importing this design's hardware with `gen-machine-conf`. The result boots a physical ZCU102 from an SD card and in QEMU.

> **Prerequisite — the XSA must include the bitstream.** This design has PL, so export the XSA *after* synthesis/implementation with the **Include bitstream** option (see [Exporting the XSA](#exporting-the-xsa)). Without the bitstream, Linux will try probing an unconfigured PL and then hang with.

> **System Device Tree Generation:** We will be using the standalone **2026.2** SDTGEN tool to generate the System Device Tree (SDT) as `xsct` is disabled in 2026.2 — run the standalone `sdtgen` from the Vitis install (`<Vitis-2026.2>/bin/sdtgen`), not inside an `xsct` shell.

#### Yocto Project Setup & Build

1. Initialize the EDF source tree:

    ```sh
    mkdir -p $HOME/edf/rel-v2026.2 && cd $HOME/edf/rel-v2026.2
    repo init -u https://github.com/Xilinx/yocto-manifests.git -b rel-v2026.2 -m default-edf.xml
    repo sync
    ```

2. Initialize the build environment (this changes directory into `build`):

    ```sh
    source edf-init-build-env build
    ```

3. Set build locations in `build/conf/local.conf` **before** running `parse-sdt` (OpenEmbedded refuses a `TMPDIR` on NFS):

    ```conf
    TMPDIR = "/tmp/${USER}/edf-tmp"
    DL_DIR ?= "/tmp/${USER}/edf-downloads"
    SSTATE_DIR ?= "/tmp/${USER}/edf-sstate"
    IMAGE_FSTYPES:append:pn-edf-linux-full-cmdline = " wic wic.qemu-sd tar.gz"
    ```

4. Generate the System Device Tree with the standalone `sdtgen`. From the `build` directory, launch `<Vitis-2026.2>/bin/sdtgen` and at the prompt:

    ```tcl
    sdtgen% set_dt_param -dir sdt_out -xsa <XSA> -board_dts zynqmp-zcu102-rev1.1
    sdtgen% generate_sdt
    ```

    Use `zynqmp-zcu102-rev1.1` for a rev 1.1 board (or `zcu102-rev1.0` for rev 1.0). Because the XSA includes the bitstream, `sdt_out/` gets the `.bit` and a `pl.dtsi` with a `firmware-name` property.

5. Import the SDT with `gen-machine-conf` (run from the `build` directory):

    ```sh
    gen-machine-conf parse-sdt --soc-family zynqmp \
      --hw-description sdt_out/system-top.dts \
      -l conf/local.conf
    ls conf/machine/     # must list the generated xlnx-zynqmp-zcu102-rev1-1.conf
    ```

6. Before we begin building lets confirm the build is configured to put the bitstream into BOOT.BIN. The bitbake command prints the value of 'BIF_PARTITION_ATTR' which list's the partitions bootgen will pack into BOOT.BIN (fsbl, pmufw, bitstream, atf, u-boot…). If bitstream is in that list, the .bit will be included. The 'BITSTREAM_PATH' is the actual path to the .bit that will be packed. It must point at a real file (the one sdtgen extracted from your XSA). 

    ```sh
    bitbake -e xilinx-bootbin | grep -E '^BIF_PARTITION_ATTR=|^BITSTREAM_PATH='
    ```

7. (Optional) U-Boot SD auto-boot — add `build/conf/zcu102-sd-auto.cfg`:

    ```conf
    CONFIG_BOOTCOMMAND="setenv boot_targets mmc0; run distro_bootcmd"
    ```

    and in `local.conf` (replace `<MACHINE>` with the generated name):

    ```conf
    FILESEXTRAPATHS:prepend:pn-u-boot-xlnx := "${TOPDIR}/conf:"
    SRC_URI:append:pn-u-boot-xlnx:<MACHINE> = " file://zcu102-sd-auto.cfg"
    EDF_BOOTCMD_CFG:pn-u-boot-xlnx:<MACHINE> = ""
    ```
This basically means U-Boot will skip the boot menu and go hands-free straight to the amd-edf login: prompt.

8. Build:

    ```sh
    bitbake u-boot-xlnx xilinx-bootbin edf-linux-full-cmdline
    ```

    After a successful build the images will land in `/tmp/${USER}/edf-tmp/deploy/images/<MACHINE>/`: `boot.bin`, `Image`, `system.dtb`, `*.rootfs.wic` (SD card) and `*.rootfs.wic.qemu-sd` (QEMU).

    > **Note:** The `*.rootfs.wic` is a complete, bootable SD-card image. Flash it to an SD card with `dd` (e.g. `sudo dd if=.../edf-linux-full-cmdline-<MACHINE>.rootfs.wic of=/dev/sdX bs=4M status=progress conv=fsync && sync`), set the ZCU102 **SW6** DIP switch to SD boot (SD1), insert the card, connect the USB-UART (115200 8N1), and power on. U-Boot auto-boots to the `amd-edf login:` prompt.

<p class="sphinxhide" align="center"><sub>Copyright © 2020–2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
