# FFT-8 Verification Results

## Configuration
- FFT size: 8
- Radix-2 DIF SDF stages: 3
- Input width: 16 bits
- Output width: 19 bits
- Verification: SystemVerilog/UVM
- Simulator: Cadence Xcelium

## Reported passing scenarios

| Test | Result | Frames / recovery |
|---|---|---:|
| IMPULSE | PASS | 2 |
| DC | PASS | 2 |
| SINGLE_TONE | PASS | 2 |
| COMPLEX_TONE | PASS | 2 |
| RANDOM | PASS | 2 |
| MULTI_FRAME | PASS | 4 |
| BACKPRESSURE | PASS | 2 |
| RESET_INIT | PASS | 1 recovery frame |

The reset test sends an incomplete frame, asserts reset, reinitializes the FFT, and then checks recovery using a fresh DC frame.

## Files
- `test_summary.csv`: concise scenario summary.
- `simulation_logs/`: curated per-test result summaries.
- `coverage/coverage_summary.txt`: coverage evidence and notes.

## Important provenance note
The `.log` files in `simulation_logs/` are concise, curated summaries of the reported test outcomes. They are **not raw Cadence Xcelium transcript files**. Replace or supplement them with the original simulator logs if you have those files available.

Numeric FFT-8 coverage percentages are not included here because the individual FFT-8 coverage reports are not present in the currently available evidence. No coverage percentages have been inferred or fabricated.
