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

  ---------------------------------------------------------------------------
  Configuration         FFT size      Number of    Input width   Output width
                                         stages                
  --------------- -------------- -------------- -------------- --------------
  FFT-8                        8              3        16 bits        19 bits

  FFT-16                      16              4        16 bits        20 bits
  ---------------------------------------------------------------------------

The output widths shown above are the configurations used in the
corresponding verification setups.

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

The FFT-16 random test was run with: - FFT size: 16 - Number of stages:
4 - Input width: 16 bits - Output width: 20 bits

### Scoreboard and frame results

  Metric                      Result
  ------------------------- --------
  Input samples captured          23
  Completed input frames           2
  Completed output frames          2
  Output samples compared         16
  Output samples matched          16
  Reset count                      1

The scoreboard compared all 16 output samples against the reference
model. The comparisons passed within the configured tolerance.

### UVM report summary

  Severity     Count
  ---------- -------
  INFO            97
  WARNING          0
  ERROR            0
  FATAL            0

### Functional coverage reported by the FFT-16 random test

  Coverage group     Reported coverage
  ---------------- -------------------
  Input data                    32.00%
  Frame                         83.33%
  Output data                   32.00%
  Protocol                      87.50%
  Scenario                      11.11%

Additional reported protocol coverage: - Input handshake: 100% - Output
handshake: 100% - Input stall: 50% - Output stall: 50%

The scenario coverage is 11.11% because this run sampled the random
scenario out of the nine defined scenarios. These figures describe this
test run; they are not an aggregate coverage result across all
configurations and tests.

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
-   FFT-16: the random test was verified for two 16-point frames, with
    all 16 output samples matching the reference model within the
    configured tolerance.
-   The FFT-16 result documented here is for the random test run only.
    It should not be interpreted as evidence that every FFT-8 scenario
    was also rerun at FFT-16.
-   Passing these tests demonstrates successful behavior for the
    exercised scenarios; it is not a formal proof of correctness for all
    possible input values, sequences, or operating conditions.

## 8. Summary

The FFT-8 verification suite passed the listed functional and protocol
scenarios. The FFT-16 random test also passed, with two completed frames
and 16 out of 16 output samples matching the reference model within the
configured tolerance. The results provide simulation-based evidence for
the parameterized FFT implementation and its streaming interface under
the tested conditions.
