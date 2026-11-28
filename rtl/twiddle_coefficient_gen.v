
module twiddle_coefficient_gen #(
    parameter FFT_SIZE = 16,

    parameter INDEX_WIDTH =
        (FFT_SIZE <= 2) ? 1 : $clog2(FFT_SIZE),

    parameter DATA_WIDTH = 24,
    parameter ANGLE_WIDTH = 24,

    parameter TWIDDLE_WIDTH = 16,
    parameter ITERATIONS = 20,

    parameter signed [DATA_WIDTH-1:0] INITIAL_X = 636751
) (
    input wire clk,
    input wire reset_n,

    input wire valid_in,

    input wire [INDEX_WIDTH-1:0] twiddle_index,

    output wire valid_out,

    output wire signed [TWIDDLE_WIDTH-1:0] coeff_real,
    output wire signed [TWIDDLE_WIDTH-1:0] coeff_imag
);

    // Angle generator outputs
    wire signed [ANGLE_WIDTH-1:0] angle_z;
    wire cos_neg;
    wire sin_neg;

    // CORDIC outputs
    wire cordic_valid;

    wire signed [DATA_WIDTH-1:0] cordic_x;
    wire signed [DATA_WIDTH-1:0] cordic_y;

    wire cordic_cos_neg;
    wire cordic_sin_neg;

    // Generate the required rotation angle.
    angle_generator #(
        .FFT_SIZE(FFT_SIZE),
        .INDEX_WIDTH(INDEX_WIDTH),
        .ANGLE_WIDTH(ANGLE_WIDTH),
        .ANGLE_FRAC_BITS(20)
    ) angle_inst (
        .twiddle_index(twiddle_index),

        .angle_z(angle_z),
        .cos_neg(cos_neg),
        .sin_neg(sin_neg)
    );

    // Calculate cosine and sine using pipelined CORDIC.
    cordic_rotator #(
        .DATA_WIDTH(DATA_WIDTH),
        .ANGLE_WIDTH(ANGLE_WIDTH),
        .ITERATIONS(ITERATIONS),
        .INITIAL_X(INITIAL_X)
    ) cordic_inst (
        .clk(clk),
        .reset_n(reset_n),

        .valid_in(valid_in),

        .angle_z(angle_z),
        .cos_neg_in(cos_neg),
        .sin_neg_in(sin_neg),

        .valid_out(cordic_valid),

        .x_out(cordic_x),
        .y_out(cordic_y),

        .cos_neg_out(cordic_cos_neg),
        .sin_neg_out(cordic_sin_neg)
    );

    // Convert internal Q4.20 values into Q1.15 coefficients.
    output_formatter #(
        .DATA_WIDTH(DATA_WIDTH),
        .OUT_WIDTH(TWIDDLE_WIDTH),
        .SHIFT_BITS(5)
    ) formatter_inst (
        .clk(clk),
        .reset_n(reset_n),

        .valid_in(cordic_valid),

        .x_in(cordic_x),
        .y_in(cordic_y),

        .cos_neg(cordic_cos_neg),
        .sin_neg(cordic_sin_neg),

        .valid_out(valid_out),

        .real_out(coeff_real),
        .imag_out(coeff_imag)
    );

endmodule
