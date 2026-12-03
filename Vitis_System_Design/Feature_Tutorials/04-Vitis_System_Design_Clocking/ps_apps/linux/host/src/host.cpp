/*
   Copyright (C) 2023, Advanced Micro Devices, Inc. All rights reserved.
   SPDX-License-Identifier: X11
 */

#include <fstream>
#include <iostream>
#include <cstring>
#include "data.h"

#include <experimental/xrt_aie.h>
#include <experimental/xrt_graph.h>
#include <experimental/xrt_ip.h>
#include <xrt/xrt_bo.h>
#include <xrt/xrt_device.h>
#include <xrt/xrt_kernel.h>


#define  TYPE_DATA  int16_t
#define  TYPE_DATAO int32_t

static const int      SAMPLES     = 256;

static const char*    STR_ERROR   = "ERROR:   ";
static const char*    STR_FAILED  = "FAILED:  ";
static const char*    STR_PASSED  = "PASSED:  ";
static const char*    STR_INFO    = "INFO:    ";
static const char*    STR_USAGE   = "USAGE:   ";

int main(int argc, char ** argv)
{
  //////////////////////////////////////////
  // Open xclbin
  //////////////////////////////////////////
  if ((argc < 2) || (argc > 5)) {
    std::cout << STR_USAGE << argv[0] <<" <xclbin> <samples>" << std::endl;
    return EXIT_FAILURE;
  }

  char* xclbinFilename = argv[1];

  // Calculating samples / bsize
  int samples     = SAMPLES;
  std::cout << STR_INFO << "argc: " << argc <<std::endl;
  if(argc >= 3) {
    samples     = atoi(argv[2]);
    if ((samples < 128) || (samples > 1024) || (samples % 128 !=0)){
      std::cout << STR_ERROR << "Number of samples must be between 128 and 1024, and divisible by 128!" << samples <<std::endl;
      return EXIT_FAILURE;
    } else {
      std::cout << STR_INFO << "Number of samples: " << samples <<std::endl;
    }
  }

  int bsize       = 2 * samples * sizeof(TYPE_DATA);  // Adjust size for complex data in
  int bsize_out   = 2 * bsize;  // Interpolation by
  //int sizeIn = SAMPLES/2;
  //int sizeOut = SAMPLES;

  // Create device, graph and kernel handles
  unsigned int dev_index = 0;
  auto my_device = xrt::device(dev_index);
  std::cout << STR_PASSED << "auto my_device = xrt::device(" << dev_index << ")" << std::endl;

  auto xclbin_uuid = my_device.load_xclbin(xclbinFilename);
  std::cout << STR_PASSED << "auto xclbin_uuid = my_device.load_xclbin(" << xclbinFilename << ")" << std::endl;

  auto my_graph  = xrt::graph(my_device, xclbin_uuid, "clipgraph");
  std::cout << STR_PASSED << "auto my_graph  = xrt::graph(my_device, xclbin_uuid, \"graph\")" << std::endl;

  auto in_0 = xrt::kernel(my_device, xclbin_uuid, "mm2s:{mm2s_1}");
  std::cout << STR_PASSED << "Create my_mm2s instance" << std::endl;

  auto out_0 = xrt::kernel(my_device, xclbin_uuid, "s2mm:{s2mm_1}");
  std::cout << STR_PASSED << "Create my_s2mm instance" << std::endl;

  // Setup input/output buffer objects
  auto in_0_bo = xrt::bo(my_device, bsize, XCL_BO_FLAGS_NONE, in_0.group_id(0));
  std::cout << STR_PASSED << "Setup input buffer objects" << std::endl;
  auto out_0_bo = xrt::bo(my_device, bsize_out, XCL_BO_FLAGS_NONE, out_0.group_id(0));
  std::cout << STR_PASSED << "Setup output buffer objects" << std::endl;

  // Cast buffers to type using map method.
  auto in_0_bo_mapped = in_0_bo.map<TYPE_DATA*>();
  std::cout << STR_PASSED << "Mapping input buffer objects" << std::endl;
  auto out_0_bo_mapped = out_0_bo.map<TYPE_DATAO*>();
  std::cout << STR_PASSED << "auto out_0_bo_mapped = out_0_bo.map<TYPE_DATAO*>()" << std::endl;

  // Prepare input signal for DMA transfer
  for(int j =0; j<samples; j++){
    in_0_bo_mapped[2*j]   = (TYPE_DATA) cint16Input[2*j];     // Real data in
    in_0_bo_mapped[2*j+1] = (TYPE_DATA) cint16Input[2*j+1];   // Imag data in
    // Print first 20 input samples
    if (j < 20) {
      std::cout << "in_0 = " << (int) in_0_bo_mapped[j] << "+i" << (int) in_0_bo_mapped[j+1] <<  std::endl;
    }
  }

  // Send input buffer to DMA
  in_0_bo.sync(XCL_BO_SYNC_BO_TO_DEVICE);
  std::cout << STR_PASSED << "in_0_bo.sync(XCL_BO_SYNC_BO_TO_DEVICE)" << std::endl;
  // Run the DMA
  auto in_0_run = in_0(in_0_bo, nullptr, samples);
  std::cout << STR_PASSED << "auto in_0_run = in_0(in_0_bo, nullptr, " << samples << ")" << std::endl;

  // Starting the output sample s2mm kernel
  auto out_0_run = out_0(out_0_bo, nullptr, samples);
  std::cout << STR_PASSED << "auto out_run = out(out_0_bo, nullptr, " << samples << ")" << std::endl;


  // Reset and run the AIE graph
  my_graph.reset();
  std::cout << STR_PASSED << "my_graph.reset()" << std::endl;

  my_graph.run(-1);
  std::cout << STR_PASSED << "my_graph.run(-1)" << std::endl;

  // Waiting for DMA to end
  std::cout << std::endl << STR_INFO << "Waiting for DMA end..." << std::endl << std::endl;

  in_0_run.wait();
  std::cout << STR_PASSED << "in_0_run.wait()" << std::endl;

  out_0_run.wait();
  std::cout << STR_PASSED << "out_0_run.wait()" << std::endl;

  // Retrieving the results
  out_0_bo.sync(XCL_BO_SYNC_BO_FROM_DEVICE);
  //out_0_bo.read(out_0_bo_mapped);
  std::cout << STR_PASSED << "out_0_bo.sync(XCL_BO_SYNC_BO_FROM_DEVICE)" << std::endl;


  //////////////////////////////////////////
  // Comparing the execution data to the golden data
  //////////////////////////////////////////	

  int errorCount = 0;
  {
    for (int i = 0; i < samples; i++)
    {
      if ((signed)out_0_bo_mapped[i] != golden[i])
      {
        printf("Error found @ %d, %d != %d\n", i, out_0_bo_mapped[i], golden[i]);
        errorCount++;
      }
    }

    if (errorCount)
      printf("Test failed with %d errors\n", errorCount);
    else
      printf("TEST PASSED\n");
  }

  return errorCount;
}
