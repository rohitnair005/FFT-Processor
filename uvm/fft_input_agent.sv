`ifndef FFT_INPUT_AGENT_SV
`define FFT_INPUT_AGENT_SV
	
	`include "uvm_macros.svh"

    class fft_input_agent extends uvm_agent;
      `uvm_component_utils(fft_input_agent)
      
      fft_driver fft_drvr;
      fft_sequencer fft_sqncr;
      fft_input_monitor fft_i_mtr;
      
      function new(string name = "fft_input_agent", uvm_component parent = null);
        super.new(name, parent);
      endfunction
      
      function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        
        fft_i_mtr = fft_input_monitor::type_id::create("fft_i_mtr", this);
        
        if (is_active == UVM_ACTIVE) begin
          fft_drvr = fft_driver::type_id::create("fft_drvr",this);
          fft_sqncr = fft_sequencer::type_id::create("fft_sqncr", this);
        end
        
      endfunction
      
      function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        
        if (is_active == UVM_ACTIVE) begin
        	fft_drvr.seq_item_port.connect(fft_sqncr.seq_item_export);
        end
      endfunction

    endclass
`endif