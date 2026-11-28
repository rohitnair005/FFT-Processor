
module twiddle_coeff_mem #(
    parameter FFT_SIZE = 16,
    parameter TWIDDLE_WIDTH = 16,
    parameter ADDR_WIDTH =
        (FFT_SIZE <= 2) ? 1 : $clog2(FFT_SIZE/2),
    parameter NUM_READ_PORTS =
        (FFT_SIZE <= 2) ? 1 : $clog2(FFT_SIZE)
) (
    input wire clk,
    input wire reset_n,

    // Write interface
    input wire write_enable,
    input wire [ADDR_WIDTH-1:0] write_addr,
    input wire signed [TWIDDLE_WIDTH-1:0] write_real,
    input wire signed [TWIDDLE_WIDTH-1:0] write_imag,

    // Packed multiport read interface
    input wire [NUM_READ_PORTS*ADDR_WIDTH-1:0] read_addr,
    output wire [NUM_READ_PORTS*TWIDDLE_WIDTH-1:0] read_real,
    output wire [NUM_READ_PORTS*TWIDDLE_WIDTH-1:0] read_imag
);

    localparam DEPTH = FFT_SIZE / 2;

    reg signed [TWIDDLE_WIDTH-1:0] real_mem [0:DEPTH-1];
    reg signed [TWIDDLE_WIDTH-1:0] imag_mem [0:DEPTH-1];

    integer i;

    // Synchronous coefficient write.
    always @(posedge clk) begin
        if (write_enable) begin
            real_mem[write_addr] <= write_real;
            imag_mem[write_addr] <= write_imag;
        end
    end

    // Combinational multiport reads.
    genvar p;

    generate
        for (p = 0; p < NUM_READ_PORTS; p = p + 1) begin : READ_PORTS

            wire [ADDR_WIDTH-1:0] current_addr;

            assign current_addr =
                read_addr[p*ADDR_WIDTH +: ADDR_WIDTH];

            assign read_real[p*TWIDDLE_WIDTH +: TWIDDLE_WIDTH] =
                real_mem[current_addr];

            assign read_imag[p*TWIDDLE_WIDTH +: TWIDDLE_WIDTH] =
                imag_mem[current_addr];

        end
    endgenerate

endmodule
