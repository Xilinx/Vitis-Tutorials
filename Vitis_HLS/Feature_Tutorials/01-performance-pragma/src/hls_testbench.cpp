/*
# Copyright (C) 2023-2026, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
*/

#include <math.h>

#include "argparser.h" 
#include "common.h" 

int main(int argc, const char** argv)
{
  for(int i=0;i<2;i++)
  {
  printf("----------------------------------------------------------------------------\n");
  printf("HLS Testbench for Xilinx 2D Filter Example\n");
        
  unsigned width       = 1920;
  unsigned height      = 1080;

  // Parse command line
  ArgParser parser(argc, argv);
  parser.getOption("-w", width,       "Image width (default 1000)");
  parser.getOption("-h", height,      "Image height (default 30)");

  unsigned stride  = ceil(width/64.0)*64;
  unsigned nbytes  = stride*height; //(stride*height);

  printf("Image info\n");
  printf("- Width     : %10d\n", width);
  printf("- Height    : %10d\n", height);
  printf("- Stride    : %10d\n", stride);
  printf("- Bytes     : %10d\n", nbytes);

  // Input and output buffers (Y,U, V)
  unsigned char *y_src = (unsigned char *)malloc(MAX_IMAGE_WIDTH*MAX_IMAGE_HEIGHT);
  unsigned char *u_src = (unsigned char *)malloc(MAX_IMAGE_WIDTH*MAX_IMAGE_HEIGHT);
  unsigned char *v_src = (unsigned char *)malloc(MAX_IMAGE_WIDTH*MAX_IMAGE_HEIGHT);
  unsigned char *y_dst = (unsigned char *)malloc(MAX_IMAGE_WIDTH*MAX_IMAGE_HEIGHT);
  unsigned char *u_dst = (unsigned char *)malloc(MAX_IMAGE_WIDTH*MAX_IMAGE_HEIGHT);
  unsigned char *v_dst = (unsigned char *)malloc(MAX_IMAGE_WIDTH*MAX_IMAGE_HEIGHT);

  // Coefficients
  char coeffs[FILTER_V_SIZE][FILTER_H_SIZE];

  for (int i=0; i<nbytes; i++) {
  	y_src[i] = rand();
  	u_src[i] = rand();
  	v_src[i] = rand();
  	y_dst[i] = 0;
  	u_dst[i] = 0;
  	v_dst[i] = 0;
  }

  for(int row=0; row<FILTER_V_SIZE; row++) {
    for(int col=0; col<FILTER_H_SIZE; col++) {
      coeffs[row][col]=1;
    }
  }

  unsigned num_coefs = FILTER_V_SIZE*FILTER_H_SIZE;
  unsigned num_coefs_padded = ceil(num_coefs/64.0)*64; ;
  char *coeffs_padded = (char *)malloc(num_coefs_padded);
  memcpy(coeffs_padded, &coeffs[0][0], num_coefs);

  // filter factor and bias
  float factor = 1.0/(FILTER_V_SIZE*FILTER_H_SIZE);
  short bias   = 0;  

  // ---------------------------------------------------------------------------------
  // Run the FPGA kernel
  // ---------------------------------------------------------------------------------

  printf("Running FPGA accelerator\n");    
 
  Filter2DKernel(coeffs_padded, factor, bias, width, height, stride, y_src, y_dst);
  // Filter2DKernel(coeffs_padded, factor, bias, width, height, stride, u_src, u_dst);
  // Filter2DKernel(coeffs_padded, factor, bias, width, height, stride, v_src, v_dst);


  // ---------------------------------------------------------------------------------
  // Compute reference results and compare
  // ---------------------------------------------------------------------------------

  printf("Comparing results\n");    

  // Create output buffers for reference results
  unsigned char *y_ref = (unsigned char *)malloc(nbytes);
  unsigned char *u_ref = (unsigned char *)malloc(nbytes);
  unsigned char *v_ref = (unsigned char *)malloc(nbytes);

  // Compute reference results
  Filter2D(coeffs, factor, bias, width, height, stride, y_src, y_ref);
  // Filter2D(coeffs, factor, bias, width, height, stride, u_src, u_ref);
  // Filter2D(coeffs, factor, bias, width, height, stride, v_src, v_ref);

  // Compare results
  bool diff = false;
  for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
          if ( y_dst[y*stride+x] != y_ref[y*stride+x] ) diff = true;
          // if ( u_dst[y*stride+x] != u_ref[y*stride+x] ) diff = true;
          // if ( v_dst[y*stride+x] != v_ref[y*stride+x] ) diff = true;
      }
  }

  if(diff) {
      printf("Test FAILED: Output has mismatches with reference\n");    
  } else {
      printf("Test PASSED: Output matches reference\n");    
  }
  printf("----------------------------------------------------------------------------\n"); 
  }
  return 0;
}


