`ifndef FFT_TRANSACTION_SV
`define FFT_TRANSACTION_SV

`include "uvm_macros.svh"

class fft_transaction #(
    parameter int DATA_WIDTH   = fft_params_pkg::DATA_WIDTH,
    parameter int OUTPUT_WIDTH = fft_params_pkg::OUTPUT_WIDTH
) extends uvm_sequence_item;

    `uvm_object_param_utils(fft_transaction #(DATA_WIDTH, OUTPUT_WIDTH))

    bit frame_start;

    rand bit signed [DATA_WIDTH-1:0] data_in_real;
    rand bit signed [DATA_WIDTH-1:0] data_in_imag;

    logic signed [OUTPUT_WIDTH-1:0] data_out_real;
    logic signed [OUTPUT_WIDTH-1:0] data_out_imag;

    function new(string name = "fft_transaction");
        super.new(name);
    endfunction

endclass

`endif