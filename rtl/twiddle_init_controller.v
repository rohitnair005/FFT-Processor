
module twiddle_init_controller #(
    parameter FFT_SIZE = 16,
    parameter INDEX_WIDTH = (FFT_SIZE <= 2) ? 1 : $clog2(FFT_SIZE),
    parameter CORDIC_LATENCY = 21,
    parameter TWIDDLE_WIDTH = 16
) (
    input wire clk,
    input wire reset_n,
    input wire start_init,

    // Request interface to coefficient generator
    output reg coeff_valid_in,
    output reg [INDEX_WIDTH-1:0] coeff_index,

    // Returned coefficient interface
    input wire coeff_valid_out,
    input wire signed [TWIDDLE_WIDTH-1:0] coeff_real,
    input wire signed [TWIDDLE_WIDTH-1:0] coeff_imag,

    // Memory write interface
    output wire mem_write_enable,
    output wire [INDEX_WIDTH-1:0] mem_write_addr,
    output wire signed [TWIDDLE_WIDTH-1:0] mem_write_real,
    output wire signed [TWIDDLE_WIDTH-1:0] mem_write_imag,

    output reg init_busy,
    output reg init_done
);

    localparam DEPTH = FFT_SIZE / 2;

    localparam COUNT_WIDTH =
        (DEPTH <= 1) ? 1 : $clog2(DEPTH + 1);

    reg [COUNT_WIDTH-1:0] request_counter;

    reg [INDEX_WIDTH-1:0] index_pipe [0:CORDIC_LATENCY-1];
    reg valid_pipe [0:CORDIC_LATENCY-1];

    integer i;

    // Delay request indices to align with returned coefficients.
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            for (i = 0; i < CORDIC_LATENCY; i = i + 1) begin
                index_pipe[i] <= 0;
                valid_pipe[i] <= 0;
            end
        end
        else begin
            index_pipe[0] <= coeff_index;
            valid_pipe[0] <= coeff_valid_in;

            for (i = 1; i < CORDIC_LATENCY; i = i + 1) begin
                index_pipe[i] <= index_pipe[i-1];
                valid_pipe[i] <= valid_pipe[i-1];
            end
        end
    end

    // Generate sequential coefficient requests.
    always @(*) begin
        coeff_valid_in = 1'b0;
        coeff_index = 0;

        if (init_busy && request_counter < DEPTH) begin
            coeff_valid_in = 1'b1;
            coeff_index = request_counter[INDEX_WIDTH-1:0];
        end
    end

    // Initialization control.
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            request_counter <= 0;
            init_busy <= 0;
            init_done <= 0;
        end
        else begin
            if (start_init && !init_busy && !init_done) begin
                request_counter <= 0;
                init_busy <= 1;
            end
            else if (init_busy && request_counter < DEPTH) begin
                request_counter <= request_counter + 1'b1;
            end

            if (coeff_valid_out &&
                valid_pipe[CORDIC_LATENCY-1] &&
                index_pipe[CORDIC_LATENCY-1] == DEPTH-1) begin

                init_busy <= 0;
                init_done <= 1;
            end
        end
    end

    assign mem_write_enable =
        coeff_valid_out && valid_pipe[CORDIC_LATENCY-1];

    assign mem_write_addr =
        index_pipe[CORDIC_LATENCY-1];

    assign mem_write_real = coeff_real;
    assign mem_write_imag = coeff_imag;

endmodule
