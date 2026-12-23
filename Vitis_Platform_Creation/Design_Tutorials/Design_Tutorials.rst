##############################################################################
Vitis Platform Creation: Design Tutorials
##############################################################################


.. sidebar:: More Information

   See AMD Vitis™ Development Environment on `amd.com <https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vitis.html>`_




.. toctree::
   :maxdepth: 3
   :caption: Design Tutorials
   :hidden:

   Versal Custom Platform Creation Tutorial (VCK190 and VEK280) <./01_Versal_Flat/README.md>
   Versal Custom DFX Platform Creation Tutorial (VCK190 and VEK280) <./02_Versal_DFX/README.md>
   Versal Segmented Configuration Tutorial (VEK385 and VRK160) <./03_Versal_Seg_Conf/README.md>




.. list-table:: 
   :widths: 20 80
   :header-rows: 1
   
   * - Tutorial
     - Description

   * - :doc:`Versal Custom Platform Creation Tutorial (VCK190 and VEK280) <./01_Versal_Flat/README>`
     - This tutorial shows how to bring up a Versal adaptive SoC on a custom board. You build the extensible hardware design and the boot metadata archive in Vivado, then build applications directly from the extensible XSAs, and run them in hardware emulation and on the board. VCK190 has the full GUI walkthrough, VEK280 is a Makefile-only flow.

   * - :doc:`Versal Custom DFX Platform Creation Tutorial (VCK190 and VEK280) <./02_Versal_DFX/README>`
     - This tutorial builds a Dynamic Function eXchange (DFX) design with one reconfigurable partition and two reconfigurable modules, and runs acceleration applications on the VCK190 or VEK280 evaluation board.

   * - :doc:`Versal Segmented Configuration Tutorial (VEK385 and VRK160) <./03_Versal_Seg_Conf/README>`
     - This tutorial builds a segmented configuration design from scratch and runs an AI Engine and PL application on the VEK385 or VRK160 evaluation board, directly from the extensible XSA.
