//
// Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
// SPDX-License-Identifier: MIT
//

#include "kernels.h"

// Running sum over one TLAST-delimited frame; TLAST is passed through.
void frame_sum(hls::stream<beat_t>& in, hls::stream<beat_t>& out)
{
    ap_uint<32> sum = 0;
    beat_t beat;
    do {
        beat = in.read();
        sum += beat.data;
        beat.data = sum;
        out.write(beat);
    } while (!beat.last);
}
