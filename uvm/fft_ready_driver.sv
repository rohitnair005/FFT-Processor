
`ifndef FFT_READY_DRIVER_SV
`define FFT_READY_DRIVER_SV

`include "uvm_macros.svh"

class fft_ready_driver extends uvm_component;

    `uvm_component_utils(fft_ready_driver)

    virtual fft_if #(DATA_WIDTH, OUTPUT_WIDTH) vif;

    bit backpressure_enable;

    function new(string name = "fft_ready_driver",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        if (!uvm_config_db #(virtual fft_if #(DATA_WIDTH, OUTPUT_WIDTH))::get(
            this, "", "vif", vif
        ))
            `uvm_fatal("GET_FAIL", "Retrieving interface failed")

        backpressure_enable = $test$plusargs("FFT_BACKPRESSURE");

    endfunction

    task run_phase(uvm_phase phase);

        vif.ready_out = 1'b0;

        wait(vif.reset_n === 1'b1);
        wait(vif.init_done === 1'b1);

        forever begin

            @(negedge vif.clk);

            if (backpressure_enable)
                vif.ready_out = ($urandom_range(0,9) < 7);
            else
                vif.ready_out = 1'b1;

        end

    endtask

endclass

`endif
