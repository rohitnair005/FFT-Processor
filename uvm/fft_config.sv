`ifndef FFT_CONFIG_SV
`define FFT_CONFIG_SV

class fft_config extends uvm_object;

  int FFT_SIZE      = fft_params_pkg::FFT_SIZE;
  int DATA_WIDTH    = fft_params_pkg::DATA_WIDTH;
  int TWIDDLE_WIDTH = fft_params_pkg::TWIDDLE_WIDTH;
  int GUARD_BITS    = fft_params_pkg::GUARD_BITS;
  int OUTPUT_WIDTH  = fft_params_pkg::OUTPUT_WIDTH;
  int NUM_STAGES    = fft_params_pkg::NUM_STAGES;

endclass

`endif