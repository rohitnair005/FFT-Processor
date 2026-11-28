# FFT-16 Verification Results

## Intended configuration
- FFT size: 16 (as identified for this run by the project owner)
- Radix-2 DIF SDF stages: 4
- Input width: 16 bits
- Expected output width: 20 bits
- Verification: SystemVerilog/UVM
- Simulator: Cadence Xcelium 25.03-s001

## Reported passing scenarios

| Test | Result | Completed input/output frames | Output samples reported |
|---|---|---:|---:|
| IMPULSE | PASS | 2/2 | 16 |\n| DC | PASS | 2/2 | 16 |\n| SINGLE_TONE | PASS | 2/2 | 16 |\n| COMPLEX_TONE | PASS | 2/2 | 16 |\n| ZERO | PASS | 2/2 | 16 |\n| RANDOM | PASS | 2/2 | 16 |\n| MULTI_FRAME | PASS | 4/4 | 32 |\n| BACKPRESSURE | PASS | 2/2 | 16 |\n| RESET_INIT | PASS | 1/1 | 8 |\n
All nine uploaded transcripts report zero UVM warnings, zero UVM errors, and zero UVM fatals. The individual scoreboard output comparisons and frame/count checks are represented by the PASS outcomes in the curated summaries.

## Important parameter/count consistency note

The project owner identifies these runs as the FFT-16 test set. However, the scoreboard totals in the supplied transcripts show **8 output samples per completed frame** (for example, RANDOM: 2 frames / 16 samples; MULTI_FRAME: 4 frames / 32 samples; RESET_INIT: 1 recovery frame / 8 samples).

That observed count is inconsistent with the expected FFT-16 behavior of 16 output samples per frame. The source files and elaborated parameter printout were not included with these logs, so this folder preserves the reported results without silently changing or interpreting those counters. Before presenting this folder as conclusive FFT-16 evidence on GitHub, verify the elaborated `FFT_SIZE` and the scoreboard's frame-length parameter for these exact runs.

## Files
- `test_summary.csv`: scenario-level result and scoreboard counts.
- `simulation_logs/`: curated per-test result summaries, one per uploaded transcript.
- `coverage/coverage_summary.txt`: per-run functional coverage values and caveats.

## Coverage notes
Coverage percentages are copied from each individual run's printed functional coverage summary. They are **not merged coverage** across all nine tests. The scenario coverage is 11.11% in each individual run because each run samples one of the nine scenario bins. Xcelium also reports that per-instance covergroup data is not dumped because `per_instance` is set to 0; see the original transcripts for simulator coverage warnings.

## Provenance
The summaries were generated from the nine uploaded Xcelium transcripts dated 2026-11-28. They are curated summaries, **not raw Cadence transcript files**. Retain the original transcripts separately if raw-log archival is required.
