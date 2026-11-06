//
// Copyright (C) 2026, Advanced Micro Devices, Inc. All rights reserved.
// SPDX-License-Identifier: MIT
//

#include "kernels.h"

// Route each beat by TDEST[0], increment TUSER, pass TID and TLAST through.
void axis_router(hls::stream<pkt_t>& in, hls::stream<pkt_t>& out0, hls::stream<pkt_t>& out1)
{
    pkt_t beat;
    do {
        beat = in.read();
        beat.user = beat.user + 1;
        if (beat.dest[0] == 0)
            out0.write(beat);
        else
            out1.write(beat);
    } while (!beat.last);
}

// Swap the two 32-bit halves of every 64-bit beat.
void swap_pairs(hls::stream<pair_t>& in, hls::stream<pair_t>& out)
{
    pair_t beat;
    do {
        beat = in.read();
        beat.data = (beat.data(31, 0), beat.data(63, 32));
        out.write(beat);
    } while (!beat.last);
}
