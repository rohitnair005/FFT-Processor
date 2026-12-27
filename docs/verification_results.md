# Verification Results

## 1. Overview

The parameterized Radix-2 DIF SDF FFT processor was verified using a
SystemVerilog/UVM testbench and Cadence Xcelium.

The verification environment includes: - An active input agent and a
passive output agent. - A reference model and scoreboard for checking
FFT outputs. - Directed and constrained-random stimulus. - Functional
coverage for input data, frame behavior, output data, protocol activity,
and test scenarios. - SystemVerilog Assertions (SVA) for selected
interface and protocol properties. - Reset and initialization handling,
including backpressure testing.

The DUT RTL is implemented in Verilog. SystemVerilog and UVM are used
for verification.

## 2. Configurations Tested

| Configuration | FFT Size | Stages | Input Width | Guard Bits | Output Width | Scoreboard Tolerance |
|---|---:|---:|---:|---:|---:|---:|
| FFT-8 *(archived)* | 8 | 3 | 16 bits | 0 | 19 bits | 8 LSBs |
| FFT-16 *(verified)* | 16 | 4 | 16 bits | 1 | 21 bits | 16 LSBs |

All FFT-16 testbench parameters are single-sourced from `uvm/fft_params_pkg.sv`. The live simulation setup is hosted at [`https://edaplayground.com/x/Wpnu`](https://edaplayground.com/x/Wpnu).

## 3. FFT-8 Verification

The following FFT-8 scenarios were reported as passing:

  Test scenario                Result               Frames
  ---------------------------- -------- ------------------
  Impulse input                PASS                      2
  DC input                     PASS                      2
  Single-tone input            PASS                      2
  Complex-tone input           PASS                      2
  Random input                 PASS                      2
  Multi-frame operation        PASS                      4
  Backpressure handling        PASS                      2
  Reset and reinitialization   PASS       1 recovery frame

All listed FFT-8 tests completed without reported UVM errors or fatals.

### FFT-8 test coverage

The FFT-8 regression exercised directed input patterns (impulse, DC,
single-tone, complex-tone, and zero input), random input, multi-frame
streaming, output backpressure, and reset/reinitialization.

The table records the scenarios reported as passing. It does not imply
exhaustive testing of every possible input sequence or protocol
condition.

## 4. FFT-16 Verification

The FFT-16 suite was rerun in **Cadence Xcelium 25.03-s001** after:
1. Single-sourcing all UVM/DUT parameters in `uvm/fft_params_pkg.sv` (fixing the previous 8-point / 19-bit hardcoded overrides in `uvm/testbench.sv` and related testbench files).
2. Adding `GUARD_BITS = 1` in `rtl/fft_processor.v` (`INTERNAL_DATA_WIDTH = DATA_WIDTH + GUARD_BITS`, `OUTPUT_WIDTH = DATA_WIDTH + NUM_STAGES + GUARD_BITS = 21`) to fix a Stage-0 complex-rotation saturation clip uncovered by `-svseed 42` (`1,473` LSBs before fix -> `7` LSBs after fix).

### Configuration
- FFT size: `16`
- Number of stages: `4`
- Input width: `16` bits signed
- Twiddle width: `16` bits signed (Q15, 20-iteration CORDIC)
- Guard bits: `1` (internal stage widths `18 -> 19 -> 20 -> 21`)
- Output width: `21` bits signed
- Scoreboard tolerance: `16` LSBs

### Full regression results (14/14 PASS)

| Test / Run Options | In Samples / Frames | Out Samples / Frames | Outputs / Frame | Resets | Match / Mismatch | Max `|Err|` (`Re`, `Im`) | `UVM_INFO / WARN / ERR / FATAL` |
|---|---|---|---:|---:|---|---:|---|
| `RANDOM` (seed 1) | 47 / 2 | 32 / 2 | 16.0 | 1 | 32 / 0 | `(10, 6)` | `177 / 0 / 0 / 0` |
| `IMPULSE` | 47 / 2 | 32 / 2 | 16.0 | 1 | 32 / 0 | `(0, 0)` | `177 / 0 / 0 / 0` |
| `DC` | 47 / 2 | 32 / 2 | 16.0 | 1 | 32 / 0 | `(0, 0)` | `177 / 0 / 0 / 0` |
| `SINGLE_TONE` | 47 / 2 | 32 / 2 | 16.0 | 1 | 32 / 0 | `(1, 0)` | `177 / 0 / 0 / 0` |
| `COMPLEX_TONE` | 47 / 2 | 32 / 2 | 16.0 | 1 | 32 / 0 | `(0, 0)` | `177 / 0 / 0 / 0` |
| `ZERO` | 47 / 2 | 32 / 2 | 16.0 | 1 | 32 / 0 | `(0, 0)` | `177 / 0 / 0 / 0` |
| `MULTI_FRAME` | 79 / 4 | 64 / 4 | 16.0 | 1 | 64 / 0 | `(0, 0)` | `309 / 0 / 0 / 0` |
| `BACKPRESSURE +FFT_BACKPRESSURE` (seed 1) | 47 / 2 | 32 / 2 | 16.0 | 1 | 32 / 0 | `<= 10` | `177 / 0 / 0 / 0` |
| `RESET_INIT` | 34 / 1 | 16 / 1 | 16.0 | 2 | 16 / 0 | `(0, 0)` | `128 / 0 / 0 / 0` |
| `RANDOM -svseed 2` | 47 / 2 | 32 / 2 | 16.0 | 1 | 32 / 0 | `(6, 9)` | `177 / 0 / 0 / 0` |
| `RANDOM -svseed 3` | 47 / 2 | 32 / 2 | 16.0 | 1 | 32 / 0 | `(10, 7)` | `177 / 0 / 0 / 0` |
| `RANDOM -svseed 42` | 47 / 2 | 32 / 2 | 16.0 | 1 | 32 / 0 | `(7, 7)` | `177 / 0 / 0 / 0` |
| `RANDOM -svseed 123` | 47 / 2 | 32 / 2 | 16.0 | 1 | 32 / 0 | `(7, 11)` | `177 / 0 / 0 / 0` |
| `BACKPRESSURE +FFT_BACKPRESSURE -svseed 42` | 47 / 2 | 32 / 2 | 16.0 | 1 | 32 / 0 | `(7, 7)` | `177 / 0 / 0 / 0` |

- **Overall maximum error across all 14 runs:** `11` LSBs (Output 11 imag in `RANDOM -svseed 123`, well within `TOLERANCE = 16`).
- **Assertions / protocol checks:** 0 SVA errors and 0 `FRAME_ERROR` messages across all 14 runs.

## 5. Simulation Evidence

Add selected, readable screenshots in the `docs/` directory and link
them here.

Suggested files:

  -----------------------------------------------------------------------
  Evidence                            Suggested file
  ----------------------------------- -----------------------------------
  Project overview and FFT-8          `project_overview.png`
  verification summary                

  RTL architecture and module         `rtl_architecture.png`
  hierarchy                           

  Generalized Radix-2 DIF signal-flow `dif_sdf_flow_graph.png`
  graph                               

  Individual DIF SDF stage operation  `dif_stage_operation.png`

  FFT-16 Xcelium waveform             `waveform_fft16.png`
  -----------------------------------------------------------------------

Example Markdown embedding (adjust filenames or paths to match the
repository):

``` markdown
![FFT-16 simulation waveform](waveform_fft16.png)
```

## 6. Tools

-   Verilog RTL
-   SystemVerilog
-   Universal Verification Methodology (UVM)
-   Cadence Xcelium

## 7. Verification Scope and Notes

-   FFT-8: the directed, random, multi-frame, backpressure, and
    reset/reinitialization scenarios listed above were reported as
    passing.
-   FFT-16: all 9 scenarios (`IMPULSE`, `DC`, `SINGLE_TONE`,
    `COMPLEX_TONE`, `ZERO`, `RANDOM`, `MULTI_FRAME`, `BACKPRESSURE`,
    `RESET_INIT`) plus extra random seeds (`2`, `3`, `42`, `123` and
    `BACKPRESSURE -svseed 42`) passed in Cadence Xcelium 25.03-s001 with
    16 output samples per frame, 0 UVM warnings/errors/fatals, and max
    absolute error of `11` LSBs against `TOLERANCE = 16`.
-   The previous FFT-16 logs in git had been generated with hardcoded
    8-point testbench overrides (`23` input samples / `8` output samples
    per frame) and have been replaced with the verified 16-point results.
-   Passing these tests demonstrates successful behavior for the
    exercised scenarios; it is not a formal proof of correctness for all
    possible input values, sequences, or operating conditions.

## 8. Summary

Both FFT-8 (archived) and FFT-16 (all 9 scenarios + multi-seed stress
tests, 14/14 runs passing) are verified in Cadence Xcelium 25.03-s001.
With `uvm/fft_params_pkg.sv` single-sourcing parameters and
`GUARD_BITS = 1` preventing complex-rotation saturation, all 16-point
frames produce exactly 16 matched outputs per frame within the
documented 16-LSB fixed-point tolerance.
