#
# Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: X11
#
# Author Derek Hagen

# Vitis CLI to build a platform for embedded SW
import os
import vitis

client = vitis.create_client()
client.set_workspace(path="build_pfm")

curr_dir = os.getcwd()
xsa_fixed = os.environ['XSA_FIXED']
linux_machine = os.environ['LINUX_MACHINE']
cpu_type = os.environ['PS_DOMAIN']
board_name = os.environ['BOARD_NAME']
dtsi_dir = curr_dir+"/../linux/src/"+board_name+"/recipes-bsp/device-tree/files/system-user.dtsi"
adv_options = client.create_advanced_options_dict(user_dtsi=dtsi_dir,dt_zocl="1")
print(adv_options)
platform = client.create_platform_component(name = "pfm", hw_design = curr_dir+"/"+xsa_fixed, os = "standalone", cpu = cpu_type, domain_name = "standalone_"+cpu_type, advanced_options = adv_options, compiler = "gcc")

# Add libraries and regenerate BSP
bare_domain = platform.get_domain(name = "standalone_"+cpu_type)
status = bare_domain.set_lib(lib_name="aiebaremetal", path="$ENV{XILINX_VITIS}/data/embeddedsw/XilinxProcessorIPLib/drivers/aiebaremetal_v1_0")
status = bare_domain.set_lib(lib_name="xilffs", path="$ENV{XILINX_VITIS}/data/embeddedsw/lib/sw_services/xilffs_v5_7")
status = bare_domain.set_lib(lib_name="xilfpga", path="$ENV{XILINX_VITIS}/data/embeddedsw/lib/sw_services/xilfpga_v6_10")
status = bare_domain.regenerate()

#xrt_domain = platform.add_domain(cpu = cpy_type,os = "linux",name="linux_xrt",display_name="linux_xrt")
#status = xrt_domain.set_bif(path=curr_dir+"/../linux/src/"+board_name+"/boot_custom.bif")
#status = xrt_domain.set_boot_dir(path=curr_dir+"/../linux/"+linux_machine+"/images/linux"+linux_machine)

status = platform.build()

vitis.dispose()
