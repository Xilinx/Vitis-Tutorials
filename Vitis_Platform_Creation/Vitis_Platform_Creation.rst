###########################################
AMD Vitis Platform Creation Tutorials
###########################################




**************************
The Platform Creation Flow
**************************

An extensible design describes the hardware that your acceleration kernels connect to (clocks, resets, AXI interfaces and interrupts), together with the boot components and Linux software that run on it. The 2026.2 Design Tutorials build it in two steps:

1. **Hardware design (Step 1)**: In the AMD Vivado™ tool, build the extensible hardware design. Vivado exports the extensible :term:`XSA` files (hardware and hardware emulation) together with the boot metadata archive (BMA), which carries the boot components.
2. **Applications (Step 2)**: Use the extensible :term:`XSA` files directly. The Vitis compiler (``v++``) compiles the kernels, links them with the XSA and packages the result, together with the BMA, into the host application, the ``xclbin`` and ``BOOT.bin``.

The Linux kernel, root file system, QEMU files and cross-compile sysroot come from the AMD Embedded Development Framework (EDF) Yocto artifacts. You download them, and you can customize them with EDF/Yocto if needed.

.. image:: ./flow.svg
   :alt: Vitis Platform Creation flow


Platform Creation Example Quick Access
===============================================

* For a first experience of platforms, refer to `Vitis Platform Quick Start <https://docs.amd.com/r/en-US/Vitis-Tutorials-Getting-Started/Vitis-Platform>`_
* For a **Versal** custom board (VCK190 and VEK280), refer to :doc:`Versal custom platform creation tutorial <./docs/Design_Tutorials/01_Versal_Flat/README>`
* For :term:`DFX` (VCK190 and VEK280), refer to :doc:`DFX tutorial <./docs/Design_Tutorials/02_Versal_DFX/README>`
* For **Segmented Configuration** (VEK385 and VRK160), refer to :doc:`Segmented Configuration tutorial <./docs/Design_Tutorials/03_Versal_Seg_Conf/README>`
* For **PetaLinux** customization, refer to :doc:`PetaLinux Customization <./docs/Feature_Tutorials/02_petalinux_customization/README>`







******************************************
Platform Creation Tutorials
******************************************

The tutorials under the Vitis Platform Creation category help you learn how to develop an extensible platform for your own board, or customize the Vitis platform on Xilinx demo boards.

* The :doc:`Design Tutorials <./docs/Design_Tutorials/Design_Tutorials>` showcase end-to-end workflow for creating the Vitis extensible platforms from scratch for different device families and boards.
* The :doc:`Feature Tutorials <./docs/Feature_Tutorials/Feature_Tutorials>` highlight specific features and flows that help develop the platform.



***************************
Design Tutorials
***************************


.. toctree::
   :maxdepth: 3
   :caption: Design Tutorials
   :hidden:

   Design Tutorials <./docs/Design_Tutorials/Design_Tutorials.rst>



.. list-table:: 
   :widths: 21 8 8 6 12 45
   :header-rows: 1
   
   * - Tutorial
     - Device Family
     - Board
     - Platform Type
     - IDE Flow
     - Design Target
	 
   * - `Vitis Platform Quick Start <https://docs.amd.com/r/en-US/Vitis-Tutorials-Getting-Started/Vitis-Platform>`_
     - Versal AI Core
     - VCK190
     - Flat
     - 

       - Vivado
       - Vitis Unified IDE
  
     - **Highlights**: Simplest Vitis Platform creation and usage flow.

       - **Hardware design**: Using Vivado Customizable Example Design template to quick start.  
       - **Software design**: Using EDF Yocto artifacts to quick start.
       - **Verification**: Vector Addition.

       .. note:: 

          This design flow is applicable to most AMD demo boards. 

   * - :doc:`Versal Custom Platform Creation Tutorial <./docs/Design_Tutorials/01_Versal_Flat/README>`
     - Versal AI Core and Versal AI Edge
     - VCK190 and VEK280
     - Flat
     - 

       - Vivado
       - Vitis IDE (VCK190)
       - Makefile (VEK280)
  
     - **Highlights**: Custom board bring-up, from the hardware design to applications.

       - **Hardware design**: Extensible XSA and BMA in Vivado.
       - **Applications**: Built directly from the XSAs.
       - **Verification**: Hardware emulation and board.

       .. note:: 

          VCK190 has the GUI walkthrough, VEK280 is Makefile-only. 

   * - :doc:`Versal Custom DFX Platform Creation Tutorial <./docs/Design_Tutorials/02_Versal_DFX/README>`
     - Versal AI Core and Versal AI Edge
     - VCK190 and VEK280
     - :term:`DFX`
     - 

       - Vivado
       - Makefile
  
     - **Highlights**: DFX design with one reconfigurable partition and two reconfigurable modules (vadd and AI Engine).

       - **Hardware design**: Static, reconfigurable partition and abstract XSAs.
       - **Verification**: Hardware emulation and board.

   * - :doc:`Versal Segmented Configuration Tutorial <./docs/Design_Tutorials/03_Versal_Seg_Conf/README>`
     - Versal AI Edge Gen2 and Versal RF Series
     - VEK385 and VRK160
     - Segmented configuration
     - 

       - Vivado
       - Makefile
  
     - **Highlights**: Segmented configuration: ``BOOT.bin`` holds the PS part, and the PL and AI Engine part is loaded at run time.

       - **Hardware design**: Base and extensible parts in Vivado.
       - **Verification**: AI Engine and PL application in hardware emulation and on the board.





***********************
Feature Tutorials
***********************


.. toctree::
   :maxdepth: 3
   :caption: Feature Tutorials
   :hidden:

   Feature Tutorials <./docs/Feature_Tutorials/Feature_Tutorials.rst>






.. list-table:: 
   :widths: 21 8 8 6 12 45
   :header-rows: 1
   
   * - Tutorial
     - Device Family
     - Board
     - Platform Type
     - IDE Flow
     - Design Target
	 
   * - :doc:`Incorporating Stream Interfaces <./docs/Feature_Tutorials/01_platform_creation_streaming_ip/README>`
     - Generic, but using Versal AI Core as example
     - VCK190
     - Flat
     - 

       - Vivado
       - Vitis IDE
  
     - **Highlights**:

       - Adding custom IP into the platform hardware.
       - Using AXI Stream IP in platform and kernel.

   * - :doc:`PetaLinux Building and System Customization <./docs/Feature_Tutorials/02_petalinux_customization/README>`
     - Zynq UltraScale+ MPSoC and Versal AI Core
     - ZCU104 and VCK190
     - Flat
     - 

       - Vivado
       - Vitis IDE
  
     - **Highlights**: Customize the software components with PetaLinux.

   * - :doc:`Hardware Design Fast Iteration with Vitis Export to Vivado <./docs/Feature_Tutorials/03_Vitis_Export_To_Vivado/README>`
     - Versal AI Core
     - VCK190
     - Block Design Container
     - 

       - Vivado
       - Vitis IDE
  
     - **Highlights**:

       - Skip creating the platform before v++ linking.
       - Using Vivado to do design implementation and timing closure.
       - Fast iteration for hardware design.

   * - :doc:`Hardware Design Validation <./docs/Feature_Tutorials/04_platform_validation/README>`
     - Versal AI Core
     - VCK190
     - Flat & Block Design Container
     - 

       - Vivado
       - Vitis IDE
  
     - **Highlights**:

       - Link kernel with :term:`XSA` directly.
       - Validation against hardware platform interfaces.
       - Validate the hardware design with bare-metal application.






.. glossary::

   DFX
      Dynamic Function eXchange

   XSA
      Vivado exported archive file (``.xsa``) that contains hardware information required for Vitis and PetaLinux

   SOM
      System-on-Module

   DTB
      Device Tree Binary

   DTBO
      Device Tree Binary Overlay





.. sidebar:: More Information

    See Vitis Development Environment on `amd.com <https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vitis.html>`_.




.. Copyright © 2020–2026 Advanced Micro Devices, Inc

.. `Terms and Conditions <https://www.amd.com/en/corporate/copyright>`_.
