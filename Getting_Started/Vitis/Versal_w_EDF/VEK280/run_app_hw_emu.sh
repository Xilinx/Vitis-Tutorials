#!/bin/bash

#/*
#Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
#SPDX-License-Identifier:MIT
#*/

# if [ -f vek280.dtbo ]; then
#     echo "INFO: Applying zocl device-tree overlay via fpgautil..."
#     fpgautil -o vek280.dtbo || echo "WARNING: fpgautil overlay apply failed (rc=$?)"
# else
#     echo "WARNING: vek280.dtbo not present; XRT may fail to find device."
# fi

export XCL_EMULATION_MODE=hw_emu

# Command to launch application. Format: <host_exe_path> <cmd_line_args>
./aieml_system krnl_aieml.xclbin
return_code=$?
if [ $return_code -ne 0 ]; then
        echo "ERROR: Embedded host run failed, RC=$return_code"
fi
echo "INFO: Embedded host run completed."
