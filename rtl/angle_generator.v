
module angle_generator #(
    parameter FFT_SIZE = 16,
    parameter INDEX_WIDTH = (FFT_SIZE <= 2) ? 1 : $clog2(FFT_SIZE),
    parameter ANGLE_WIDTH = 24,
    parameter ANGLE_FRAC_BITS = 20
) (
    input wire [INDEX_WIDTH-1:0] twiddle_index,

    output reg signed [ANGLE_WIDTH-1:0] angle_z,
    output reg cos_neg,
    output reg sin_neg
);

    localparam [63:0] TWO_PI_Q20 = 64'd6588397;
    localparam [63:0] PI_Q20     = 64'd3294199;
    localparam [63:0] HALF_PI_Q20 = 64'd1647099;

    reg [63:0] angle_product;
    reg [63:0] angle_fixed;
    reg [63:0] reduced_angle;

    always @(*) begin

        angle_product = twiddle_index * TWO_PI_Q20;
        angle_fixed = angle_product / FFT_SIZE;

        angle_z = 0;
        cos_neg = 0;
        sin_neg = 0;
        reduced_angle = 0;

        if (angle_fixed <= HALF_PI_Q20) begin

            reduced_angle = angle_fixed;
            cos_neg = 0;

        end
        else begin

            reduced_angle = PI_Q20 - angle_fixed;
            cos_neg = 1;

        end

        angle_z = reduced_angle[ANGLE_WIDTH-1:0];

    end

endmodule
