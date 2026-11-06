#!/bin/bash
#
# Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#
# Implementation engineer: bundle a standalone VFS installation together with
# design sources and VFS test scripts into a single hand-off archive.
#
# Usage:
#   source <Vitis_install_path>/settings64.sh
#   ./package_handoff.sh [-s <existing_vfs_standalone>] [-o <archive.tar.gz>] [example ...]
#
#   -s  Reuse an existing standalone installation instead of creating a new one
#   -o  Output archive (default: ./vfs_handoff.tar.gz)
#   example  Tutorial example directories to include, relative to the tutorial root
#            (default: varray hls/SumOfFour aie/GraphMultiplyByComplex)
#

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TUTORIAL_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
STANDALONE=""
ARCHIVE="$(pwd)/vfs_handoff.tar.gz"

while getopts "s:o:h" opt; do
    case ${opt} in
        s) STANDALONE="$(cd "${OPTARG}" && pwd)" ;;
        o) ARCHIVE="$(cd "$(dirname "${OPTARG}")" && pwd)/$(basename "${OPTARG}")" ;;
        *) sed -n '9,17p' "${BASH_SOURCE[0]}"; exit 1 ;;
    esac
done
shift $((OPTIND - 1))
EXAMPLES=("$@")
[[ ${#EXAMPLES[@]} -eq 0 ]] && EXAMPLES=(varray hls/SumOfFour aie/GraphMultiplyByComplex)

for ex in "${EXAMPLES[@]}"; do
    if [[ ! -d "${TUTORIAL_ROOT}/${ex}" ]]; then
        echo "ERROR: example not found: ${TUTORIAL_ROOT}/${ex}"
        exit 1
    fi
done

STAGING="$(mktemp -d "$(dirname "${ARCHIVE}")/vfs_handoff_staging.XXXXXX")"
trap 'rm -rf "${STAGING}"' EXIT
BUNDLE="${STAGING}/vfs_handoff"
mkdir -p "${BUNDLE}"

if [[ -n "${STANDALONE}" ]]; then
    [[ -f "${STANDALONE}/settings64.sh" ]] || { echo "ERROR: ${STANDALONE} is not a standalone VFS installation"; exit 1; }
    echo "Copying standalone VFS installation from ${STANDALONE}"
    cp -a "${STANDALONE}" "${BUNDLE}/vfs_standalone"
else
    if [[ -z "${XILINX_VITIS}" || ! -f "${XILINX_VITIS}/functional_suite/create_vfs_standalone.sh" ]]; then
        echo "ERROR: source a full Vitis installation first: source <Vitis_install_path>/settings64.sh"
        exit 1
    fi
    bash "${XILINX_VITIS}/functional_suite/create_vfs_standalone.sh" "${BUNDLE}/vfs_standalone"
fi

echo "Copying design sources and test scripts: ${EXAMPLES[*]}"
for ex in "${EXAMPLES[@]}"; do
    mkdir -p "${BUNDLE}/${ex}"
    (cd "${TUTORIAL_ROOT}/${ex}" && tar cf - --exclude=vfs_work --exclude=.Xil --exclude=__pycache__ --exclude='*.log' .) \
        | (cd "${BUNDLE}/${ex}" && tar xf -)
done
mkdir -p "${BUNDLE}/standalone_utility"
cp "${SCRIPT_DIR}/run_example.sh" "${BUNDLE}/standalone_utility/"
cp "${TUTORIAL_ROOT}/create_venv.sh" "${BUNDLE}/"

echo "Creating ${ARCHIVE}"
tar czf "${ARCHIVE}" -C "${STAGING}" vfs_handoff

echo ""
echo "Hand-off archive: ${ARCHIVE} ($(du -h "${ARCHIVE}" | cut -f1))"
echo "The recipient runs:"
echo "  tar xzf $(basename "${ARCHIVE}") && cd vfs_handoff"
echo "  ./create_venv.sh && source my-venv/bin/activate"
echo "  source vfs_standalone/settings64.sh"
echo "  ./standalone_utility/run_example.sh"
