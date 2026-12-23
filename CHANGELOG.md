# Vitis-Tutorials ChangeLog

## 2026.2 (Nov. 30, 2026)

### New Tutorials

- Vitis_Platform_Creation/Design_Tutorials/03_Versal_Seg_Conf/ (Segmented Configuration on VEK385 and VRK160)

### Tutorial Updates

- Reworked the Vitis Platform Creation design tutorials for the EDF flow. Applications are built directly from the extensible XSAs and the boot metadata archive (BMA), so no Vitis platform (`.xpfm`) is created:
    - Vitis_Platform_Creation/Design_Tutorials/01_Versal_Flat/ (renamed from `03_Edge_VCK190`, adds a Makefile-only VEK280 flow)
    - Vitis_Platform_Creation/Design_Tutorials/02_Versal_DFX/ (merges `04_Edge_VCK190_DFX` and `05_Edge_VEK280_DFX`, board selected with `BOARD=vck190|vek280`)

- Replaced Getting Started with a new template-based flow using base platforms and IDE system templates
    - Replaces the legacy `Getting_Started/Vitis/`, `Getting_Started/Vitis_HLS/`, `Getting_Started/Vitis_Libraries/`, and `Getting_Started/Vitis_Platform/` content.
    - New flow: create a system project from a board template, build, run in hw_emu or on hardware
    - Shared environment setup and GUI flow guides with per-board folders
    - Supported boards: VCK190, VEK280, VEK385, VRK160, VCK190 (DFX)
    - The scripted flow (`vitis_flow.py`) has a `run` step that runs the host application in hardware emulation without the IDE (VCK190, VEK280, VRK160, VEK385)
- Added PetaLinux deprecation notices to the following tutorials. They remain available in 2026.2 and are scheduled for removal in 2027.1:
    - Vitis_Platform_Creation/Feature_Tutorials/02_petalinux_customization/
    - Vitis_System_Design/Design_Tutorials/05-Versal_Segmented_configuration_Petalinux_Flow/
- Updated selected AIE and AIE-ML tutorials for Vitis 2026.2 and the EDF/Yocto flow.
- Migrated selected v++ link/package flows from XPFM to XSA inputs.
- Retargeted the AIE-MLv2 Radio-ML, Channelizer, and Farrow Filter design tutorials to VEK385 Rev. B.
- Updated selected platform-creation and system-design tutorials, including Vitis Export to Vivado and the VSS/VMA/NPM Advanced Flow.

### Removed

- Removed the legacy `Developer_Contributed` section and its three tutorial entry pages. Earlier tutorial content remains available in previous branches.
- Removed the remaining `Hardware_Acceleration` section and navigation references. Its tutorial content had already been removed in 2025.1.

<details open>
    <summary>2026.1 Release</summary>

## 2026.1_update (Sep. 8, 2026)

### New Tutorials

- AI_Engine_Development/AIE/Feature_Tutorials/28-solver_library/

## 2026.1_update (Aug. 14, 2026)

### New Tutorials

- Vitis_System_Design/Feature_Tutorials/03-Vitis_Hardware_in_the_Loop/

### Tutorial Updates

- Revamped a tutorial to use the Vitis Subsystem tutorial's build flow as a selectable option.
    - Vitis_System_Design/Design_Tutorials/01-Versal_Custom_Thin_Platform_Extensible_System/
    - Vitis_System_Design/Design_Tutorials/02-Versal_Vitis_Subsystem_Flow/

## 2026.1 (Jul. 15, 2026)

### New Tutorials

- Vitis_Platform_Creation/Design_Tutorials/05_Edge_VEK280_DFX/

### Tutorial Updates

- Revamped Getting Started tutorial
    - Getting_Started/Vitis/Versal_w_EDF/VCK190/
    - Getting_Started/Vitis/Versal_w_EDF/VEK280/
    - Getting_Started/Vitis/Versal_w_EDF/VEK385/
    - Getting_Started/Vitis/Versal_w_EDF/VRK160/
    - Getting_Started/Vitis/Versal_w_PetaLinux/VCK190/
    - Getting_Started/Vitis/Versal_w_PetaLinux/VCK190_dfx/
    - Getting_Started/Vitis/Versal_w_PetaLinux/VEK280/

</details>

<details close>
    <summary>2025.2 Release</summary>

## 2025.2_update (May 22, 2026)

### New Tutorials

- Vitis_HLS/Feature_Tutorials/01-performance-pragma/

## 2025.2_update (Mar. 12, 2026)

### New Tutorials

- AI_Engine_Development/AIE-MLv2/Design_Tutorials/02-Channelizer-Using-Vitis-Libraries/
- AI_Engine_Development/AIE-MLv2/Design_Tutorials/06-farrow_filter/
- Vitis_System_Design/Design_Tutorials/03-Versal_AI_Edge_Gen2_Design_Flow/
- Vitis_System_Design/Design_Tutorials/04-Versal_AIE_Advanced_Flow_VSS_VMA_NPM/
- Vitis_System_Design/Design_Tutorials/05-Versal_Segmented_configuration_Petalinux_Flow/
- Embedded_Software/Feature_Tutorials/02-Debugging/5-ps_trace/

### Tutorial Updates

- Revamped Getting Started tutorial to include new features  
    - Getting_Started/Vitis/Versal_w_EDF/
    - Getting_Started/Vitis/Versal_w_PetaLinux/

## 2025.2 (Dec. 4, 2025)

### New Tutorials

- AI_Engine_Development/AIE-MLv2/Feature_Tutorials/01-aie-mlv2_a_to_z/
- AI_Engine_Development/AIE-MLv2/Design_Tutorials/01-Radio-ML/ 
- AI_Engine_Development/AIE/Feature_Tutorials/27-system-timeline/

### Tutorial Updates

- Removed a few tutorials due to discontinued feature support or replacement by consolidated and updated content.
    - Vitis_HLS/Feature_Tutorials/01-using_code_analyzer/
    - Vitis_HLS/Design_Tutorials/01-Polynomial_Vectorization/
    - Vitis_Platform_Creation/Design_Tutorials/01-Edge-KV260/
    - AI_Engine_Development/AIE/Feature_Tutorials/18-aie_a_to_z_custom_linux_platform/

### EoU Improvements

- Introduce a new sub-category `AIE-MLv2` under `AI_Engine_Development` to host new tutorials focused on Versal Gen2 devices with AI Engine ML v2 architecture.

</details>

<details close>
    <summary>2025.1 Release</summary>

## 2025.1_update (Sep. 10, 2025)

### New Tutorials

- Embedded_Software/Feature_Tutorials/05-vitis_version_control/

## 2025.1_update (Jul. 28, 2025)

### New Tutorials

- AI_Engine_Development/AIE/Feature_Tutorials/26-gentle_intro_to_aie_kernel_programming/

## 2025.1_update (Jul. 13, 2025)

- Updated headers for all non-licensing Markdown files.

## 2025.1_update (Jun. 27, 2025)

### New Tutorials

- Vitis_System_Design/Feature_Tutorials/01-Vitis_Functional_Simulation/

### Tutorial Updates

- AI_Engine_Development/AIE/Feature_Tutorials/23-AIE_independent_graphs/

## 2025.1 (Jun. 16, 2025)

### New Tutorials

- AI_Engine_Development/AIE-ML/Feature_Tutorials/07-tiling-parameters/
- AI_Engine_Development/AIE/Design_Tutorials/21-Back-Projection-SAR/
- Vitis_System_Design/Design_Tutorials/02-Versal_Vitis_Subsystem_Flow/
- Vitis_System_Design/Feature_Tutorials/02-Vitis_Subsystem_Simulation/

### Tutorial Updates

- Revamped 2 tutorials to include new features  
    - Getting_Started/Vitis/
    - Vitis_Platform_Creation/Feature_Tutorials/03_Vitis_Export_To_Vivado/
- Relocated a tutorial for better organization 
    - New location: Vitis_System_Design/Design_Tutorials/01-Versal_Custom_Thin_Platform_Extensible_System/ 
- Removed a tutorial to steamline content. 
    - AI_Engine_Development/AIE/Feature_Tutorials/16-external-traffic-generator-aie/

### EoU Improvements

- Introduce a new category `Vitis_System_Design` to host new tutorials focused on system design flows.
- Remove tutorials from the `Hardware_Acceleration` category in this branch. These tutorials are still available in previous branches. 

</details>

<details close>
    <summary>2024.2 Release</summary>

## 2024.2_update (Feb. 25, 2025) 
### New Tutorials
- AI_Engine_Development/AIE-ML/Feature_Tutorials/06-gemm/

## 2024.2_update (Jan. 23, 2025)
### New Tutorials
- AI_Engine_Development/AIE/Feature_Tutorials/25-AIE-kernel-optimization/

## 2024.2_update (Dec. 20, 2024)
### New Tutorials
- AI_Engine_Development/AIE/Feature_Tutorials/23-AIE_independent_graphs/
- AI_Engine_Development/AIE/Design_Tutorials/20-TDM-Mixer/

## 2024.2 (Nov. 27, 2024)
### New Tutorials
- AI_Engine_Development/AIE-ML/Design_Tutorials/07-Channelizer-Using-Vitis-Libraries/
- AI_Engine_Development/AIE-ML/Design_Tutorials/08-MNIST-ConvNet/

### Tutorial Updates
- Tutorials showcasing features already demonstrated in other AIE tutorials have been removed from the repository to streamline content.
    - AI_Engine_Development/AIE/Feature_Tutorials/12-axis-traffic-generator/
    - AI_Engine_Development/AIE/Feature_Tutorials/19-aie_external_io_sv/
    - AI_Engine_Development/AIE/Feature_Tutorials/22-Performance-Validation-in-Analysis-View/ 
    - AI_Engine_Development/AIE-ML/Feature_Tutorials/22-Performance-Validation-in-Analysis-View/ 
- The Hardware_Acceleration category tutorials are now in `deprecation` mode. These tutorials will be officially removed from the repository in 2025. However, users can continue accessing them by checking out a branch corresponding to an earlier version of the tools.
</details>

<details close>
    <summary>2024.1 Release</summary>

## 2024.1_update (Oct. 14, 2024)
### New Tutorials
- AI_Engine_Development/AIE-ML/Design_Tutorials/06-farrow_filter/

## 2024.1_update (Oct. 2, 2024)
### New Tutorials
- AI_Engine_Development/AIE/Design_Tutorials/18-MUSIC-Algorithm/
- AI_Engine_Development/AIE/Design_Tutorials/19-Softmax-Function/
- AI_Engine_Development/AIE-ML/Design_Tutorials/05-Softmax-Function/

## 2024.1_update (Sep. 10, 2024)
### New Tutorials
- AI_Engine_Development/AIE/Feature_Tutorials/24-aie_pl_interface/
- Vitis_HLS/Design_Tutorials/01-Polynomial_Vectorization/

## 2024.1_update (Aug. 8, 2024)
### New Tutorials
- AI_Engine_Development/AIE-ML/Design_Tutorials/04-AIE-API-based-FFT-for-many-instances-applications/

## 2024.1 (Jun. 14, 2024)
### New Tutorials 
- AI_Engine_Development/AIE/Design_Tutorials/16-1M-Point-FFT-32Gsps/
- AI_Engine_Development/AIE/Design_Tutorials/17-Hough-Transform/
- AI_Engine_Development/AIE/Feature_Tutorials/22-Performance-Validation-in-Analysis-View/ 
- AI_Engine_Development/AIE-ML/Feature_Tutorials/22-Performance-Validation-in-Analysis-View/ 

### Tutorial Updates
- The tutorials under Hardware_Acceleration category are in "regression" mode, meaning we will run regression tests on 2024.1 and newer versions, but will not make any feature updates other than bug fixes.
- Update tutorials to use the Vitis Unified CLI
- Provide equivalent python scripts for GUI-based tutorials
</details>

<details close>
    <summary>2023.2 Release</summary>

## 2023.2_update (Mar. 22, 2024)
### New Tutorials
- AI_Engine_Development/AIE/Design_Tutorials/14-Bitonic-Sorting/
- AI_Engine_Development/AIE/Design_Tutorials/15-farrow_filter/ 

## 2023.2_update (Feb. 19, 2024)
### New Tutorials
- AI_Engine_Development/AIE-ML/Design_Tutorials/03-AIE-ML-lenet_tutorial/
- AI_Engine_Development/AIE/Design_Tutorials/13-FFT-DFT-on-AIE/
- AI_Engine_Development/AIE/Feature_Tutorials/21-two_tone_filter/ 

## 2023.2_update (Jan. 31, 2024)
### New Tutorials
- Vitis_HLS/Design_Tutorials/02-Beamformer/
- Vitis_HLS/Feature_Tutorials/01-using_code_analyzer/
- Vitis_HLS/Feature_Tutorials/02-Beamformer_Analysis/
- AI_Engine_Development/AIE-ML/Design_Tutorials/02-Prime-Factor-FFT/
- AI_Engine_Development/AIE/Design_Tutorials/12-IFFT64K-2D/
- Embedded_Software/Feature_Tutorials/02-Debugging/

## 2023.2_update (Jan. 11, 2024)
### New Tutorials
- Embedded_Software/Feature_Tutorials/01-user_managed_mode/
- Embedded_Software/Feature_Tutorials/03-vitis_classic_to_unified_migration/
- Embedded_Software/Feature_Tutorials/04-vitis_scripting_flows/

## 2023.2 (Nov. 1st, 2023)
### New Tutorials 
- AI_Engine_Development/AIE-ML/Design_Tutorials/01-AIE-ML-programming-and-optimization/
- AI_Engine_Development/AIE/Feature_Tutorials/20-aiecompiler-features/ 
- Embedded_Software/Getting_Started/

### Tutorial Updates
- Update existing AIE feature tutorials to work with AIE-ML
    - AI_Engine_Development/AIE-ML/Feature_Tutorials/02-using-gmio/
    - AI_Engine_Development/AIE-ML/Feature_Tutorials/03-rtp-reconfiguration/
    - AI_Engine_Development/AIE-ML/Feature_Tutorials/04-packet-switching/
    - AI_Engine_Development/AIE-ML/Feature_Tutorials/05-AI-engine-versal-integration/
    - AI_Engine_Development/AIE-ML/Feature_Tutorials/20-aiecompiler-features/
- Tutorials that contain GUI design flow have been updated to work with the Unified IDE, which has become the default GUI in Vitis 2023.2 
- Updated tutorials to use the Vitis Unified CLI

### EoU Improvements
- Add an additional level under AI_Engine_Development to host tutorials targeting AIE and AIE-ML.
    - AI_Engine_Development/AIE
    - AI_Engine_Development/AIE-ML
    
</details>

<details close>
    <summary>2023.1 Release</summary>

## 2023.1_update (Sep. 21th, 2023)
### New Tutorials 
- AI_Engine_Development/Design_Tutorials/05-Prime-Factor-FFT/
- AI_Engine_Development/Design_Tutorials/09-ddc_chain/
- AI_Engine_Development/Design_Tutorials/11-Bilinear_Interpolation/

## 2023.1_update (Jul. 27th, 2023)
### New Tutorials 
- Vitis_Platform_Creation/Feature_Tutorials/04_platform_validation/
### Tutorial Updates
- Revamping the AI Engine debug walkthrough tutorial by using a smaller design for fast iteration and adding more features. 
    - AI_Engine_Development/Feature_Tutorials/09-debug-walkthrough/
### EoU Improvements
- Rewrite the README pages to help users locate tutorials and get help
    - AI_Engine_Development/README
    - Vitis_Platform_Creation/README

## 2023.1_update (Jun. 12th, 2023)
### New Tutorials 
- Vitis_Platform_Creation/Feature_Tutorials/03_Vitis_Export_To_Vivado/

### Tutorial Updates
- Provided an updated description and screenshots to help users leverage the new Vitis Unified IDE for design development.
    - Getting_Started/Vitis_HLS/
    - AI_Engine_Development/Feature_Tutorials/05-AI-engine-versal-integration/

## 2023.1 (May 24th, 2023)
### New Tutorials 
- AI_Engine_Development/Design_Tutorials/04-Polyphase-Channelizer/

### Tutorial Updates
- Updated the description and included screenshots to guide users on analyzing design performance using the Analysis view in Vitis Unified IDE. This replaces the deprecated Vitis Analyzer.
    - AI_Engine_Development/Feature_Tutorials/13-aie-performance-analysis/
    - AI_Engine_Development/Feature_Tutorials/14-implementing-iir-filter/
    - Hardware_Acceleration/Design_Tutorials/01-convolution-tutorial/
    - Hardware_Acceleration/Design_Tutorials/02-bloom/
    - Hardware_Acceleration/Design_Tutorials/06-cholesky-accel/
    - Hardware_Acceleration/Design_Tutorials/07-host-code-opt/
    - Hardware_Acceleration/Feature_Tutorials/02-mixing-c-rtl-kernels/
    - Hardware_Acceleration/Feature_Tutorials/04-mult-ddr-banks/
- Provided an updated description and screenshots to help users leverage the new Vitis Unified IDE for design development.
    - Getting_Started/Vitis_Platform/
- Update license to MIT, as well as legal attribution in code. 

### EoU Improvements
- Some of the tutorials have been restructured to improve user experience.
</details>

<details close>
    <summary>2022.2 Release</summary>

## 2022.2_update (Mar 1st, 2023)
### New Tutorials 
- Developer_Contributed/02-AIE_DSP_with_Makefile_and_GUI/
- Developer_Contributed/03-HLS_Code_Optimization/   
    
## 2022.2 (Nov 2nd, 2022)
### New Tutorials 
- Vitis_Platform_Creation/Design_Tutorials/04_Edge_VCK190_DFX/ 
- AI_Engine_Development/Design_Tutorials/10-GeMM_AIEvsDSP/
- AI_Engine_Development/Feature_Tutorials/19-aie_external_io_sv/

### Tutorial Updates
- Hardware_Acceleration/Design_Tutorials/10-get_moving_with_alveo/
    - moved from Hardware_Acceleration/Introduction/

### EoU Improvements
- New look of the landing page and a new FAQs page of Vitis-Tutorials. 
- New Introduction page of Vitis_Platform_Creation and Hardware_Acceleration to make searching for tutorials with specific flows easier and help users choose the proper tutorials for their needs.
- Some of the tutorials have been restructured to improve user experience.

</details>

<details close>
    <summary>2022.1 Release</summary>

## 2022.1_update (Sep 15th, 2022)
### New Tutorials 
- AI_Engine_Development/Feature_Tutorials/18-aie_a_to_z_custom_linux_platform/
- Hardware_Acceleration/Design_Tutorials/09-sssp-application/
- Hardware_Acceleration/Feature_Tutorials/10-p2p-card-to-card/
### Tutorial Updates
- AI_Engine_Development/Feature_Tutorials/17-RTL-IP-with-AIE-Engines/
   - moved from AI_Engine_Development/Design_Tutorials/04-custom-platform-emulation

## 2022.1 (May 6th, 2022)
### EoU Improvements
- New Introduction page of AI Engine Development category to make searching for tutorials with specific flows easier and help users choose the proper tutorials for their needs.
- New CHANGELOG page of the Vitis-Tutorials repository. Revision history information has also been added to several tutorials. 
- Some of the tutorials on platform creation and AIE development have been restructured to improve user experience.
- Add Vitis IDE support for some of the AIE feature tutorials, the supported tutorials can be downloaded as an example template to be added to a project and running in Vitis IDE.
### New Tutorials 
- Getting_Started/Vitis/Vitis_Platform/
- Vitis_Platform_Creation/Feature_Tutorials/02_platform_creation_petalinux_component/	
- AI_Engine_Development/Feature_Tutorials/16-external-traffic-generator-aie/
- Hardware_Acceleration/Design_Tutorials/08-alveo_aurora_kernel/
- Hardware_Acceleration/Feature_Tutorials/09-using-ethernet-on-alveo/
### Tutorial Updates
- Developer_Contributed/01-Versal_Custom_Thin_Platform_Extensible_System/  
    - Add lpddr4 to the platform; Add Yocto support; Add HW_Emu support. 
- Hardware_Acceleration/Design_Tutorials/03-rtl_stream_kernel_integration/ 
    - Introduce XRT Native API to replace OpenCL API.
- AI_Engine_Development/Feature_Tutorials/14-implementing-iir-filter/
    - Add part II 

</details>



<p class="sphinxhide" align="center"><sub>Copyright © 2020–2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
