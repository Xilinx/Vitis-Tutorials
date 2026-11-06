#!/bin/bash
#
# Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#
# Smoke test: run tutorial examples against the active VFS installation
# (standalone or full Vitis) in Python and, if available, MATLAB.
#
# Usage:
#   source <vfs_standalone_path>/settings64.sh
#   ./run_example.sh [example ...]
#
#   example  Example directories relative to the tutorial root
#            (default: varray hls/SumOfFour aie/GraphMultiplyByComplex)
#

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
EXAMPLES=("$@")
[[ ${#EXAMPLES[@]} -eq 0 ]] && EXAMPLES=(varray hls/SumOfFour aie/GraphMultiplyByComplex)

if [[ -z "${XILINX_VITIS}" ]]; then
    echo "ERROR: XILINX_VITIS is not set. Source <vfs_standalone_path>/settings64.sh first."
    exit 1
fi
echo "Using XILINX_VITIS=${XILINX_VITIS}"

if ! python3 -c "import vfs, varray, numpy, scipy" 2>/dev/null; then
    echo "ERROR: python3 cannot import vfs, varray, numpy and scipy."
    echo "Activate a Python environment with numpy/scipy/matplotlib (see create_venv.sh)."
    exit 1
fi

RUN_MATLAB=0
if command -v matlab >/dev/null 2>&1; then
    RUN_MATLAB=1
else
    echo "MATLAB not found on PATH: skipping MATLAB tests."
fi

export MPLBACKEND=Agg
FAILED=()
run() {
    local label=$1 dir=$2; shift 2
    echo "Running ${label}..."
    if (cd "${dir}" && "$@" > run_example.log 2>&1); then
        echo "  PASSED"
    else
        echo "  FAILED (see ${dir}/run_example.log)"
        FAILED+=("${label}")
    fi
}

for ex in "${EXAMPLES[@]}"; do
    run "${ex} (Python)" "${ROOT}/${ex}/python" python3 test.py
    [[ ${RUN_MATLAB} -eq 1 ]] && run "${ex} (MATLAB)" "${ROOT}/${ex}/matlab" matlab -batch test
done

echo ""
if [[ ${#FAILED[@]} -eq 0 ]]; then
    echo "Smoke test PASSED."
else
    echo "Smoke test FAILED: ${FAILED[*]}"
    exit 1
fi
