
`ifndef FFT_PROTOCOL_TRANSACTION_SV
`define FFT_PROTOCOL_TRANSACTION_SV

`include "uvm_macros.svh"

class fft_protocol_transaction extends uvm_sequence_item;

    `uvm_object_utils(fft_protocol_transaction)

    bit valid_in;
    bit valid_out;
    bit ready_in;
    bit ready_out;

    function new(string name = "fft_protocol_transaction");
        super.new(name);
    endfunction

endclass

`endif
