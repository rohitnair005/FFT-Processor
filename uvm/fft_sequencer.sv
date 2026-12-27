`ifndef FFT_SEQUENCER_SV
`define FFT_SEQUENCER_SV

`include "uvm_macros.svh"

class fft_sequencer extends uvm_sequencer #(fft_transaction #(DATA_WIDTH, OUTPUT_WIDTH));

    `uvm_component_utils(fft_sequencer)

    function new(string name = "fft_sequencer", uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass

`endif