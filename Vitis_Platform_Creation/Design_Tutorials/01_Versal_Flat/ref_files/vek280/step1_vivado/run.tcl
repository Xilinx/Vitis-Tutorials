#/*
#Copyright (C) 2023, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT
#*/

proc numberOfCPUs {} {
    # Windows puts it in an environment variable
    global tcl_platform env
    if {$tcl_platform(platform) eq "windows"} {
        return $env(NUMBER_OF_PROCESSORS)
    }

    # Check for sysctl (OSX, BSD)
    set sysctl [auto_execok "sysctl"]
    if {[llength $sysctl]} {
        if {![catch {exec {*}$sysctl -n "hw.ncpu"} cores]} {
            return $cores
        }
    }

    # Assume Linux, which has /proc/cpuinfo, but be careful
    if {![catch {open "/proc/cpuinfo"} f]} {
        set cores [regexp -all -line {^processor\s} [read $f]]
        close $f
        if {$cores > 0} {
            return $cores
        }
    }

    # No idea what the actual number of cores is; exhausted all our options
    # Fall back to returning 1; there must be at least that because we're running on it!
    return 1
}
# EDF_BOOT_DIR holds the EDF boot-artifacts directory (the one containing
# boot.bin-extracted/), used below to build the boot-metadata archive (bma).
# The Makefile passes it as the first -tclargs value; fall back to the
# environment variable of the same name so the script also works when invoked
# directly.
if { $argc >= 1 } {
    set EDF_BOOT_DIR [lindex $argv 0]
} elseif { [info exists ::env(EDF_BOOT_DIR)] } {
    set EDF_BOOT_DIR $::env(EDF_BOOT_DIR)
} else {
    set EDF_BOOT_DIR ""
}

if {[file exists local_user_repo]} {
               file delete -force local_user_repo
               }

#unset ::env(HTTP_PROXY) 
file mkdir local_user_repo

# The environment variable XILINX_XHUB_USERAREA_ROOT_DIR is responsible for redirecting downloaded board files to local_user_repo
set ::env(XILINX_XHUB_USERAREA_ROOT_DIR) local_user_repo

xhub::get_xstores




xhub::refresh_catalog [xhub::get_xstores Vivado_example_project]
get_property LOCAL_ROOT_DIR [xhub::get_xstores Vivado_example_project]
set_param ced.repoPaths [get_property LOCAL_ROOT_DIR [xhub::get_xstores Vivado_example_project]]
xhub::install [xhub::get_xitems *ext_platform_part*]



# ------ Create Vivado Project ------
# VEK280 is handled like a customer board: start from the Versal Extensible
# Embedded Platform *part support* design and configure the board-level items
# (PS peripherals, LPDDR4 settings and LPDDR4 pins) yourself.  No board_part is
# set; the pins come from ddr.xdc.
create_project project_1 ./project_1 -part xcve2802-vsvh1760-2MP-e-S -force
create_bd_design "ext_platform_part" -mode batch
# VEK280 has LPDDR4 only (no PL DDR4), so the DDR4 NoC is not included.
instantiate_example_design -template xilinx.com:design:ext_platform_part:1.0 -design ext_platform_part -options { Include_AIE.VALUE true Include_DDR.VALUE false}
# Other options are default
# - Three clocks
# - 32 interrupt

# ---- Remove the DDR4 NoC: VEK280 has LPDDR4 only ----
# The part support design always contains both a DDR4 and an LPDDR4 memory
# controller (cips_noc/M00_INI -> noc_ddr4, cips_noc/M01_INI -> noc_lpddr4).
# Delete the DDR4 one and drop its entries from the cips_noc connection tables.
delete_bd_objs [get_bd_intf_nets cips_noc_M00_INI] [get_bd_intf_nets cips_noc_M01_INI]
delete_bd_objs [get_bd_cells noc_ddr4] [get_bd_intf_ports CH0_DDR4_0_0] [get_bd_intf_ports sys_clk0_0]

# The LPDDR4 controller is the VEK280 low-memory controller: it has the DDR_LOW0
# (2 GB at 0x0) and DDR_LOW1 (at 0x8_0000_0000) regions that Linux and U-Boot
# use as RAM, with its two channels interleaved.  It therefore needs 4 memory
# controller ports plus one more for the PMC/LPD/FPD_AXI masters, as on the
# board preset: the four CCI-NoC ports use one INI each (M00..M03) and the
# remaining cips_noc masters share M04.
set_property -dict [list CONFIG.NUM_MCP {4} CONFIG.NUM_NSI {5}] [get_bd_cells noc_lpddr4]
set_property CONFIG.NUM_NMI {5} [get_bd_cells cips_noc]
foreach pin [get_bd_intf_pins cips_noc/S0*_AXI] {
    set idx [string index [get_property NAME $pin] 2]
    set ini [expr {$idx < 4 ? $idx : 4}]
    set conn [get_property CONFIG.CONNECTIONS $pin]
    regsub {M00_INI \{[^\{\}]*(\{[^\{\}]*\}[^\{\}]*)*\}} $conn {} conn
    regsub {M01_INI} $conn "M0${ini}_INI" conn
    set_property CONFIG.CONNECTIONS $conn $pin
}
for {set i 0} {$i < 5} {incr i} {
    connect_bd_intf_net [get_bd_intf_pins cips_noc/M0${i}_INI] [get_bd_intf_pins noc_lpddr4/S0${i}_INI]
}
# INI ports S00..S03 feed memory controller ports MC_0..MC_3; the shared S04
# port uses MC_0, as on the board preset.
foreach {i mc} {0 0 1 1 2 2 3 3 4 0} {
    set_property CONFIG.CONNECTIONS "MC_${mc} {read_bw {500} write_bw {500} read_avg_burst {4} write_avg_burst {4}}" [get_bd_intf_pins noc_lpddr4/S0${i}_INI]
}

# ---- CIPS: PS-PMC peripherals of the VEK280 board ----
# SD1 (boot, SD 3.0), OSPI, GEM0 + MDIO, CAN0/1, UART0, I2C0/1, USB3 and GPIO.
set_property -dict [list CONFIG.PS_PMC_CONFIG { \
  BOOT_MODE Custom \
  CLOCK_MODE Custom \
  DDR_MEMORY_MODE Custom \
  PMC_CRP_PL0_REF_CTRL_FREQMHZ 99.999992 \
  PMC_GPIO0_MIO_PERIPHERAL {{ENABLE 1} {IO {PMC_MIO 0 .. 25}}} \
  PMC_GPIO1_MIO_PERIPHERAL {{ENABLE 1} {IO {PMC_MIO 26 .. 51}}} \
  PMC_MIO12 {{AUX_IO 0} {DIRECTION out} {DRIVE_STRENGTH 8mA} {OUTPUT_DATA default} {PULL pullup} {SCHMITT 0} {SLEW slow} {USAGE GPIO}} \
  PMC_MIO37 {{AUX_IO 0} {DIRECTION out} {DRIVE_STRENGTH 8mA} {OUTPUT_DATA high} {PULL pullup} {SCHMITT 0} {SLEW slow} {USAGE GPIO}} \
  PMC_MIO38 {{AUX_IO 0} {DIRECTION out} {DRIVE_STRENGTH 8mA} {OUTPUT_DATA high} {PULL pullup} {SCHMITT 0} {SLEW slow} {USAGE GPIO}} \
  PMC_OSPI_PERIPHERAL {{ENABLE 1} {IO {PMC_MIO 0 .. 11}} {MODE Single}} \
  PMC_QSPI_PERIPHERAL_ENABLE 0 \
  PMC_REF_CLK_FREQMHZ 33.3333 \
  PMC_SD0 {{CD_ENABLE 0} {CD_IO {PMC_MIO 24}} {POW_ENABLE 0} {POW_IO {PMC_MIO 17}} {RESET_ENABLE 0} {RESET_IO {PMC_MIO 17}} {WP_ENABLE 0} {WP_IO {PMC_MIO 25}}} \
  PMC_SD0_PERIPHERAL {{CLK_100_SDR_OTAP_DLY 0x00} {CLK_200_SDR_OTAP_DLY 0x00} {CLK_50_DDR_ITAP_DLY 0x00} {CLK_50_DDR_OTAP_DLY 0x00} {CLK_50_SDR_ITAP_DLY 0x00} {CLK_50_SDR_OTAP_DLY 0x00} {ENABLE 0} {IO {PMC_MIO 13 .. 25}}} \
  PMC_SD0_SLOT_TYPE {SD 2.0} \
  PMC_SD1 {{CD_ENABLE 1} {CD_IO {PMC_MIO 28}} {POW_ENABLE 1} {POW_IO {PMC_MIO 51}} {RESET_ENABLE 0} {RESET_IO {PMC_MIO 12}} {WP_ENABLE 0} {WP_IO {PMC_MIO 1}}} \
  PMC_SD1_PERIPHERAL {{CLK_100_SDR_OTAP_DLY 0x3} {CLK_200_SDR_OTAP_DLY 0x2} {CLK_50_DDR_ITAP_DLY 0x36} {CLK_50_DDR_OTAP_DLY 0x3} {CLK_50_SDR_ITAP_DLY 0x2C} {CLK_50_SDR_OTAP_DLY 0x4} {ENABLE 1} {IO {PMC_MIO 26 .. 36}}} \
  PMC_SD1_SLOT_TYPE {SD 3.0} \
  PMC_SMAP_PERIPHERAL {{ENABLE 0} {IO {32 Bit}}} \
  PMC_USE_PMC_NOC_AXI0 1 \
  PS_CAN0_PERIPHERAL {{ENABLE 1} {IO {PS_MIO 14 .. 15}}} \
  PS_CAN1_PERIPHERAL {{ENABLE 1} {IO {PS_MIO 16 .. 17}}} \
  PS_CRL_CAN0_REF_CTRL_FREQMHZ 160 \
  PS_CRL_CAN1_REF_CTRL_FREQMHZ 160 \
  PS_ENET0_MDIO {{ENABLE 1} {IO {PS_MIO 24 .. 25}}} \
  PS_ENET0_PERIPHERAL {{ENABLE 1} {IO {PS_MIO 0 .. 11}}} \
  PS_GEN_IPI0_ENABLE 1 \
  PS_GEN_IPI0_MASTER A72 \
  PS_GEN_IPI1_ENABLE 1 \
  PS_GEN_IPI1_MASTER A72 \
  PS_GEN_IPI2_ENABLE 1 \
  PS_GEN_IPI2_MASTER A72 \
  PS_GEN_IPI3_ENABLE 1 \
  PS_GEN_IPI3_MASTER A72 \
  PS_GEN_IPI4_ENABLE 1 \
  PS_GEN_IPI4_MASTER A72 \
  PS_GEN_IPI5_ENABLE 1 \
  PS_GEN_IPI5_MASTER A72 \
  PS_GEN_IPI6_ENABLE 1 \
  PS_GEN_IPI6_MASTER A72 \
  PS_I2C0_PERIPHERAL {{ENABLE 1} {IO {PMC_MIO 46 .. 47}}} \
  PS_I2C1_PERIPHERAL {{ENABLE 1} {IO {PMC_MIO 44 .. 45}}} \
  PS_I2CSYSMON_PERIPHERAL {{ENABLE 0} {IO {PMC_MIO 39 .. 40}}} \
  PS_IRQ_USAGE {{CH0 1} {CH1 0} {CH10 0} {CH11 0} {CH12 0} {CH13 0} {CH14 0} {CH15 0} {CH2 0} {CH3 0} {CH4 0} {CH5 0} {CH6 0} {CH7 0} {CH8 0} {CH9 0}} \
  PS_MIO7 {{AUX_IO 0} {DIRECTION in} {DRIVE_STRENGTH 8mA} {OUTPUT_DATA default} {PULL disable} {SCHMITT 0} {SLEW slow} {USAGE Reserved}} \
  PS_MIO9 {{AUX_IO 0} {DIRECTION in} {DRIVE_STRENGTH 8mA} {OUTPUT_DATA default} {PULL disable} {SCHMITT 0} {SLEW slow} {USAGE Reserved}} \
  PS_NUM_FABRIC_RESETS 1 \
  PS_PCIE1_PERIPHERAL_ENABLE 0 \
  PS_PCIE2_PERIPHERAL_ENABLE 0 \
  PS_PCIE_EP_RESET1_IO {PS_MIO 18} \
  PS_PCIE_EP_RESET2_IO {PS_MIO 19} \
  PS_PCIE_RESET {ENABLE 1} \
  PS_PL_CONNECTIVITY_MODE Custom \
  PS_TTC0_PERIPHERAL_ENABLE 1 \
  PS_TTC1_PERIPHERAL_ENABLE 1 \
  PS_TTC2_PERIPHERAL_ENABLE 1 \
  PS_TTC3_PERIPHERAL_ENABLE 1 \
  PS_UART0_PERIPHERAL {{ENABLE 1} {IO {PMC_MIO 42 .. 43}}} \
  PS_USB3_PERIPHERAL {{ENABLE 1} {IO {PMC_MIO 13 .. 25}}} \
  PS_USE_FPD_AXI_NOC0 1 \
  PS_USE_FPD_AXI_NOC1 1 \
  PS_USE_FPD_CCI_NOC 1 \
  PS_USE_M_AXI_FPD 1 \
  PS_USE_NOC_LPD_AXI0 1 \
  PS_USE_PMCPL_CLK0 1 \
  PS_USE_PMCPL_CLK1 0 \
  PS_USE_PMCPL_CLK2 0 \
  PS_USE_PMCPL_CLK3 0 \
  SMON_ALARMS Set_Alarms_On \
  SMON_ENABLE_TEMP_AVERAGING 0 \
  SMON_TEMP_AVERAGING_SAMPLES 0 } CONFIG.PS_PMC_CONFIG_APPLIED {1} CONFIG.IO_CONFIG_MODE {Custom}] [get_bd_cells CIPS_0]

# ---- LPDDR4 memory controller: VEK280 LPDDR4-3733 on a 200 MHz system clock ----
# These parameters depend on each other (speed grade, clocking mode, CAS
# latencies, derived timings), so they are applied in a single set_property
# call.  The values are the ones the VEK280 board preset uses, and they match
# the pin layout in ddr.xdc (config23, pin-efficient LPDDR4).
set_property -dict [list \
  CONFIG.MC0_CONFIG_NUM {config23} \
  CONFIG.MC_CASLATENCY {32} \
  CONFIG.MC_CASWRITELATENCY {16} \
  CONFIG.MC_CONFIG_NUM {config23} \
  CONFIG.MC_DDR_INIT_TIMEOUT {0x00038DAC} \
  CONFIG.MC_ECC_SCRUB_PERIOD {0x004835} \
  CONFIG.MC_F1_CASLATENCY {32} \
  CONFIG.MC_F1_CASWRITELATENCY {16} \
  CONFIG.MC_F1_TFAW {40000} \
  CONFIG.MC_F1_TFAWMIN {40000} \
  CONFIG.MC_F1_TRRD {10000} \
  CONFIG.MC_F1_TRRDMIN {10000} \
  CONFIG.MC_FREQ_SEL {MEMORY_CLK_FROM_SYS_CLK} \
  CONFIG.MC_INPUTCLK0_PERIOD {9738} \
  CONFIG.MC_INPUT_FREQUENCY0 {200.000} \
  CONFIG.MC_IP_TIMEPERIOD0_FOR_OP {5000} \
  CONFIG.MC_IP_TIMEPERIOD1 {625} \
  CONFIG.MC_LP4_OVERWRITE_IO_PROP {true} \
  CONFIG.MC_LP4_PIN_EFFICIENT {true} \
  CONFIG.MC_MEMORY_SPEEDGRADE {LPDDR4-3733} \
  CONFIG.MC_MEMORY_TIMEPERIOD0 {541} \
  CONFIG.MC_MEMORY_TIMEPERIOD1 {541} \
  CONFIG.MC_ODTLon {6} \
  CONFIG.MC_OP_TIMEPERIOD0 {541} \
  CONFIG.MC_OP_TIMEPERIOD1 {541} \
  CONFIG.MC_TCKE {14} \
  CONFIG.MC_TCKEMIN {14} \
  CONFIG.MC_TFAW {40000} \
  CONFIG.MC_TFAWMIN {40000} \
  CONFIG.MC_TMRD_nCK {26} \
  CONFIG.MC_TMRW_nCK {19} \
  CONFIG.MC_TOSCO_nCK {74} \
  CONFIG.MC_TRAS_nCK {78} \
  CONFIG.MC_TRCD_nCK {34} \
  CONFIG.MC_TRPAB_nCK {39} \
  CONFIG.MC_TRPPB_nCK {34} \
  CONFIG.MC_TRRD {10000} \
  CONFIG.MC_TRRDMIN {10000} \
  CONFIG.MC_TRRD_nCK {19} \
  CONFIG.MC_TRTP_nCK {14} \
  CONFIG.MC_TWR_nCK {34} \
  CONFIG.MC_TWTR_nCK {19} \
  CONFIG.MC_TXP {14} \
  CONFIG.MC_TXPMIN {14} \
  CONFIG.MC_TZQCAL_div4 {463} \
  CONFIG.MC_TZQLAT_div4 {14} \
  CONFIG.MC_TZQLAT_nCK {56} \
  CONFIG.MC_XPLL_CLKOUT1_PERIOD {1082} \
  CONFIG.MC_CHANNEL_INTERLEAVING {true} \
  CONFIG.MC_CHAN_REGION0 {DDR_LOW0} \
  CONFIG.MC_CHAN_REGION1 {DDR_LOW1} \
  CONFIG.MC_CH_INTERLEAVING_SIZE {4K_Bytes} \
  CONFIG.MC_ADDR_BIT12 {CH_SEL} \
  CONFIG.MC_ADDR_BIT13 {BA0} \
  CONFIG.MC_ADDR_BIT14 {BA1} \
  CONFIG.MC_ADDR_BIT15 {BA2} \
  CONFIG.MC_ADDR_BIT16 {RA0} \
  CONFIG.MC_ADDR_BIT17 {RA1} \
  CONFIG.MC_ADDR_BIT18 {RA2} \
  CONFIG.MC_ADDR_BIT19 {RA3} \
  CONFIG.MC_ADDR_BIT20 {RA4} \
  CONFIG.MC_ADDR_BIT21 {RA5} \
  CONFIG.MC_ADDR_BIT22 {RA6} \
  CONFIG.MC_ADDR_BIT23 {RA7} \
  CONFIG.MC_ADDR_BIT24 {RA8} \
  CONFIG.MC_ADDR_BIT25 {RA9} \
  CONFIG.MC_ADDR_BIT26 {RA10} \
  CONFIG.MC_ADDR_BIT27 {RA11} \
  CONFIG.MC_ADDR_BIT28 {RA12} \
  CONFIG.MC_ADDR_BIT29 {RA13} \
  CONFIG.MC_ADDR_BIT30 {RA14} \
  CONFIG.MC_ADDR_BIT31 {RA15} \
] [get_bd_cells noc_lpddr4]

set_property -dict [list CONFIG.FREQ_HZ {200000000}] [get_bd_intf_ports sys_clk0_1]

add_files -fileset constrs_1 -norecurse ../../ddr.xdc
import_files -fileset constrs_1 ../../ddr.xdc

remove_files ./project_1/project_1.srcs/sources_1/imports/hdl/ext_platform_part_wrapper.v
file delete -force ./project_1/project_1.srcs/sources_1/imports/hdl/ext_platform_part_wrapper.v
update_compile_order -fileset sources_1
assign_bd_address
validate_bd_design
make_wrapper -files [get_files ./project_1/project_1.srcs/sources_1/bd/ext_platform_part/ext_platform_part.bd] -top
add_files -norecurse ./project_1/project_1.gen/sources_1/bd/ext_platform_part/hdl/ext_platform_part_wrapper.v

generate_target all [get_files ext_platform_part.bd]
update_compile_order -fileset sources_1

# Build and embed the EDF boot-metadata archive (bma), mirroring the official
# 2026.2 platform sources (Xilinx_Official_Platforms/vck190_base/hw/
# xsa_scripts/boot_metadata.tcl).  v++'s --package step pulls this archive
# back out of the platform XSA to assemble BOOT.BIN: it reuses the bootgen.bif
# template and static partitions (bl31.elf, u-boot.elf, plmfw.elf, psmfw.elf)
# embedded here, substituting the application's own PDI/DTB for the EDF
# reference design's base-design.pdi/cortexa72-linux.dtb placeholders.
#
# The archive has two halves, and BOTH are required:
#   1. The board metadata checked in alongside this script under
#      zocl_dtsi_extracted/ -- bma.json, the board DTSI, the APU-Linux overlay
#      YAMLs (which carry the xlnx,zocl-alloc reserved-memory nodes) and the
#      dt-bindings include/ tree.  These are what let v++ generate a DTB with a
#      zyxclmm_drm (xlnx,zocl-versal) node, so zocl binds and XRT sees a device.
#   2. The EDF boot artifacts, copied in as a boot.bin-extracted/ SUBDIRECTORY.
# Flattening boot.bin-extracted/ into the archive root, or omitting the board
# metadata, makes v++ skip BOOT.BIN entirely with
# "[v++ 82-12113] Failed to generate BOOT.bin: A required data directory does
# not exist in bma from XSA" -- the guest then boots the generic EDF image,
# whose device tree has no zocl node, and XRT reports "No such device".
set ZOCL_DTSI_SRC [file join [file dirname [file normalize [info script]]] zocl_dtsi_extracted]
if { ![file isdirectory $ZOCL_DTSI_SRC] } {
    puts "ERROR: board metadata directory not found: $ZOCL_DTSI_SRC"
    exit 1
}
if { $EDF_BOOT_DIR eq "" || ![file isdirectory ${EDF_BOOT_DIR}/boot.bin-extracted] } {
    puts "ERROR: EDF_BOOT_DIR/boot.bin-extracted not found (EDF_BOOT_DIR=$EDF_BOOT_DIR)."
    puts "Pass the EDF boot-artifacts directory as the first -tclargs value, or"
    puts "set the EDF_BOOT_DIR environment variable, before running this script."
    exit 1
}
file delete -force zocl_dtsi_extracted metadata.bma
file copy -force $ZOCL_DTSI_SRC zocl_dtsi_extracted
file copy -force ${EDF_BOOT_DIR}/boot.bin-extracted/ zocl_dtsi_extracted/boot.bin-extracted/
exec sh -c "cd zocl_dtsi_extracted && zip -r ../metadata.bma ."
import_files -fileset sources_1 -norecurse ./metadata.bma

write_hw_platform -force ./custom_hardware_platform_hw.xsa
write_hw_platform -hw_emu -force ./custom_hardware_platform_hwemu.xsa


