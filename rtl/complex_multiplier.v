
module complex_multiplier #(
  parameter DIFF_WIDTH = 17,
  parameter TWIDDLE_WIDTH = 16,
  parameter PRODUCT_WIDTH = DIFF_WIDTH + TWIDDLE_WIDTH + 1
) (
  input wire signed [DIFF_WIDTH-1:0] data_real,
  input wire signed [DIFF_WIDTH-1:0] data_imag,
  input wire signed [TWIDDLE_WIDTH-1:0] twiddle_real,
  input wire signed [TWIDDLE_WIDTH-1:0] twiddle_imag,

  output wire signed [PRODUCT_WIDTH-1:0] product_real,
  output wire signed [PRODUCT_WIDTH-1:0] product_imag
);

  localparam MULT_WIDTH = DIFF_WIDTH + TWIDDLE_WIDTH;

  wire signed [MULT_WIDTH-1:0] p1;
  wire signed [MULT_WIDTH-1:0] p2;
  wire signed [MULT_WIDTH-1:0] p3;
  wire signed [MULT_WIDTH-1:0] p4;

  wire signed [PRODUCT_WIDTH-1:0] p1_ext;
  wire signed [PRODUCT_WIDTH-1:0] p2_ext;
  wire signed [PRODUCT_WIDTH-1:0] p3_ext;
  wire signed [PRODUCT_WIDTH-1:0] p4_ext;

  assign p1 = data_real * twiddle_real;
  assign p2 = data_imag * twiddle_imag;
  assign p3 = data_real * twiddle_imag;
  assign p4 = data_imag * twiddle_real;

  assign p1_ext = {{(PRODUCT_WIDTH-MULT_WIDTH){p1[MULT_WIDTH-1]}},p1};
  assign p2_ext = {{(PRODUCT_WIDTH-MULT_WIDTH){p2[MULT_WIDTH-1]}},p2};
  assign p3_ext = {{(PRODUCT_WIDTH-MULT_WIDTH){p3[MULT_WIDTH-1]}},p3};
  assign p4_ext = {{(PRODUCT_WIDTH-MULT_WIDTH){p4[MULT_WIDTH-1]}},p4};

  assign product_real = p1_ext - p2_ext;
  assign product_imag = p3_ext + p4_ext;

endmodule
