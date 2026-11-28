
module twiddle_addr_gen #(
    parameter FFT_SIZE = 16,
    parameter STAGE_INDEX = 0,
    parameter INDEX_WIDTH = (FFT_SIZE <= 2) ? 1 : $clog2(FFT_SIZE)
) (
    input wire clk,
    input wire reset_n,
    input wire enable,

    output wire [INDEX_WIDTH-1:0] twiddle_index
);

    localparam TWIDDLE_COUNT =
        FFT_SIZE >> (STAGE_INDEX + 1);

    localparam POSITION_WIDTH =
        (TWIDDLE_COUNT <= 1) ? 1 : $clog2(TWIDDLE_COUNT);

    reg [POSITION_WIDTH-1:0] position_counter;

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            position_counter <= 0;
        end
        else if (enable) begin
            if (position_counter == TWIDDLE_COUNT-1)
                position_counter <= 0;
            else
                position_counter <= position_counter + 1'b1;
        end
    end

    assign twiddle_index =
        position_counter << STAGE_INDEX;

endmodule
