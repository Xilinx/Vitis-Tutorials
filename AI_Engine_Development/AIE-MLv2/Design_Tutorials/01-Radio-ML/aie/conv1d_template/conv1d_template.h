//
// Copyright (C) 2024-2026, Advanced Micro Devices, Inc. All rights reserved.
// SPDX-License-Identifier: MIT
//
// Author: Faisal El-Shabani

#pragma once

#include <adf.h>
#include <aie_api/aie.hpp>

using namespace adf;

template<unsigned NSAMP, unsigned NNODES, unsigned KERNEL_SIZE, unsigned NWEIGHTS, unsigned NSPLIT>
class conv1d_template {
public:
  typedef bfloat16  TT_DATA;
private:

public:
  // Constructor:
  conv1d_template( void );

  // Run:
  void run( input_buffer<TT_DATA>&        __restrict data_i,
            const TT_DATA              (&weights)[NWEIGHTS],
            const TT_DATA              (&biases)[NNODES],
            output_buffer<TT_DATA>&       __restrict data_o);

  static void registerKernelClass( void )
  {
    REGISTER_FUNCTION( conv1d_template::run );
  }
};

// ------------------------------------------------------------
// Compute Patterns
// ------------------------------------------------------------

#define COMPUTE_PATTERN_API(COMPUTE0,COMPUTE1,COMPUTE2,COMPUTE3,DATA0,DATA1,DATA2,DATA3,DATA4,OFFSET) \
  weights_reg = *p_weights++;                                                                         \
  data_reg0  = aie::shuffle_down_fill(DATA0,DATA1,OFFSET);                                            \
  COMPUTE0.mac(data_reg0,weights_reg);                                                                \
  data_reg1  = aie::shuffle_down_fill(DATA1,DATA2,OFFSET);                                            \
  COMPUTE1.mac(data_reg1,weights_reg);                                                                \
  data_reg2  = aie::shuffle_down_fill(DATA2,DATA3,OFFSET);                                            \
  COMPUTE2.mac(data_reg2,weights_reg);                                                                \
  data_reg3  = aie::shuffle_down_fill(DATA3,DATA4,OFFSET);                                            \
  COMPUTE3.mac(data_reg3,weights_reg);
