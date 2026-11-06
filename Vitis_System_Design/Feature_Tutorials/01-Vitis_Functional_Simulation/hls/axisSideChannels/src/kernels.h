//
// Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
// SPDX-License-Identifier: MIT
//

#ifndef _AXIS_SIDE_CHANNELS_KERNELS_H_
#define _AXIS_SIDE_CHANNELS_KERNELS_H_

#include "ap_axi_sdata.h"
#include "hls_stream.h"

// AXI4-Stream with all side channels: TUSER 8 bits, TID 5 bits, TDEST 6 bits
typedef hls::axis<ap_int<32>, 8, 5, 6> pkt_t;

// Customized AXI4-Stream: 64-bit TDATA and TLAST only
typedef hls::axis<ap_uint<64>, 0, 0, 0, AXIS_ENABLE_DATA | AXIS_ENABLE_LAST> pair_t;

void axis_router(hls::stream<pkt_t>& in, hls::stream<pkt_t>& out0, hls::stream<pkt_t>& out1);

void swap_pairs(hls::stream<pair_t>& in, hls::stream<pair_t>& out);

#endif
