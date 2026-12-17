#
#Copyright (C) 2025-2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier: MIT
#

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
	$(call check_defined, YOCTO_ARTIFACTS, Set to: path containing EDF SDK and QEMU prebuilt artifacts)
