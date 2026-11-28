`timescale 1ns / 1ps

interface fft_if #(
    parameter DATA_WIDTH   = 16,
    parameter OUTPUT_WIDTH = 19
);

    logic clk;
    logic reset_n;

    logic start_init;
    logic init_busy;
    logic init_done;

    logic frame_start;
    logic valid_in;
    logic ready_in;

    logic signed [DATA_WIDTH-1:0] data_in_real;
    logic signed [DATA_WIDTH-1:0] data_in_imag;

    logic valid_out;
    logic ready_out;

    logic signed [OUTPUT_WIDTH-1:0] data_out_real;
    logic signed [OUTPUT_WIDTH-1:0] data_out_imag;

endinterface

