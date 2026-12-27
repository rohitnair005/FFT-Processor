
`ifndef FFT_RANDOM_SEQUENCE_SV
`define FFT_RANDOM_SEQUENCE_SV

`include "uvm_macros.svh"

class fft_random_sequence extends
    uvm_sequence #(fft_transaction #(DATA_WIDTH, OUTPUT_WIDTH));

    `uvm_object_utils(fft_random_sequence)

    localparam int FFT_SIZE = fft_params_pkg::FFT_SIZE;

    typedef fft_transaction #(DATA_WIDTH, OUTPUT_WIDTH) transaction_t;

    transaction_t tx;

    function new(string name = "fft_random_sequence");
        super.new(name);
    endfunction

    task body();

        for (int i = 0; i < FFT_SIZE; i++) begin

            tx = transaction_t::type_id::create("tx");

            start_item(tx);

            if (!tx.randomize()) begin
                `uvm_fatal("RAND_FAIL",
                    "Transaction randomization failed")
            end

            tx.frame_start = (i == 0);

            finish_item(tx);

        end

    endtask

endclass

`endif
