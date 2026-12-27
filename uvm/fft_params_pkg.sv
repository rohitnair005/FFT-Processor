`ifndef FFT_PARAMS_PKG_SV
`define FFT_PARAMS_PKG_SV

package fft_params_pkg;

    parameter int FFT_SIZE      = 16;
    parameter int DATA_WIDTH    = 16;
    parameter int TWIDDLE_WIDTH = 16;
    parameter int NUM_STAGES    = $clog2(FFT_SIZE);

    // +1 guard bit prevents complex-rotation saturation for full-scale inputs
    // (|z * W| <= sqrt(2) * max(|Re|, |Im|) across cascaded DIF SDF stages).
    parameter int GUARD_BITS    = 1;
    parameter int OUTPUT_WIDTH  = DATA_WIDTH + NUM_STAGES + GUARD_BITS;

    // Scoreboard fixed-point tolerance (LSBs) for Q15 twiddles + 20-iter CORDIC
    // rounding accumulation across NUM_STAGES cascaded radix-2 SDF DIF stages
    // with GUARD_BITS enabled (max observed error across verified seeds: 11 LSBs).
    parameter int TOLERANCE     = 16;

endpackage

`endif
