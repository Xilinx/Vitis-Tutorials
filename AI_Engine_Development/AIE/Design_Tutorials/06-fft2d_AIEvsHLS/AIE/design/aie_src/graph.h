/*
Copyright (C) 2025-2026, Advanced Micro Devices, Inc. All rights reserved.
SPDX-License-Identifier: MIT
*/

#pragma once

// FFTrows_graph FFT point size...
#define FFT_ROW_TP_POINT_SIZE MAT_COLS
// FFTcols_graph FFT point size...
#define FFT_COL_TP_POINT_SIZE MAT_ROWS

// 1 (FFT) or 0 (IFFT)...
#define FFT_2D_TP_FFT_NIFFT 1
// 0 Bit Shift before output, will have to change based on input...
#define FFT_2D_TP_SHIFT 0
// FFT divided over 1 FFT Kernel...
// Dynamic FFT Point Size is disabled...
#define FFT_2D_TP_DYN_PT_SIZE 0

#define FFT_2D_TP_ROW_CASC_LEN FFT_ROW_CASCADE_LENGTH
#define FFT_2D_TP_COL_CASC_LEN FFT_COL_CASCADE_LENGTH

// TP_WINDOW_VSIZE for FFTrows_graph...
#define FFT_ROW_TP_WINDOW_VSIZE MAT_ROWS * FFT_ROW_WS

// TP_WINDOW_VSIZE for FFTcols_graph
// Increasing the "TP__WINDOW _VSIZE" so that the ping-pong overhead is less
// Assigning it as MAT_COLS instead of MAT_ROWS...
#define FFT_COL_TP_WINDOW_VSIZE MAT_COLS * FFT_COL_WS

////////////////////////////////////////////////////////
// FFT_2D Datatype related Macros
// datatypes can be, cint16 (Default) or cfloat...
#if FFT_2D_DT == 0 

   // Input data type...
   #define FFT_2D_TT_DATA cint16
   // Twiddle Factor data type...
   #define FFT_2D_TT_TWIDDLE cint16
   
   // FFTrows_graph I/O WINDOW BUFF SIZE IN BYTES...
   #define FFT_ROW_WINDOW_BUFF_SIZE (FFT_ROW_TP_WINDOW_VSIZE * 4)
   // FFTcols_graph I/O WINDOW BUFF SIZE IN BYTES...
   #define FFT_COL_WINDOW_BUFF_SIZE (FFT_COL_TP_WINDOW_VSIZE * 4)
   
#elif FFT_2D_DT == 1

   // Input data type...
   #define FFT_2D_TT_DATA cfloat
   // Twiddle Factor data type...
   #define FFT_2D_TT_TWIDDLE cfloat
   
   // FFTrows_graph I/O WINDOW BUFF SIZE IN BYTES...
   #define FFT_ROW_WINDOW_BUFF_SIZE (FFT_ROW_TP_WINDOW_VSIZE * 8)
   // FFTcols_graph I/O WINDOW BUFF SIZE IN BYTES...
   #define FFT_COL_WINDOW_BUFF_SIZE (FFT_COL_TP_WINDOW_VSIZE * 8)
   
#endif

#include "adf.h"
#include "fft_ifft_dit_1ch_graph.hpp"

using namespace adf;
namespace dsplib = xf::dsp::aie;

extern uint8_t fftCols_grInsts, fftRows_grInsts;

class FFTrows_graph: public graph
{
   public:
      input_plio row_in;
      output_plio row_out;
      
      // Constructor - with Rowise FFT graph class initialization...
      FFTrows_graph() {
         dsplib::fft::dit_1ch::fft_ifft_dit_1ch_graph<FFT_2D_TT_DATA, FFT_2D_TT_TWIDDLE, FFT_ROW_TP_POINT_SIZE,
         FFT_2D_TP_FFT_NIFFT, FFT_2D_TP_SHIFT, FFT_2D_TP_ROW_CASC_LEN, FFT_2D_TP_DYN_PT_SIZE, FFT_ROW_TP_WINDOW_VSIZE> FFTrow_gr;
         
         runtime<ratio>(*FFTrow_gr.getKernels()) = 0.8;
#if FFT_2D_DT==1
	if(FFT_ROW_TP_POINT_SIZE >= 1024 && FFT_2D_DT==1 && FFT2D_INSTS==10 ){
	location<graph>(*this) = area_group({{aie_tile, fftRows_grInsts*4, 0, fftRows_grInsts*4+3, 7}, {shim_tile, 0, 0, 49, 0}}); }
#else
	location<graph>(*this) = area_group({{aie_tile, 5 + fftRows_grInsts*2 , 0, 2*fftRows_grInsts+6, 2}, {shim_tile, 0, 0, 31, 0}}); 
#endif

	
 
 	std::string rows_plioIn_str = "DataIn" + std::to_string(fftRows_grInsts*2) ;
         const char *rows_plioIn = rows_plioIn_str.c_str();
         std::string rows_In_file_str = "input" + std::to_string(0) + ".txt";
         const char *rows_In_file = rows_In_file_str.c_str();
         
         row_in = input_plio::create(rows_plioIn, plio_128_bits, rows_In_file);
         
         std::string rows_plioOut_str = "DataOut" + std::to_string(fftRows_grInsts*2) ;
         const char *rows_plioOut = rows_plioOut_str.c_str();
         
         std::string rows_Out_file_str = "data/output" + std::to_string(fftRows_grInsts*2) + ".txt";
         const char *rows_Out_file = rows_Out_file_str.c_str();
         
         row_out = output_plio::create(rows_plioOut, plio_128_bits, rows_Out_file);
         
         adf::connect< window<FFT_ROW_WINDOW_BUFF_SIZE> > (row_in.out[0],  FFTrow_gr.in[0]);
         adf::connect< window<FFT_ROW_WINDOW_BUFF_SIZE> > (FFTrow_gr.out[0], row_out.in[0]);

         ++fftRows_grInsts;
      }
};

class FFTcols_graph: public graph
{
   public:
      input_plio col_in;
      output_plio col_out;
      
      // Constructor - with Colwise FFT graph class initialization...
      FFTcols_graph() {
         dsplib::fft::dit_1ch::fft_ifft_dit_1ch_graph<FFT_2D_TT_DATA, FFT_2D_TT_TWIDDLE, FFT_COL_TP_POINT_SIZE,
         FFT_2D_TP_FFT_NIFFT, FFT_2D_TP_SHIFT, FFT_2D_TP_COL_CASC_LEN, FFT_2D_TP_DYN_PT_SIZE, FFT_COL_TP_WINDOW_VSIZE> FFTcol_gr;
#if FFT_2D_DT==1
	if(FFT_COL_TP_POINT_SIZE >= 1024 && FFT_2D_DT==1 && FFT2D_INSTS==10 ){
		location<graph>(*this) = area_group({{aie_tile,fftCols_grInsts*4, 0,fftCols_grInsts*4+3, 7}, {shim_tile, 0, 0, 49, 0}}); }
#else
//	location<graph>(*this) = area_group({{aie_tile, 8, 0, 31, 2}, {shim_tile, 0, 0, 31, 0}});
	location<graph>(*this) = area_group({{aie_tile, 5 + fftCols_grInsts*2 , 0, 2*fftCols_grInsts+6, 2}, {shim_tile, 0, 0, 31, 0}}); 
#endif	
 	runtime<ratio>(*FFTcol_gr.getKernels()) = 0.8;
         std::string cols_plioIn_str = "DataIn" + std::to_string(fftCols_grInsts*2 + 1) ;
         const char *cols_plioIn = cols_plioIn_str.c_str();
         
         std::string cols_In_file_str = "input" + std::to_string(1) + ".txt";
         const char *cols_In_file = cols_In_file_str.c_str();
         
         col_in = input_plio::create(cols_plioIn, plio_128_bits, cols_In_file);
         
         std::string cols_plioOut_str = "DataOut" + std::to_string(fftCols_grInsts*2 + 1) ;
         const char *cols_plioOut = cols_plioOut_str.c_str();
         
         std::string cols_Out_file_str = "data/output" + std::to_string(fftCols_grInsts*2 + 1) + ".txt";
         const char *cols_Out_file = cols_Out_file_str.c_str();
         
         col_out = output_plio::create(cols_plioOut, plio_128_bits, cols_Out_file);
         
         adf::connect< window<FFT_COL_WINDOW_BUFF_SIZE> > (col_in.out[0],   FFTcol_gr.in[0]);
         adf::connect< window<FFT_COL_WINDOW_BUFF_SIZE> > (FFTcol_gr.out[0], col_out.in[0]);
         ++fftCols_grInsts;
      }
};

class FFT2D_graph: public graph
{
   public:
      FFTrows_graph fft_rows[FFT2D_INSTS];
      FFTcols_graph fft_cols[FFT2D_INSTS];
};
