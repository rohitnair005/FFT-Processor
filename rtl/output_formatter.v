
module output_formatter #(
    parameter DATA_WIDTH = 24,
    parameter OUT_WIDTH = 16,
    parameter SHIFT_BITS = 5
) (
    input wire clk,
    input wire reset_n,

    input wire valid_in,

    input wire signed [DATA_WIDTH-1:0] x_in,
    input wire signed [DATA_WIDTH-1:0] y_in,

    input wire cos_neg,
    input wire sin_neg,

    output reg valid_out,

    output reg signed [OUT_WIDTH-1:0] real_out,
    output reg signed [OUT_WIDTH-1:0] imag_out
);

    localparam integer EXT_WIDTH = DATA_WIDTH + 1;

    localparam [OUT_WIDTH-1:0] MAX_POSITIVE =
        {1'b0, {(OUT_WIDTH-1){1'b1}}};

    localparam [OUT_WIDTH-1:0] MAX_NEGATIVE =
        {1'b1, {(OUT_WIDTH-1){1'b0}}};

    reg signed [EXT_WIDTH-1:0] real_corrected;
    reg signed [EXT_WIDTH-1:0] imag_corrected;

    reg [EXT_WIDTH-1:0] real_magnitude;
    reg [EXT_WIDTH-1:0] imag_magnitude;

    reg [EXT_WIDTH-1:0] real_rounded;
    reg [EXT_WIDTH-1:0] imag_rounded;

    reg signed [OUT_WIDTH-1:0] real_quantized;
    reg signed [OUT_WIDTH-1:0] imag_quantized;

    integer i;

    always @(*) begin

        // Restore cosine and sine signs.
        real_corrected = cos_neg ?
                         -$signed({x_in[DATA_WIDTH-1], x_in}) :
                          $signed({x_in[DATA_WIDTH-1], x_in});

        imag_corrected = sin_neg ?
                          $signed({y_in[DATA_WIDTH-1], y_in}) :
                         -$signed({y_in[DATA_WIDTH-1], y_in});

        // Calculate absolute magnitudes.
        if (real_corrected < 0)
            real_magnitude = -real_corrected;
        else
            real_magnitude = real_corrected;

        if (imag_corrected < 0)
            imag_magnitude = -imag_corrected;
        else
            imag_magnitude = imag_corrected;

        // Round magnitude before removing fractional bits.
        real_rounded = (real_magnitude + (1 << (SHIFT_BITS-1)))
                       >> SHIFT_BITS;

        imag_rounded = (imag_magnitude + (1 << (SHIFT_BITS-1)))
                       >> SHIFT_BITS;

        // Saturate real output.
        if (real_corrected >= 0) begin
            if (real_rounded > MAX_POSITIVE)
                real_quantized = MAX_POSITIVE;
            else
                real_quantized = real_rounded[OUT_WIDTH-1:0];
        end
        else begin
            if (real_rounded >= (1 << (OUT_WIDTH-1)))
                real_quantized = MAX_NEGATIVE;
            else
                real_quantized = -$signed(real_rounded[OUT_WIDTH-1:0]);
        end

        // Saturate imaginary output.
        if (imag_corrected >= 0) begin
            if (imag_rounded > MAX_POSITIVE)
                imag_quantized = MAX_POSITIVE;
            else
                imag_quantized = imag_rounded[OUT_WIDTH-1:0];
        end
        else begin
            if (imag_rounded >= (1 << (OUT_WIDTH-1)))
                imag_quantized = MAX_NEGATIVE;
            else
                imag_quantized = -$signed(imag_rounded[OUT_WIDTH-1:0]);
        end

    end

    always @(posedge clk or negedge reset_n) begin

        if (!reset_n) begin
            real_out <= 0;
            imag_out <= 0;
            valid_out <= 0;
        end
        else begin
            valid_out <= valid_in;

            if (valid_in) begin
                real_out <= real_quantized;
                imag_out <= imag_quantized;
            end
        end

    end

endmodule
