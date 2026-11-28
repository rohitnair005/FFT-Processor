`ifndef FFT_CONFIG_SV
`define FFT_CONFIG_SV

class fft_config extends uvm_object;

  int FFT_SIZE = 16;
  int DATA_WIDTH = 16;
  int TWIDDLE_WIDTH = 16;
  int OUTPUT_WIDTH = 19;
  int NUM_STAGES = 3;

endclass

`endif