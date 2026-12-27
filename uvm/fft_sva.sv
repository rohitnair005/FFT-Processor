
`ifndef FFT_SVA_SV
`define FFT_SVA_SV

module fft_sva #(
    parameter int DATA_WIDTH   = fft_params_pkg::DATA_WIDTH,
    parameter int OUTPUT_WIDTH = fft_params_pkg::OUTPUT_WIDTH
)(
    input logic clk,
    input logic reset_n,

    // Input interface
    input logic valid_in,
    input logic ready_in,
    input logic frame_start,
    input logic signed [DATA_WIDTH-1:0] data_in_real,
    input logic signed [DATA_WIDTH-1:0] data_in_imag,

    // Output interface
    input logic valid_out,
    input logic ready_out,
    input logic signed [OUTPUT_WIDTH-1:0] data_out_real,
    input logic signed [OUTPUT_WIDTH-1:0] data_out_imag
);

    default clocking cb @(posedge clk);
    endclocking

    // =============================================
    // 1. INPUT STABILITY DURING STALL
    // =============================================

    property input_stability;
        disable iff (!reset_n)

        (valid_in && !ready_in)
        |=> (valid_in &&
             $stable(data_in_real) &&
             $stable(data_in_imag) &&
             $stable(frame_start));
    endproperty

    assert property (input_stability)
        else $error("SVA: Input changed during stall");


    // =============================================
    // 2. OUTPUT STABILITY DURING BACKPRESSURE
    // =============================================

    property output_stability;
        disable iff (!reset_n)

        (valid_out && !ready_out)
        |=> (valid_out &&
             $stable(data_out_real) &&
             $stable(data_out_imag));
    endproperty

    assert property (output_stability)
        else $error("SVA: Output changed during backpressure");


    // =============================================
    // 3. FRAME START REQUIRES VALID INPUT
    // =============================================

    property frame_start_valid;
        disable iff (!reset_n)

        frame_start |-> valid_in;
    endproperty

    assert property (frame_start_valid)
        else $error("SVA: Frame start without valid input");


    // =============================================
    // 4. INPUT VALID PERSISTENCE
    // =============================================

    property input_valid_persistence;
        disable iff (!reset_n)

        (valid_in && !ready_in)
        |=> valid_in;
    endproperty

    assert property (input_valid_persistence)
        else $error("SVA: Input valid dropped during stall");


    // =============================================
    // 5. OUTPUT VALID PERSISTENCE
    // =============================================

    property output_valid_persistence;
        disable iff (!reset_n)

        (valid_out && !ready_out)
        |=> valid_out;
    endproperty

    assert property (output_valid_persistence)
        else $error("SVA: Output valid dropped during backpressure");


    // =============================================
    // 6. INPUT HANDSHAKE COVERAGE
    // =============================================

    cover property (
        disable iff (!reset_n)
        valid_in && ready_in
    );


    // =============================================
    // 7. OUTPUT HANDSHAKE COVERAGE
    // =============================================

    cover property (
        disable iff (!reset_n)
        valid_out && ready_out
    );


    // =============================================
    // 8. INPUT STALL COVERAGE
    // =============================================

    cover property (
        disable iff (!reset_n)
        valid_in && !ready_in
    );


    // =============================================
    // 9. OUTPUT BACKPRESSURE COVERAGE
    // =============================================

    cover property (
        disable iff (!reset_n)
        valid_out && !ready_out
    );


    // =============================================
    // 10. FRAME START COVERAGE
    // =============================================

    cover property (
        disable iff (!reset_n)
        frame_start && valid_in && ready_in
    );

endmodule


// =============================================
// BIND SVA TO FFT PROCESSOR
// =============================================

bind fft_processor

    fft_sva #(
        .DATA_WIDTH(DATA_WIDTH),
        .OUTPUT_WIDTH(OUTPUT_WIDTH)
    ) fft_sva_inst (

        .clk            (clk),
        .reset_n        (reset_n),

        .valid_in       (valid_in),
        .ready_in       (ready_in),
        .frame_start    (frame_start),

        .data_in_real   (data_in_real),
        .data_in_imag   (data_in_imag),

        .valid_out      (valid_out),
        .ready_out      (ready_out),

        .data_out_real  (data_out_real),
        .data_out_imag  (data_out_imag)

    );

`endif
