# Parameterized Radix-2 DIF SDF FFT

A parameterized, pipelined implementation of a **Radix-2 Decimation-in-Frequency (DIF) Single-Path Delay Feedback (SDF) Fast Fourier Transform (FFT)** using Verilog RTL, with a SystemVerilog-based UVM verification environment.

## Overview

This project focuses on the RTL design and functional verification of a Radix-2 DIF SDF FFT architecture.

The SDF architecture processes input samples through a pipelined structure using delay elements and butterfly computation stages. It is intended to support continuous input processing while maintaining a single-path data flow.

The design and verification environment are organized separately to keep the synthesizable RTL independent of the verification infrastructure.

## Features

- Radix-2 Decimation-in-Frequency (DIF) FFT architecture.
- Single-Path Delay Feedback (SDF) structure.
- Parameterized FFT design.
- Pipelined processing architecture.
- Verilog RTL implementation.
- SystemVerilog and UVM-based verification environment.
- Functional checking using a UVM scoreboard.
- Directed and randomized test scenarios.
- Verification under different input and protocol conditions.

## Architecture

The design follows a Radix-2 DIF SDF processing architecture.

At a high level, the processing flow consists of:

1. Input sample processing.
2. Delay and feedback operations.
3. Radix-2 butterfly computations.
4. Twiddle-factor multiplication.
5. Pipelined stage-wise processing.
6. Output generation.

Each stage performs part of the FFT computation, with the SDF structure using delay elements to support the required data scheduling.

## Repository Structure

```text
.
├── rtl/
│   └── Verilog RTL source files
│
├── uvm/
│   └── SystemVerilog UVM verification environment
│
├── docs/
│   └── Design and verification documentation
│
├── results/
│   ├── fft8/
│   │   ├── simulation_logs/
│   │   ├── coverage/
│   │   ├── README.md
│   │   └── test_summary.csv
│   │
│   └── fft16/
│       ├── simulation_logs/
│       ├── coverage/
│       ├── README.md
│       └── test_summary.csv
│
├── LICENSE.md
├── README.md
└── .gitignore
```

*The directory descriptions are indicative; refer to the actual folders for their contents.*

## RTL Design

The synthesizable design is implemented in **Verilog HDL**.

The RTL is kept independent of the UVM testbench so that the design can be synthesized and reused separately from the verification environment.

The implementation is organized into individual functional modules responsible for the FFT processing stages and supporting operations.

## Verification Environment

The verification environment is developed using **SystemVerilog and UVM**.

It is organized around stimulus generation, signal driving, protocol monitoring, checking and functional coverage.

The environment includes:

- Input agent
- Output agent
- Reset driver
- Ready/backpressure driver
- Protocol monitor
- Scoreboard and reference checking
- Functional coverage subscriber
- Assertions

The scoreboard checks the DUT output against the expected reference results and monitors frame and output-sample completion.

## Verification Scenarios

The following scenarios are included in the verification suite:

| Test | Purpose |
|---|---|
| `IMPULSE` | Checks the response to an impulse input sequence. |
| `DC` | Checks the response to a constant input sequence. |
| `SINGLE_TONE` | Tests a single-frequency input. |
| `COMPLEX_TONE` | Tests a complex sinusoidal input. |
| `ZERO` | Checks the response to zero-valued input samples. |
| `RANDOM` | Tests the design with randomized input samples. |
| `MULTI_FRAME` | Checks processing across multiple consecutive frames. |
| `BACKPRESSURE` | Checks output handling under backpressure conditions. |
| `RESET_INIT` | Checks initialization and reset behaviour. |

## Simulation Environment

The simulations were conducted using **EDA Playground** ([`https://edaplayground.com/x/Wpnu`](https://edaplayground.com/x/Wpnu)) with **Cadence Xcelium 25.03-s001** and UVM 1.2.

All testbench size, width, guard-bit, and tolerance parameters are single-sourced from `uvm/fft_params_pkg.sv`. The `results/` directory contains the collected simulation summaries and coverage information.

## Results

Simulation results are organized by FFT configuration under the `results/` directory.

### FFT-8

The FFT-8 result set contains the archived results for the verification scenarios (`FFT_SIZE = 8`, 3 stages, 16-bit input, 19-bit output), including simulation summaries, a test summary CSV, and coverage information.

### FFT-16

The FFT-16 regression (`FFT_SIZE = 16`, `NUM_STAGES = 4`, `DATA_WIDTH = 16`, `GUARD_BITS = 1`, `OUTPUT_WIDTH = 21`, `TOLERANCE = 16`) passed **14/14 runs** in Cadence Xcelium 25.03-s001 with **0 UVM warnings, 0 UVM errors, 0 UVM fatals, and 0 SVA errors**:

- All 9 scenarios at default seed (`1`): 16 output samples per completed frame (32 total for 2-frame tests, 64 for `MULTI_FRAME`, 16 for `RESET_INIT`).
- Additional random-seed stress tests: `RANDOM` with `-svseed 2`, `3`, `42`, `123` and `BACKPRESSURE` with `-svseed 42` (max error across all 14 runs: **11 LSBs**, well within `TOLERANCE = 16`).

**Root causes resolved in this update:**
1. **Testbench configuration mismatch:** Previously, `testbench.sv` and several UVM files hardcoded `FFT_SIZE = 8` / `OUTPUT_WIDTH = 19`, causing the archived FFT-16 logs to output only 8 samples per frame. Parameters are now single-sourced in `uvm/fft_params_pkg.sv`.
2. **Stage-0 complex-rotation saturation bug:** Stress-testing at `FFT_SIZE = 16` with `-svseed 42` uncovered a 1,473-LSB clipping error when `a - b` near a 45° corner rotated by $W_{16}^5$ and exceeded 17-bit signed range. Adding `GUARD_BITS = 1` in `rtl/fft_processor.v` (`OUTPUT_WIDTH = DATA_WIDTH + NUM_STAGES + GUARD_BITS = 21`) eliminated clipping across all 14 runs (reducing `-svseed 42` max error from `1,473` LSBs to `7` LSBs).

Refer to [`results/fft16/README.md`](results/fft16/README.md) and [`docs/verification_results.md`](docs/verification_results.md) for full details.

## Tools and Technologies

| Category | Technology |
|---|---|
| RTL Design | Verilog HDL |
| Verification | SystemVerilog |
| Verification Methodology | UVM |
| Simulation | Cadence Xcelium |
| Simulation Platform | EDA Playground |
| Version Control | Git and GitHub |

## Documentation

The `docs/` directory contains the supporting project documentation, including design and verification details.

The `results/` directory contains the archived simulation summaries and coverage reports.

## License

This project is distributed under the terms specified in [LICENSE.md](LICENSE.md).
