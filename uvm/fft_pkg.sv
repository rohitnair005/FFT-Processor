
`ifndef FFT_PKG_SV
`define FFT_PKG_SV

package fft_pkg;

    import uvm_pkg::*;
    import fft_params_pkg::*;
    `include "uvm_macros.svh"

    // =========================================
    // 1. TRANSACTIONS
    // =========================================

    `include "fft_transaction.sv"
    `include "fft_protocol_transaction.sv"

    // =========================================
    // 2. CONFIGURATION
    // =========================================

    `include "fft_config.sv"

    // =========================================
    // 3. REFERENCE MODEL
    // =========================================

    `include "fft_reference_model.sv"

    // =========================================
    // 4. SEQUENCES
    // =========================================

    `include "fft_sequence.sv"
    `include "fft_random_seq.sv"

    // =========================================
    // 5. SEQUENCER AND DRIVERS
    // =========================================

    `include "fft_sequencer.sv"
    `include "fft_driver.sv"
    `include "fft_ready_driver.sv"
    `include "fft_reset_driver.sv"

    // =========================================
    // 6. MONITORS
    // =========================================

    `include "fft_input_monitor.sv"
    `include "fft_output_monitor.sv"
    `include "fft_protocol_monitor.sv"

    // =========================================
    // 7. AGENTS
    // =========================================

    `include "fft_input_agent.sv"
    `include "fft_output_agent.sv"

    // =========================================
    // 8. SCOREBOARD AND COVERAGE
    // =========================================

    `include "fft_scoreboard.sv"
    `include "fft_coverage.sv"

    // =========================================
    // 9. ENVIRONMENT
    // =========================================

    `include "fft_env.sv"

    // =========================================
    // 10. TESTS
    // =========================================

    `include "fft_tests.sv"

endpackage

`endif
