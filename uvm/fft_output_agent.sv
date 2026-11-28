`ifndef FFT_OUTPUT_AGENT_SV
`define FFT_OUTPUT_AGENT_SV
	
	`include "uvm_macros.svh"

    class fft_output_agent extends uvm_agent;
      `uvm_component_utils(fft_output_agent)
      
      fft_output_monitor fft_o_mtr;
      
      function new(string name = "fft_output_agent", uvm_component parent = null);
        super.new(name, parent);
      endfunction
      
      function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        
        fft_o_mtr = fft_output_monitor::type_id::create("fft_o_mtr", this);
        
      endfunction
    endclass
`endif