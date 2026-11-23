#!/bin/bash
export XILINX_XRT=/usr
for i in $(seq 1 60); do
    ls /dev/dri/renderD* 2>/dev/null && break
    sleep 1
done
if ! ls /dev/dri/renderD* >/dev/null 2>&1; then
    echo "ERROR: DRM device not ready after 60s"
    exit 1
fi
./host.exe a.xclbin
