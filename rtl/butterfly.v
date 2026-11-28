
module butterfly #(
  parameter DATA_WIDTH = 16
) (
  input wire signed [DATA_WIDTH-1:0] a_real,
  input wire signed [DATA_WIDTH-1:0] a_imag,
  input wire signed [DATA_WIDTH-1:0] b_real,
  input wire signed [DATA_WIDTH-1:0] b_imag,

  output reg signed [DATA_WIDTH:0] sum_real,
  output reg signed [DATA_WIDTH:0] sum_imag,
  output reg signed [DATA_WIDTH:0] diff_real,
  output reg signed [DATA_WIDTH:0] diff_imag
);

  always @(*) begin
    sum_real  = {a_real[DATA_WIDTH-1], a_real}
              + {b_real[DATA_WIDTH-1], b_real};

    sum_imag  = {a_imag[DATA_WIDTH-1], a_imag}
              + {b_imag[DATA_WIDTH-1], b_imag};

    diff_real = {a_real[DATA_WIDTH-1], a_real}
              - {b_real[DATA_WIDTH-1], b_real};

    diff_imag = {a_imag[DATA_WIDTH-1], a_imag}
              - {b_imag[DATA_WIDTH-1], b_imag};
  end

endmodule
