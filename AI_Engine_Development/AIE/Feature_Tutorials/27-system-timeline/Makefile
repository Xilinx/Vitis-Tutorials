#
#Copyright (C) 2025-2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT
#

include ./common.mk
include ./verif_path.mk


#########################################
#
# SYSTEM FILENAMES
#
########################################
XSA   := ${PNAME}.xsa
HOST_EXE := host.exe
HOST_API_EXE := host_api.exe
LIBADF  := $(AIE_DIR)/libadf.a


##########################################################################################################################################################
### DO NOT MODIFY BELOW THIS LINE UNLESS NECESSARY
################################################################################################################################################

KERNEL_CPP := $(KERNELS_DIR)/gen2s_$(DATAW)_$(PLIOW).cpp \
				$(KERNELS_DIR)/s2mm_$(DATAW)_$(PLIOW).cpp
XO_FILES := $(subst .cpp,.xo,$(KERNEL_CPP))

XOS      = $(XO_FILES)
VCC      = v++
VPP_SPEC = $(ADDON_DIR)/system_$(strip $(NAntenna)).cfg
VPP_FLAGS =--save-temps --verbose --config ${VPP_SPEC}

ifeq ($(strip $(ENABLE_TRACE)),true)
	VPP_FLAGS += --profile.data all:all:all
endif

.PHONY: clean data

disp:
	echo $(KERNELS_DIR)
	echo $(XOS)



###
.PHONY: all_hw run upd_host_hw aie postaie data aiesim aieviz aiesim-fifo compareaie x86 x86sim comparex86
.PHONY: sd_card sd_card_combined copy_bin insert_image


######################################################################
#
#   Full chains
#
######################################################################

build_hw:
	make TARGET=hw  clean data aie kernels xclbin host package

sd_card:
	make build_hw sd_card_combined copy_bin insert_image

run_test:
ifeq ($(TARGET),hw)
	@echo "Run on hardware board - follow instructions in README.md"
endif

upd_host_hw:
	make TARGET=hw host package

######################################################################
#
#   AIE Compilation/Simulation
#
######################################################################
aie:
	make -C $(AIE_DIR) aie

postaie:
	make -C $(AIE_DIR) aie  XSA=../${PNAME}.xsa

data:
	make -C $(AIE_DIR)  data

aiesim:
	make -C $(AIE_DIR)  aiesim

aieviz:
	make -C $(AIE_DIR)  aieviz

simviz:
	make -C $(AIE_DIR)  simviz

x86:
	make -C $(AIE_DIR) x86

x86sim:
	make -C $(AIE_DIR) x86sim

######################################################################
#
#   PL Kernels compilation
#
######################################################################

kernels: ${XOS}
${XOS}:
	make -C pl_kernels/ PLATFORM=${PLATFORM}  all


######################################################################
#
#   System Link
#
######################################################################

xclbin: ${XSA}
${XSA}: ${LIBADF} ${VPP_SPEC} ${XOS}
	${VCC} -g -l --platform ${PLATFORM} ${XOS} ${LIBADF} -t ${TARGET} ${VPP_FLAGS} -o $@

$(VPP_SPEC):
	make -C $(ADDON_DIR) all

######################################################################
#
#   PS host code compilation
#
######################################################################

host: guard-CXX guard-SDKTARGETSYSROOT ${HOST_EXE}
${HOST_EXE}: $(HOST_DIR)/*.cpp
	make -C $(HOST_DIR) AIE_DIR=$(AIE_DIR)  all


######################################################################
#
#   Packaging --> SD Card Image
#        and creates directory to Store Profile Data
#
######################################################################

package: package_${TARGET}
package_${TARGET}: ${LIBADF} ${XSA} ${HOST_EXE}
	${VCC} -p -t ${TARGET} -f ${PLATFORM} \
		--package.defer_aie_run \
		--package.sd_dir $(AIE_DIR)/data \
		--package.sd_file $(ADDON_DIR)/embedded_exec.sh \
		--package.sd_file $(ADDON_DIR)/xrt.ini \
		--package.sd_file $(ADDON_DIR)/newdir \
		--package.sd_file $(ADDON_DIR)/newdir_api \
		--package.sd_file ${HOST_EXE} ${XSA} ${LIBADF} \
		--package.sd_file ${HOST_API_EXE} \
		-o a.xclbin
	mkdir -p ProfileData

######################################################################
#
#   EDF SD Card Image Targets
#
######################################################################

sd_card_combined: guard-YOCTO_ARTIFACTS
	rm -rf $(EDF_COMBINED)
	mkdir -p $(EDF_COMBINED)
	xz -dc $(YOCTO_ARTIFACTS)/$(BOARD_PREBUILT)/edf-platform-disk-image-amd-cortexa72-common*multidomain*.wic.xz > $(EDF_COMBINED)/$(WIC_FILE)

copy_bin:
	rm -f $(QEMU_DEFAULT_BIN)
	cp $(VPP_BOOT_BIN) $(QEMU_DEFAULT_BIN)
	rm -f $(EDF_COMBINED)/boot.bin
	ln -sf $(BOARD_BOOT_BIN) $(EDF_COMBINED)/boot.bin

insert_image:
	bash -c '\
	unset LD_LIBRARY_PATH; \
	source $(YOCTO_ARTIFACTS)/amd-cortexa72-common_meta-edf-app-sdk/sdk/environment-setup-cortexa72-cortexa53-amd-linux; \
	wic cp --sector-size=512 $(EDF_COMBINED)/boot.bin $(EDF_COMBINED)/$(WIC_BOOT_PARTITION); \
	wic cp --sector-size=512 $(ADDON_DIR)/embedded_exec.sh $(EDF_COMBINED)/$(WIC_PARTITION); \
	wic cp --sector-size=512 $(ADDON_DIR)/xrt.ini $(EDF_COMBINED)/$(WIC_PARTITION); \
	wic cp --sector-size=512 $(HOST_EXE) $(EDF_COMBINED)/$(WIC_PARTITION); \
	wic cp --sector-size=512 $(HOST_API_EXE) $(EDF_COMBINED)/$(WIC_PARTITION); \
	wic cp --sector-size=512 a.xclbin $(EDF_COMBINED)/$(WIC_PARTITION); \
	echo "Images inserted into $(WIC_FILE)"'

######################################################################
#
#   Clean functions
#
######################################################################

clean:
	rm -rf _x v++_* ${XOS} ${OS} ${LIBADF} *.o.* *.o *.xpe *.xo.*  \
	    	vek280*.xclbin* vck190*.xclbin* *.xsa *.log *.jou xnwOut Work Map_Report.csv \
	    	ilpProblem* sol.db drivers .Xil *bin *BIN *.bif launch_hw_emu.sh cfg emu_qemu_scripts \
			[!d]*.json  *.txt *.wdb *.wcfg *.pdi v++.package_summary sim qemu_dts_files sd_card sd_card.img \
			dtb_creation.sh .ipcache *summary *.sh .AIE_SIM_CMD_LINE_OPTIONS .crashReporter logs .wsdata sd_card_*_SysLevelTrace.zip _ide \
			analyzer_input baremetal_metadata_package.cpp \
			edf_sd_card_images
	make -C ${AIE_DIR} clean
	make -C ${KERNELS_DIR} clean
	make -C ${HOST_DIR} clean

clean-all: clean
	make clean
	make -C ${AIE_DIR} clean-all

soft-clean:
	make -C ${AIE_DIR} soft-clean
	
clean-git: clean-all
	rm -rf ProfileData
	rm -rf images/Thumbs.db

