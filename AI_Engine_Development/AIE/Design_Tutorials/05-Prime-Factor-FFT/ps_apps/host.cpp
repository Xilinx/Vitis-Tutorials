//
// Copyright (C) 2023-2026, Advanced Micro Devices, Inc. All rights reserved.
// SPDX-License-Identifier: MIT
//
// Author: Mark Rollins

#include <stdlib.h>
#include <fstream>
#include <iostream>

#include <unistd.h>
#include <xrt/xrt_device.h>
#include <xrt/xrt_kernel.h>
#include <xrt/xrt_aie.h>
#include <xrt/xrt_graph.h>
#include <xrt/experimental/xrt_ip.h>

static const char*    STR_ERROR  = "ERROR:   ";
static const char*    STR_PASSED = "PASSED:  ";
static const char*    STR_USAGE  = "USAGE:   ";
static const char*    STR_INFO   = "INFO:    ";

// ------------------------------------------------------------
// DDR Parameters
// ------------------------------------------------------------

typedef int TT_DATA;            // Assume cint16 data

static constexpr int32_t         NUM_ITER = -1; // Let the graph run and have DMA_SNK terminate things
static constexpr int32_t        LOOP_CNT_I = 16;
static constexpr int32_t        LOOP_CNT_O = 16;
static constexpr unsigned        NSTREAM_I = 2;
static constexpr unsigned        NSTREAM_O = 2;
static constexpr unsigned            DEPTH = 1008; // 8 transform x 1008-pt / 2 stream / 4 samples @ 128-bit
static constexpr unsigned DDR_WORD_DEPTH_I = NSTREAM_I * DEPTH;
static constexpr unsigned DDR_WORD_DEPTH_O = NSTREAM_O * DEPTH;
static constexpr unsigned    NUM_SAMPLES_I = DDR_WORD_DEPTH_I * 4; // 32-bit (cint16) x 4 = 128-bit PL bus (4 samples)
static constexpr unsigned    NUM_SAMPLES_O = DDR_WORD_DEPTH_O * 4; // 32-bit (cint16) x 4 = 128-bit PL bus (4 samples)

static constexpr unsigned DDR_BUFFSIZE_I_BYTES = NUM_SAMPLES_I * 4; // Each sample is 4 bytes (32-bits)
static constexpr unsigned DDR_BUFFSIZE_O_BYTES = NUM_SAMPLES_O * 4; // Each sample is 4 bytes (32-bits)
static constexpr double THROUGHPUT_TARGET = 2000;
static constexpr double THROUGHPUT_ERROR_LIMIT = 5;

static unsigned int word_count = LOOP_CNT_O * DEPTH; // # of 128-bit words on each stream

// ------------------------------------------------------------
// Main
// ------------------------------------------------------------

int main(int argc, char* argv[])
{
  //TARGET_DEVICE macro needs to be passed from gcc command line
  if (argc != 2) {
    std::cout << STR_USAGE << argv[0] <<" <xclbin>" << std::endl;
    return 1;
  }

  // ------------------------------------------------------------
  // Load XCLBIN
  // ------------------------------------------------------------

  char* xclbinFilename = argv[1];
  unsigned dev_index = 0;
  auto my_device = xrt::device(dev_index);
  std::cout << STR_PASSED << "auto my_device = xrt::device(" << dev_index << ")" << std::endl;

  auto xclbin_uuid = my_device.load_xclbin(xclbinFilename);
  std::cout << STR_PASSED << "auto xclbin_uuid = my_device.load_xclbin(" << xclbinFilename << ")" << std::endl;

  // ------------------------------------------------------------
  // Load and Run AIE graph
  // ------------------------------------------------------------

  auto my_graph  = xrt::graph(my_device, xclbin_uuid, "aie_dut");
  std::cout << STR_PASSED << "auto my_graph  = xrt::graph(my_device, xclbin_uuid, \"aie_dut\")" << std::endl;

  my_graph.reset();
  std::cout << STR_PASSED << "my_graph.reset()" << std::endl;

  // ------------------------------------------------------------
  // Load and Start DDR Source/Sink PL Kernels
  // ------------------------------------------------------------

  auto dma_src = xrt::kernel(my_device, xclbin_uuid, "pfa1008_dma_src_wrapper:{dma_src}");
  std::cout << STR_PASSED << "auto dma_src = xrt::kernel(my_device, xclbin_uuid, \"pfa1008_dma_src_wrapper:{dma_src}\")" << std::endl;

  auto dma_snk = xrt::kernel(my_device, xclbin_uuid, "pfa1008_dma_snk_wrapper:{dma_snk}");
  std::cout << STR_PASSED << "auto dma_snk = xrt::kernel(my_device, xclbin_uuid, \"pfa1008_dma_snk_wrapper:{dma_snk}\")" << std::endl;

   auto dma_snk_ip = xrt::ip(my_device, xclbin_uuid, "pfa1008_dma_snk_wrapper:{dma_snk}");
  std::cout << STR_PASSED << "auto dma_snk_ip = xrt::ip(my_device, xclbin_uuid, \"pfa1008_dma_snk_wrapper:{dma_snk}\")" << std::endl;

  xrt::run dma_src_run = xrt::run(dma_src);
  std::cout << STR_PASSED << "xrt::run dma_src_run = xrt::run(dma_src)" << std::endl;

  xrt::run dma_snk_run = xrt::run(dma_snk);
  std::cout << STR_PASSED << "xrt::run dma_snk_run = xrt::run(dma_snk)" << std::endl;

  // ------------------------------------------------------------
  // Configure DDR Buffer Objects
  // ------------------------------------------------------------

  auto dma_src_bo = xrt::bo(my_device, DDR_BUFFSIZE_I_BYTES, dma_src.group_id(0));
  std::cout << STR_PASSED << "dma_src_bo = xrt::bo(my_device, DDR_BUFFSIZE_I_BYTES, dma_src.group_id(0) (=" << dma_src.group_id(0) << "))" << std::endl;

  auto dma_src_bo_mapped = dma_src_bo.map<TT_DATA*>();
  std::cout << STR_PASSED << "auto dma_src_bo_mapped = dma_src_bo.map<TT_DATA*>()" << std::endl;

  auto dma_snk_bo = xrt::bo(my_device, DDR_BUFFSIZE_O_BYTES, dma_snk.group_id(0));
  std::cout << STR_PASSED << "dma_snk_bo = xrt::bo(my_device, DDR_BUFFSIZE_O_BYTES, dma_snk.group_id(0) (=" << dma_snk.group_id(0) << "))" << std::endl;

  auto dma_snk_bo_mapped = dma_snk_bo.map<TT_DATA*>();
  std::cout << STR_PASSED << "auto dma_snk_bo_mapped = dma_snk_bo.map<TT_DATA*>()" << std::endl;

  // Open stimulus input file:
  std::ifstream ss_i;
  ss_i.open("sig_i.txt",std::ifstream::in);
  if ( ss_i.is_open() == 0 ) {
    std::cout << STR_ERROR << "failed to open sig_i.txt" << std::endl;
    return(1);
  }

  // Read data from input file:
  for (unsigned ss=0; ss < NUM_SAMPLES_I; ss++) {
    int16_t val_re, val_im;
    ss_i >> val_re >> val_im;
    TT_DATA buff = (uint16_t) val_re;
    buff |= (uint32_t) ((uint16_t)val_im << 16);
    dma_src_bo_mapped[ss] = buff;
  }
  ss_i.close();
  std::cout << STR_PASSED << "Successfully read input file sig_i.txt" << std::endl;

  // ------------------------------------------------------------
  // Load and start PL kernels
  // ------------------------------------------------------------

  dma_src_run.set_arg( 0, dma_src_bo );
  std::cout << STR_PASSED << "dma_src_run.set_arg( 0, dma_src_bo )" << std::endl;

  dma_src_run.set_arg( 1, LOOP_CNT_I );
  std::cout << STR_PASSED << "dma_src_run.set_arg( 1, LOOP_CNT_I=" << LOOP_CNT_I << " )" << std::endl;

  dma_snk_run.set_arg( 0, dma_snk_bo );
  std::cout << STR_PASSED << "dma_snk.run.set_arg( 0, dma_snk_bo )" << std::endl;

  dma_snk_run.set_arg( 1, word_count );
  std::cout << STR_PASSED << "dma_snk_run.set_arg( 1, word_count=" << word_count << " )" << std::endl;

  // ------------------------------------------------------------
  // Run Application
  // ------------------------------------------------------------

  my_graph.run(NUM_ITER);
  std::cout << STR_PASSED << "my_graph.run( NUM_ITER=" << NUM_ITER << " )" << std::endl;

  dma_snk_run.start();
  std::cout << STR_PASSED << "dma_snk_run.start()" << std::endl;

  dma_src_run.start();
  std::cout << STR_PASSED << "dma_src_run.start()" << std::endl;

  std::cout << std::endl << STR_INFO << "Waiting for kernels to end..." << std::endl << std::endl;

  dma_src_run.wait();
  std::cout << STR_PASSED << "dma_src_run.wait()" << std::endl;

  dma_snk_run.wait();
  std::cout << STR_PASSED << "dma_snk_run.wait()" << std::endl;

  // ------------------------------------------------------------
  // Throughput
  // ------------------------------------------------------------

  unsigned cycle_count = dma_snk_ip.read_register(0x10);
  std::cout << "cycle_count: " << cycle_count << std::endl;
  double throughput_MSPS = 2.0*(4.0*word_count)/(1.0*cycle_count)*312.5;
  std::cout << "Throughput (Msps): " << throughput_MSPS << " vs. Target (Msps): " << THROUGHPUT_TARGET << std::endl;
  double tp_err = 100.0*abs(throughput_MSPS-THROUGHPUT_TARGET)/THROUGHPUT_TARGET;
  std::cout << "Througput Error (%): " << tp_err << " vs. Error Limit (%): " << THROUGHPUT_ERROR_LIMIT << std::endl;
  bool flag_t = (tp_err > THROUGHPUT_ERROR_LIMIT);

  // ------------------------------------------------------------
  // Retrieve Results
  // ------------------------------------------------------------

  dma_snk_bo.sync(XCL_BO_SYNC_BO_FROM_DEVICE);
  std::cout << STR_PASSED << "dma_snk_bo.sync(XCL_BO_SYNC_BO_FROM_DEVICE)" << std::endl;

  // Open GOLDEN results file:
  std::ifstream ss_o;
  ss_o.open("sig_o.txt",std::ifstream::in);
  if ( ss_o.is_open() == 0 ) {
    std::cout << STR_ERROR << "failed to open sig_o.txt" << std::endl;
    return(1);
  }

  // Open ACTUAL results file:
  std::ofstream ss_a;
  ss_a.open("sig_a.txt",std::ofstream::out);
  if ( ss_a.is_open() == 0 ) {
    std::cout << STR_ERROR << "failed to open sig_a.txt" << std::endl;
    return(1);
  }

  // Validate results:
  bool flag = 0;
  for (unsigned ss=0; ss < NUM_SAMPLES_O; ss++) {
    int16_t val_g_re, val_g_im;
    ss_o >> val_g_re >> val_g_im;
    int16_t val_a_re = (int16_t) ( dma_snk_bo_mapped[ss]       ) & 0x0000FFFF;
    int16_t val_a_im = (int16_t) ( dma_snk_bo_mapped[ss] >> 16 ) & 0x0000FFFF;
    ss_a << val_a_re << " " << val_a_im << std::endl;
    int16_t err_re = abs(val_g_re - val_a_re);
    int16_t err_im = abs(val_g_im - val_a_im);
    bool this_flag = ( err_re > 5 ) || ( err_im > 5 ); // Matlab is not bit accurate
    flag |= this_flag;
    if (this_flag)
      std::cout << ss << "\t:Gold\t" << val_g_re << "\t" << val_g_im << "\t:Actual\t" << val_a_re << "\t" << val_a_im << std::endl;
  }
  ss_o.close();
  ss_a.close();

  // Done:
  if ( flag == 0 )
    std::cout << STR_INFO << "--- REGRESSION PASSED ---" << std::endl;
  else
    std::cout << STR_ERROR << "*** REGRESSION FAILED ***" << std::endl;
  if ( flag_t == 0 )
    std::cout << STR_INFO << "--- THROUGHPUT PASSED ---" << std::endl;
  else
    std::cout << STR_ERROR << "*** THROUGHPUT FAILED ***" << std::endl;
  if (flag == 0 && flag_t == 0)
    std::cout << STR_INFO << "--- PASSED ---" << std::endl;
  else
    std::cout << STR_ERROR <<"*** FAILED ***" << std::endl;
  return(flag || flag_t);
}
