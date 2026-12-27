`timescale 1ns/1ps

`include "uvm_macros.svh"
`include "fft_params_pkg.sv"
`include "fft_if.sv"
`include "fft_pkg.sv"

module testbench;

    import uvm_pkg::*;
    import fft_pkg::*;
    import fft_params_pkg::*;

    // ------------------------------------------------
    // Interface
    // ------------------------------------------------

    fft_if #(
        .DATA_WIDTH(DATA_WIDTH),
        .OUTPUT_WIDTH(OUTPUT_WIDTH)
    ) intf();

    // ------------------------------------------------
    // DUT
    // ------------------------------------------------

    fft_processor #(
        .FFT_SIZE(FFT_SIZE),
        .DATA_WIDTH(DATA_WIDTH),
        .TWIDDLE_WIDTH(TWIDDLE_WIDTH),
        .GUARD_BITS(GUARD_BITS),
        .OUTPUT_WIDTH(OUTPUT_WIDTH)
    ) dut (
        .clk            (intf.clk),
        .reset_n        (intf.reset_n),

        .start_init     (intf.start_init),
        .init_busy      (intf.init_busy),
        .init_done      (intf.init_done),

        .frame_start    (intf.frame_start),
        .valid_in       (intf.valid_in),
        .ready_in       (intf.ready_in),

        .data_in_real   (intf.data_in_real),
        .data_in_imag   (intf.data_in_imag),

        .valid_out      (intf.valid_out),
        .ready_out      (intf.ready_out),

        .data_out_real  (intf.data_out_real),
        .data_out_imag (intf.data_out_imag)
    );

    // ------------------------------------------------
    // Clock generation
    // ------------------------------------------------

    initial begin
        intf.clk = 1'b0;
        forever #5 intf.clk = ~intf.clk;
    end

    // ------------------------------------------------
    // Reset and initialization
    // ------------------------------------------------

    initial begin

        intf.reset_n      = 1'b0;
        intf.start_init   = 1'b0;

        intf.frame_start  = 1'b0;
        intf.valid_in     = 1'b0;

        intf.data_in_real = '0;
        intf.data_in_imag = '0;

        // Apply reset
        repeat (5) @(negedge intf.clk);

        // Release reset
        intf.reset_n = 1'b1;

        repeat (2) @(negedge intf.clk);

        // Start twiddle initialization
        intf.start_init = 1'b1;

        @(negedge intf.clk);
        intf.start_init = 1'b0;

        // Wait for initialization
        wait (intf.init_done === 1'b1);

        $display("----------------------------------------");
        $display("[%0t] FFT INITIALIZATION COMPLETE", $time);
        $display("----------------------------------------");

    end

    // ------------------------------------------------
    // UVM execution
    // ------------------------------------------------

    initial begin

        // Set virtual interface immediately at time 0
        uvm_config_db #(virtual fft_if #(DATA_WIDTH, OUTPUT_WIDTH))::set(
            null,
            "*",
            "vif",
            intf
        );

        // Start UVM immediately
        run_test("fft_main_test");

    end
  
  initial begin
    $dumpfile("fft_dump.vcd");
    $dumpvars(0, testbench);
  end

endmodule

`include "fft_sva.sv"