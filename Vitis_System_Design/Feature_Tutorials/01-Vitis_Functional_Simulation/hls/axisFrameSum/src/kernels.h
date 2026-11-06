//
// Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
// SPDX-License-Identifier: MIT
//

#ifndef _AXIS_FRAME_SUM_KERNELS_H_
#define _AXIS_FRAME_SUM_KERNELS_H_

#include "ap_axi_sdata.h"
#include "hls_stream.h"

typedef ap_axiu<32, 0, 0, 0> beat_t;

void frame_sum(hls::stream<beat_t>& in, hls::stream<beat_t>& out);

#endif
