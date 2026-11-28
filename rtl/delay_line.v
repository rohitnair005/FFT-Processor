
module delay_line #(
  parameter SAMPLE_WIDTH = 17,
  parameter DELAY_LEN = 4
) (
  input wire clk,
  input wire reset_n,
  input wire enable,

  input wire signed [SAMPLE_WIDTH-1:0] data_in_real,
  input wire signed [SAMPLE_WIDTH-1:0] data_in_imag,

  output wire signed [SAMPLE_WIDTH-1:0] data_out_real,
  output wire signed [SAMPLE_WIDTH-1:0] data_out_imag
);

  reg signed [SAMPLE_WIDTH-1:0] real_mem [0:DELAY_LEN-1];
  reg signed [SAMPLE_WIDTH-1:0] imag_mem [0:DELAY_LEN-1];

  integer i;

  always @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
      for (i = 0; i < DELAY_LEN; i = i + 1) begin
        real_mem[i] <= 0;
        imag_mem[i] <= 0;
      end
    end
    else if (enable) begin
      for (i = DELAY_LEN-1; i > 0; i = i-1) begin
        real_mem[i] <= real_mem[i-1];
        imag_mem[i] <= imag_mem[i-1];
      end

      real_mem[0] <= data_in_real;
      imag_mem[0] <= data_in_imag;
    end
  end

  assign data_out_real = real_mem[DELAY_LEN-1];
  assign data_out_imag = imag_mem[DELAY_LEN-1];

endmodule
