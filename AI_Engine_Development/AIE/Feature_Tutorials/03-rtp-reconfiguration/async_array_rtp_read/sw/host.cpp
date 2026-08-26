/*
Copyright (C) Advanced Micro Devices, Inc. All rights reserved.
SPDX-License-Identifier: MIT
*/
#include <stdlib.h>
#include <fstream>
#include <iostream>
#include <unistd.h>
#include <math.h>
#include "xrt/xrt_kernel.h"
#include "xrt/xrt_graph.h"

int ITERATION=40;
const int ELEM_per_iter=256;
int run(int argc, char* argv[]){
	if(argc < 2) {
		std::cout << "Usage: " << argv[0] <<" <xclbin> <OPTIONAL ITERATION>" << std::endl;
		return EXIT_FAILURE;
	}else if(argc>=3){
		ITERATION=atoi(argv[2]);
	}
	char* xclbinFilename = argv[1];

	size_t output_size_in_bytes = ELEM_per_iter*4*ITERATION;

	int value[256];
	for(int i=0;i<256;i++){
		value[i]=i;
	}
	
	int ret;
	// Open xclbin
	auto device = xrt::device(0); //device index=0
	auto uuid = device.load_xclbin(xclbinFilename);

	// s2mm & datagen kernel handle
	auto s2mm = xrt::kernel(device, uuid, "s2mm");
	auto datagen = xrt::kernel(device, uuid, "datagen");

	// output memory
	auto out_bo = xrt::bo(device, output_size_in_bytes,s2mm.group_id(0));
	auto host_out=out_bo.map<int*>();

	//kernel run
	auto s2mm_run = s2mm(out_bo, nullptr, ELEM_per_iter*ITERATION);//1st run for s2mm has started
	auto datagen_run = datagen(nullptr, ELEM_per_iter*ITERATION,0);

	auto ghdl=xrt::graph(device,uuid,"gr");
	ghdl.run(ITERATION);
	ghdl.update("gr.k.in[1]",value);
	int current_iter=-1;
	ghdl.read("gr.k.inout[0]",current_iter);
	std::cout<<"Current Iteration="<<current_iter<<std::endl;
	ghdl.end();

	datagen_run.wait();
	s2mm_run.wait();
	out_bo.sync(XCL_BO_SYNC_BO_FROM_DEVICE);

	int match = 0;	
	for (int i = 0; i < ITERATION; i++) {
		for(int j=0;j<ELEM_per_iter;j++){
			if(host_out[ELEM_per_iter*i+j]!=value[j]+i*ELEM_per_iter+j){
				match=1;
			}
		}
	}

	return match;
}

int main(int argc, char* argv[])
{
	try {
		auto match = run(argc, argv);
		std::cout << "TEST " << (match ? "FAILED" : "PASSED") << "\n";
		return (match ? EXIT_FAILURE :  EXIT_SUCCESS);
	}	
		catch (std::exception const& e) {
		std::cout << "Exception: " << e.what() << "\n";
		std::cout << "FAILED TEST\n";
		return 1;
	}
}
