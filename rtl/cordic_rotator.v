
module cordic_rotator #(
    parameter DATA_WIDTH = 24,
    parameter ANGLE_WIDTH = 24,
    parameter ITERATIONS = 20,
    parameter signed [DATA_WIDTH-1:0] INITIAL_X = 636751
) (
    input wire clk,
    input wire reset_n,

    input wire valid_in,

    input wire signed [ANGLE_WIDTH-1:0] angle_z,
    input wire cos_neg_in,
    input wire sin_neg_in,

    output wire valid_out,

    output wire signed [DATA_WIDTH-1:0] x_out,
    output wire signed [DATA_WIDTH-1:0] y_out,

    output wire cos_neg_out,
    output wire sin_neg_out
);

    wire signed [DATA_WIDTH-1:0] x_pipe [0:ITERATIONS];
    wire signed [DATA_WIDTH-1:0] y_pipe [0:ITERATIONS];

    wire signed [ANGLE_WIDTH-1:0] z_pipe [0:ITERATIONS];

    wire valid_pipe [0:ITERATIONS];

    reg cos_neg_pipe [0:ITERATIONS];
    reg sin_neg_pipe [0:ITERATIONS];

    assign x_pipe[0] = INITIAL_X;
    assign y_pipe[0] = 0;
    assign z_pipe[0] = angle_z;

    assign valid_pipe[0] = valid_in;

    assign cos_neg_pipe[0] = cos_neg_in;
    assign sin_neg_pipe[0] = sin_neg_in;

    function [ANGLE_WIDTH-1:0] atan_lookup;
        input integer index;
        begin
            case (index)
                0:  atan_lookup = 823550;
                1:  atan_lookup = 486170;
                2:  atan_lookup = 256879;
                3:  atan_lookup = 130396;
                4:  atan_lookup = 65451;
                5:  atan_lookup = 32757;
                6:  atan_lookup = 16383;
                7:  atan_lookup = 8192;
                8:  atan_lookup = 4096;
                9:  atan_lookup = 2048;
                10: atan_lookup = 1024;
                11: atan_lookup = 512;
                12: atan_lookup = 256;
                13: atan_lookup = 128;
                14: atan_lookup = 64;
                15: atan_lookup = 32;
                16: atan_lookup = 16;
                17: atan_lookup = 8;
                18: atan_lookup = 4;
                19: atan_lookup = 2;
                default: atan_lookup = 0;
            endcase
        end
    endfunction

    genvar i;

    generate
        for (i = 0; i < ITERATIONS; i = i + 1) begin : CORDIC_PIPELINE

            cordic_stage #(
                .DATA_WIDTH(DATA_WIDTH),
                .ANGLE_WIDTH(ANGLE_WIDTH),
                .ITERATION(i),
                .ATAN_VALUE(atan_lookup(i))
            ) stage_inst (
                .clk(clk),
                .reset_n(reset_n),

                .valid_in(valid_pipe[i]),

                .x_in(x_pipe[i]),
                .y_in(y_pipe[i]),
                .z_in(z_pipe[i]),

                .valid_out(valid_pipe[i+1]),

                .x_out(x_pipe[i+1]),
                .y_out(y_pipe[i+1]),
                .z_out(z_pipe[i+1])
            );

            always @(posedge clk or negedge reset_n) begin

                if (!reset_n) begin
                    cos_neg_pipe[i+1] <= 0;
                    sin_neg_pipe[i+1] <= 0;
                end
                else begin
                    cos_neg_pipe[i+1] <= cos_neg_pipe[i];
                    sin_neg_pipe[i+1] <= sin_neg_pipe[i];
                end

            end

        end
    endgenerate

    assign x_out = x_pipe[ITERATIONS];
    assign y_out = y_pipe[ITERATIONS];

    assign valid_out = valid_pipe[ITERATIONS];

    assign cos_neg_out = cos_neg_pipe[ITERATIONS];
    assign sin_neg_out = sin_neg_pipe[ITERATIONS];

endmodule
