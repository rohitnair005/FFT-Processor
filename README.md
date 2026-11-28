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

The simulations were conducted using **EDA Playground** with **Cadence Xcelium 25.03-s001** and UVM.

The RTL and verification sources are compiled and executed through the EDA Playground environment.

The project does not currently include a separate local simulation-script flow. The `results/` directory contains the collected simulation summaries and coverage information.

## Results

Simulation results are organized by FFT configuration under the `results/` directory.

### FFT-8

The FFT-8 result set contains the archived results for the verification scenarios, including simulation summaries, a test summary CSV and coverage information.

### FFT-16

The FFT-16 result set contains the corresponding archived scenario summaries and coverage information.

**Configuration verification note:** The archived FFT-16 logs report 8 output samples per completed frame. Since a 16-point FFT should produce 16 output samples per frame, the elaborated FFT configuration and frame-length setting should be confirmed before treating these logs as conclusive 16-point FFT verification evidence.

Refer to the individual result folders for the detailed test summaries.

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
