
`ifndef FFT_RESET_DRIVER_SV
`define FFT_RESET_DRIVER_SV

`include "uvm_macros.svh"

class fft_reset_driver extends uvm_component;

    `uvm_component_utils(fft_reset_driver)

    virtual fft_if #(DATA_WIDTH, OUTPUT_WIDTH) vif;

    function new(string name = "fft_reset_driver",
                 uvm_component parent = null);

        super.new(name, parent);

    endfunction


    // ------------------------------------------------
    // BUILD PHASE
    // ------------------------------------------------

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        if (!uvm_config_db #(virtual fft_if #(DATA_WIDTH, OUTPUT_WIDTH))::get(
                this, "", "vif", vif))

            `uvm_fatal("RESET_DRIVER",
                       "Virtual interface not found")

    endfunction


    // ------------------------------------------------
    // INITIAL RESET
    // ------------------------------------------------

    task apply_initial_reset();

        @(negedge vif.clk);

        vif.reset_n = 1'b0;
        vif.start_init = 1'b0;

        repeat (5) @(negedge vif.clk);

        `uvm_info("RESET_DRIVER",
                  "Initial reset applied",
                  UVM_MEDIUM)

    endtask


    // ------------------------------------------------
    // RELEASE RESET AND INITIALIZE FFT
    // ------------------------------------------------

    task initialize_fft();

        @(negedge vif.clk);

        vif.reset_n = 1'b1;

        repeat (2) @(negedge vif.clk);

        vif.start_init = 1'b1;

        @(negedge vif.clk);

        vif.start_init = 1'b0;

        wait (vif.init_done === 1'b1);

        `uvm_info("RESET_DRIVER",
                  "FFT initialization completed",
                  UVM_MEDIUM)

    endtask


    // ------------------------------------------------
    // RESET DURING ACTIVE OPERATION
    // ------------------------------------------------

    task reset_during_operation();

        @(negedge vif.clk);

        vif.reset_n = 1'b0;
        vif.start_init = 1'b0;

        repeat (5) @(negedge vif.clk);

        `uvm_info("RESET_DRIVER",
                  "Reset asserted during FFT operation",
                  UVM_MEDIUM)

    endtask


endclass

`endif
