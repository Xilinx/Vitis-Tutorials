//
// Copyright (C) 2020-2022, Xilinx, Inc. All rights reserved.
// Copyright (C) 2022-2026, Advanced Micro Devices, Inc. All rights reserved.
// SPDX-License-Identifier: MIT
//

#include <stdio.h>
#include <stdlib.h>
#include <iostream>
#include <stdint.h>
#include <time.h>
#include <unistd.h>

#include "xparameters.h"
#include "xil_io.h"
#include "xil_cache.h"
#include "xil_printf.h"

#define MY_BUF_SIZE  256
#define MY_MARGIN    32

//#include "datamove_app.cpp"
#include "aeg_baremetal_api.h"

static AIEGraph mygraph_top("mygraph_top");

#define ADDR_REG0    0x00
#define ADDR_REG1    0x04
#define ADDR_REG2    0x08
#define ADDR_REG3    0x0c

#define MM2S_BASE XPAR_XMM2S_0_BASEADDR
#define S2MM_BASE XPAR_XS2MM_0_BASEADDR

#define MEM_OFFSET 0x10
#define SIZE_OFFSET 0x1C
#define CTRL_OFFSET 0x0

#define  TYPE_DATA  int16_t
#define  TYPE_COE   int16_t
#define  TYPE_DATAO int32_t
#define  SHIFT      14
#define  NUM_COE    16

static const int      SAMPLES     = 1536;
//static const std::string   DEFAULT_INPUT  = "input.txt";
static const int      REF_MOD_OFFS  = 4;

static const char*    STR_ERROR   = "ERROR:   ";
static const char*    STR_FAILED  = "FAILED:  ";
static const char*    STR_PASSED  = "PASSED:  ";
static const char*    STR_INFO    = "INFO:    ";
static const char*    STR_USAGE   = "USAGE:   ";

int InitInputData(int32_t** in, int size)
{
  int i;
  int data = 0x00010000;
  *in = (int32_t*)malloc(sizeof(int32_t) * size);

  if(!in) {
    std::cout << STR_ERROR << "Allocation of memory failed " << std::endl;
    return -1;
  }

  for(i = 0; i < size; i++) {
    (*in)[i] = data;
    data += 0x00020002;
    usleep(50);
  }

  return 0;
}

int InitOutputData(int32_t** out, int size)
{
  int i;
  *out = (int32_t*)malloc(sizeof(int32_t) * size);

  if(!out) {
    std::cout << STR_ERROR << "Allocation of memory failed " << std::endl;
    return -1;
  }

  for(i = 0; i < size; i++) {
    (*out)[i] = 0xDEADBEEF;
    usleep(50);
  }

  return 0;
}

void AIE_systemConfig(int32_t* in, int32_t* out, int input_size, int output_size)
{
  uint64_t memAddr = (uint64_t)in;
  uint64_t mem_outAddr = (uint64_t)out;

  std::cout << STR_INFO << "Configuring MM2S IP" << std::endl;
  Xil_Out32(MM2S_BASE + MEM_OFFSET, (uint32_t) memAddr);
  Xil_Out32(MM2S_BASE + MEM_OFFSET + 4, 0);
  Xil_Out32(MM2S_BASE + SIZE_OFFSET, input_size);
  Xil_Out32(MM2S_BASE + CTRL_OFFSET, 1);
  std::cout << STR_INFO << "Done " << std::endl;
  std::cout << "- " << std::endl;

  std::cout << STR_INFO << "Configuring S2MM IP" << std::endl;
  Xil_Out32(S2MM_BASE + MEM_OFFSET, (uint32_t) mem_outAddr);
  Xil_Out32(S2MM_BASE + MEM_OFFSET + 4, 0);
  Xil_Out32(S2MM_BASE + SIZE_OFFSET, output_size);
  Xil_Out32(S2MM_BASE + CTRL_OFFSET, 1);
  std::cout << STR_INFO << "Done " << std::endl;
  std::cout << "- " << std::endl;
}


int main()
{
  int32_t* in;
  int32_t* out;
  int status;

  std::cout << STR_INFO << "Start of application" << std::endl;
  Xil_DCacheDisable();
  std::cout << STR_INFO << "Disabling cache" << std::endl;

  std::cout << STR_INFO << "Initializing input data in memory" << std::endl;
  Xil_DCacheDisable();
  status = InitInputData(&in, SAMPLES);
  if(status != 0)
  {
    std::cout << STR_ERROR << "Initializing input data memory" << std::endl;
    return -1;
  }

  std::cout << STR_INFO << "Initializing output data memory" << std::endl;
  status = InitOutputData(&out, SAMPLES);
  if(status != 0)
  {
    std::cout << STR_ERROR << "Initializing output data memory" << std::endl;
    return -1;
  }

  AIE_systemConfig(in, out, SAMPLES, SAMPLES);

  if(mygraph_top.init() != aeg_err::ok) {
    std::cout << STR_ERROR << "AIE graph init failed" << std::endl;
    return -1;
  }
  std::cout << STR_INFO << "Init AIE graph" << std::endl;
  if(mygraph_top.run(-1) != aeg_err::ok) {
    std::cout << STR_ERROR << "AIE graph run failed" << std::endl;
    return -1;
  }
  std::cout << STR_INFO << "Run AIE graph" << std::endl;

  std::cout << STR_INFO << "Simple test application to measure datamover delay" << std::endl;
  std::cout << STR_INFO << "Polls subtractor registers every second" << std::endl;

  for (int i = 0; i < 20; i++) {
    sleep(1);
    std::cout << "  Value Reg0:  " << std::dec << ( Xil_In32(XPAR_SUBTRACTOR_0_BASEADDR + ADDR_REG0) ) << std::endl;
    std::cout << "  Value Reg1:  " << std::dec << ( Xil_In32(XPAR_SUBTRACTOR_0_BASEADDR + ADDR_REG1) ) << std::endl;
    std::cout << "  Value Reg2:  " << std::dec << ( Xil_In32(XPAR_SUBTRACTOR_0_BASEADDR + ADDR_REG2) ) << std::endl;
    std::cout << "  Value Reg3:  " << std::dec << ( Xil_In32(XPAR_SUBTRACTOR_0_BASEADDR + ADDR_REG3) ) << std::endl;
  }

  std::cout << STR_INFO << "Execution completed" << std::endl;
  return 0;
}
