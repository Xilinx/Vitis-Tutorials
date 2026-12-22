#!/bin/sh
#******************************************************************************
# Copyright (C) 2022-2026 Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#******************************************************************************
################################################################
# Clone the boot components into
# the directory containing this script (bma_component).
#
#   soc-prebuilt-firmware (xlnx_rel_v2026.2) is cloned into <output-dir>; EDF_BOOT_BOARD names the board folder in it
#
# Optional inputs, taken from the environment (set by
# "make all EDF_BOOT_COMP=<dir>"):
#   EDF_BOOT_COMP  local directory whose contents replace the EDF_BOOT_COMP
#                  output folder instead of cloning soc-prebuilt-firmware.
# A repo is cloned only when its output folder is not already a git clone.
#
# Usage: EDF_BOOT_BOARD=<board>-versal ./bma_comp.sh [output-dir]
################################################################

script_dir=$(cd "$(dirname "$0")" && pwd)
out_dir="${1:-$script_dir}"

# user-provided inputs (env), read before the output variables reuse the names
EDF_BOOT_COMP_INPUT=${EDF_BOOT_COMP:-}

EDF_BOOT_COMP="$out_dir/soc-prebuilt-firmware"

# Clone <branch> (branch or tag) of <url> into <dest>, unless <dest> is already a git clone
clone_repo() {
    url=$1
    branch=$2
    dest=$3

    if [ -d "$dest/.git" ]; then
        echo "INFO: $dest is already a git clone, skipping clone"
        return
    elif [ -e "$dest" ]; then
        echo "INFO: $dest is not a git clone (user-provided copy?), re-cloning"
    fi

    # clone to a temp dir first so a failed clone leaves the old copy intact
    echo "INFO: cloning $url ($branch) -> $dest"
    rm -rf "$dest.new"
    if ! git clone "$url" -b "$branch" "$dest.new"; then
        echo "ERROR: git clone of $url failed" >&2
        rm -rf "$dest.new"
        exit 1
    fi
    rm -rf "$dest"
    mv "$dest.new" "$dest"
}

# Replace the contents of <dest> with the user-provided directory <input>
use_local_copy() {
    name=$1
    input=$2
    dest=$3
    if [ ! -d "$input" ]; then
        echo "ERROR: $name path $input is not a directory" >&2
        exit 1
    fi
    echo "INFO: replacing contents of $dest with $input"
    rm -rf "$dest"
    mkdir -p "$dest"
    cp -a "$input"/. "$dest"/
}
EDF_BOOT_COMP_URL=https://github.com/Xilinx/soc-prebuilt-firmware.git
EDF_BOOT_COMP_BRANCH=xlnx_rel_v2026.2
if [ -n "$EDF_BOOT_COMP_INPUT" ]; then
    use_local_copy EDF_BOOT_COMP "$EDF_BOOT_COMP_INPUT" "$EDF_BOOT_COMP/${EDF_BOOT_BOARD:?EDF_BOOT_BOARD must be set}"
    EDF_BOOT_COMP_SOURCE="user input EDF_BOOT_COMP=$EDF_BOOT_COMP_INPUT/${EDF_BOOT_BOARD:?EDF_BOOT_BOARD must be set} (optional Makefile param)"
else
    clone_repo "$EDF_BOOT_COMP_URL" "$EDF_BOOT_COMP_BRANCH" "$EDF_BOOT_COMP"
    EDF_BOOT_COMP_SOURCE="git clone of $EDF_BOOT_COMP_URL ($EDF_BOOT_COMP_BRANCH) by $(basename "$0")"
fi

echo "EDF_BOOT_COMP = $EDF_BOOT_COMP"
echo "EDF_BOOT_COMP source: $EDF_BOOT_COMP_SOURCE"
