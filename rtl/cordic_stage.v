
module cordic_stage #(
    parameter DATA_WIDTH = 24,
    parameter ANGLE_WIDTH = 24,
    parameter ITERATION = 0,
    parameter signed [ANGLE_WIDTH-1:0] ATAN_VALUE = 0
) (
    input wire clk,
    input wire reset_n,

    input wire valid_in,

    input wire signed [DATA_WIDTH-1:0] x_in,
    input wire signed [DATA_WIDTH-1:0] y_in,
    input wire signed [ANGLE_WIDTH-1:0] z_in,

    output reg valid_out,

    output reg signed [DATA_WIDTH-1:0] x_out,
    output reg signed [DATA_WIDTH-1:0] y_out,
    output reg signed [ANGLE_WIDTH-1:0] z_out
);

    wire signed [DATA_WIDTH-1:0] x_shift;
    wire signed [DATA_WIDTH-1:0] y_shift;

    wire signed [DATA_WIDTH-1:0] x_next;
    wire signed [DATA_WIDTH-1:0] y_next;

    wire signed [ANGLE_WIDTH-1:0] z_next;

    assign x_shift = x_in >>> ITERATION;
    assign y_shift = y_in >>> ITERATION;

    assign x_next = (z_in >= 0) ? (x_in - y_shift)
                                : (x_in + y_shift);

    assign y_next = (z_in >= 0) ? (y_in + x_shift)
                                : (y_in - x_shift);

    assign z_next = (z_in >= 0) ? (z_in - ATAN_VALUE)
                                : (z_in + ATAN_VALUE);

    always @(posedge clk or negedge reset_n) begin

        if (!reset_n) begin

            x_out <= 0;
            y_out <= 0;
            z_out <= 0;
            valid_out <= 0;

        end
        else begin

            valid_out <= valid_in;

            if (valid_in) begin

                x_out <= x_next;
                y_out <= y_next;
                z_out <= z_next;

            end

        end

    end

endmodule
