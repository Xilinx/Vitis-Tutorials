//
// Copyright (C) 2023-2026, Advanced Micro Devices, Inc. All rights reserved.
// SPDX-License-Identifier: MIT
//
// Author: Mark Rollins

#include "transpose0_graph.h"

using namespace adf;

class dut_graph : public graph {
  transpose0_graph dut;
public:
  input_plio  sig_i;
  output_plio sig_o;
  dut_graph( void )
  {
    sig_i =  input_plio::create("PLIO_i",plio_64_bits,"data/sig_i.txt");
    sig_o = output_plio::create("PLIO_o",plio_64_bits,"data/sig_o.txt");
    connect<stream>(sig_i.out[0],dut.sig_i);
    connect<stream>(dut.sig_o,sig_o.in[0]);
  }
};

// Instantiate AIE graph:
dut_graph aie_dut;

// Initialize and run the graph:
int main(void)
{
  aie_dut.init();
  aie_dut.run(2);               // Four 1008-pt transforms per graph iteration
  aie_dut.end();

  return 0;
}
