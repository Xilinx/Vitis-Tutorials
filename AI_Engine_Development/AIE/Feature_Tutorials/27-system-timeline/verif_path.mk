#
#Copyright (C) 2025-2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT
#

# Version Number TOOLV must be defined (common.mk should be called before)


###
# Guarding Checks. Do not modify.
###
check_defined = \
	$(strip $(foreach 1,$1, \
		$(call __check_defined,$1,$(strip $(value 2)))))

__check_defined = \
	$(if $(value $1),, \
		$(error Undefined $1$(if $2, ($2))))

guard-YOCTO_ARTIFACTS:
	$(call check_defined, YOCTO_ARTIFACTS, Set to EDF Yocto artifacts directory)

guard-CXX:
	$(call check_defined, CXX, Set by EDF SDK environment)

guard-SDKTARGETSYSROOT:
	$(call check_defined, SDKTARGETSYSROOT, Set by EDF SDK environment)
