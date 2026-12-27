# FFT-16 Verification Results

## Verified Configuration
- **FFT size**: `16`
- **Radix-2 DIF SDF stages**: `4`
- **Input width**: `16` bits signed
- **Twiddle width**: `16` bits signed (Q15, 20-iteration CORDIC)
- **Guard bits**: `1` (`GUARD_BITS = 1` in `rtl/fft_processor.v` and `uvm/fft_params_pkg.sv`)
- **Output width**: `21` bits signed (`DATA_WIDTH + NUM_STAGES + GUARD_BITS`)
- **Scoreboard tolerance**: `16` LSBs
- **Verification**: SystemVerilog / UVM 1.2 (parameters single-sourced in `uvm/fft_params_pkg.sv`)
- **Simulator**: Cadence Xcelium 25.03-s001 on EDA Playground ([`https://edaplayground.com/x/Wpnu`](https://edaplayground.com/x/Wpnu))

## Regression Results (14/14 PASS)

| Test / Run Options | Result | In Samples / Frames | Out Samples / Frames | Outputs / Frame | Resets | Match / Mismatch | Max `|Err|` (`Re`, `Im`) | `UVM_INFO / WARN / ERR / FATAL` |
|---|---|---:|---:|---:|---:|---:|---|---|
| `RANDOM` (seed 1) | PASS | 47 / 2 | 32 / 2 | 16.0 | 1 | 32 / 0 | `(10, 6)` | `177 / 0 / 0 / 0` |
| `IMPULSE` | PASS | 47 / 2 | 32 / 2 | 16.0 | 1 | 32 / 0 | `(0, 0)` | `177 / 0 / 0 / 0` |
| `DC` | PASS | 47 / 2 | 32 / 2 | 16.0 | 1 | 32 / 0 | `(0, 0)` | `177 / 0 / 0 / 0` |
| `SINGLE_TONE` | PASS | 47 / 2 | 32 / 2 | 16.0 | 1 | 32 / 0 | `(1, 0)` | `177 / 0 / 0 / 0` |
| `COMPLEX_TONE` | PASS | 47 / 2 | 32 / 2 | 16.0 | 1 | 32 / 0 | `(0, 0)` | `177 / 0 / 0 / 0` |
| `ZERO` | PASS | 47 / 2 | 32 / 2 | 16.0 | 1 | 32 / 0 | `(0, 0)` | `177 / 0 / 0 / 0` |
| `MULTI_FRAME` | PASS | 79 / 4 | 64 / 4 | 16.0 | 1 | 64 / 0 | `(0, 0)` | `309 / 0 / 0 / 0` |
| `BACKPRESSURE +FFT_BACKPRESSURE` (seed 1) | PASS | 47 / 2 | 32 / 2 | 16.0 | 1 | 32 / 0 | `<= 10` | `177 / 0 / 0 / 0` |
| `RESET_INIT` | PASS | 34 / 1 | 16 / 1 | 16.0 | 2 | 16 / 0 | `(0, 0)` | `128 / 0 / 0 / 0` |
| `RANDOM -svseed 2` | PASS | 47 / 2 | 32 / 2 | 16.0 | 1 | 32 / 0 | `(6, 9)` | `177 / 0 / 0 / 0` |
| `RANDOM -svseed 3` | PASS | 47 / 2 | 32 / 2 | 16.0 | 1 | 32 / 0 | `(10, 7)` | `177 / 0 / 0 / 0` |
| `RANDOM -svseed 42` | PASS | 47 / 2 | 32 / 2 | 16.0 | 1 | 32 / 0 | `(7, 7)` | `177 / 0 / 0 / 0` |
| `RANDOM -svseed 123` | PASS | 47 / 2 | 32 / 2 | 16.0 | 1 | 32 / 0 | `(7, 11)` | `177 / 0 / 0 / 0` |
| `BACKPRESSURE +FFT_BACKPRESSURE -svseed 42` | PASS | 47 / 2 | 32 / 2 | 16.0 | 1 | 32 / 0 | `(7, 7)` | `177 / 0 / 0 / 0` |

All 14 runs report **0 UVM warnings, 0 UVM errors, 0 UVM fatals, 0 SVA errors, and 0 `FRAME_ERROR`s**. Overall maximum absolute error across all 14 runs is **11 LSBs** (within `TOLERANCE = 16`).

## Issues Found & Fixed
1. **Previous 8-point override:** The earlier archived summaries (`2026-11-28`) had 8 output samples per frame because `uvm/testbench.sv` and several testbench files hardcoded `FFT_SIZE = 8` / `OUTPUT_WIDTH = 19`. Fixed by single-sourcing parameters in `uvm/fft_params_pkg.sv`.
2. **Stage-0 complex-rotation saturation (`-svseed 42`):** With `OUTPUT_WIDTH = 20` (0 guard bits), `-svseed 42` clipped in Stage 0 (`k=5`, `diff=(46232, -53379)` rotated by $W_{16}^5$ reached `-67008.0`, overflowing 17-bit signed `-65536` and producing `1,473`-LSB errors across Outputs 8–15). Adding `GUARD_BITS = 1` in `rtl/fft_processor.v` (`OUTPUT_WIDTH = 21`) eliminated clipping completely (`-svseed 42` max error dropped to `7` LSBs).

## Files
- `test_summary.csv`: verified scenario-level results and scoreboard counts (14 runs including extra seeds).
- `simulation_logs/`: curated per-test result summaries from the 2026-12-27 Cadence Xcelium 25.03-s001 rerun.
- `coverage/coverage_summary.txt`: note on coverage data provenance.

## Provenance
These summaries were curated from the live Cadence Xcelium 25.03-s001 runs executed on EDA Playground (`https://edaplayground.com/x/Wpnu`) on 2026-12-27. They are concise summaries, not raw Cadence transcript files.
