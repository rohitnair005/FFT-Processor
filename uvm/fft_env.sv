
`ifndef FFT_ENV_SV
`define FFT_ENV_SV

`include "uvm_macros.svh"

class fft_env extends uvm_env;

    `uvm_component_utils(fft_env)

    // Agents
    fft_input_agent fft_i_agt;
    fft_output_agent fft_o_agt;

    // Scoreboard
    fft_scoreboard #(FFT_SIZE, DATA_WIDTH, OUTPUT_WIDTH, TOLERANCE) fft_scbd;

    // Drivers
    fft_ready_driver fft_rdy_drvr;
    fft_reset_driver fft_rst_drvr;

    // Monitors
    fft_protocol_monitor #(DATA_WIDTH, OUTPUT_WIDTH) fft_p_mtr;

    // Functional coverage
    fft_coverage #(FFT_SIZE, DATA_WIDTH, OUTPUT_WIDTH) fft_cov;


    // ------------------------------------------------
    // CONSTRUCTOR
    // ------------------------------------------------

    function new(string name = "fft_env",
                 uvm_component parent = null);

        super.new(name, parent);

    endfunction


    // ------------------------------------------------
    // BUILD PHASE
    // ------------------------------------------------

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        // Input agent
        fft_i_agt = fft_input_agent::type_id::create(
            "fft_input_agent", this
        );

        // Output agent
        fft_o_agt = fft_output_agent::type_id::create(
            "fft_output_agent", this
        );

        // Scoreboard
        fft_scbd = fft_scoreboard #(FFT_SIZE, DATA_WIDTH, OUTPUT_WIDTH, TOLERANCE)::type_id::create(
            "fft_scoreboard", this
        );

        // Ready driver
        fft_rdy_drvr = fft_ready_driver::type_id::create(
            "fft_ready_driver", this
        );

        // Reset and initialization driver
        fft_rst_drvr = fft_reset_driver::type_id::create(
            "fft_reset_driver", this
        );

        // Protocol monitor
        fft_p_mtr = fft_protocol_monitor #(DATA_WIDTH, OUTPUT_WIDTH)::type_id::create(
            "fft_protocol_monitor", this
        );

        // Coverage
        fft_cov = fft_coverage #(FFT_SIZE, DATA_WIDTH, OUTPUT_WIDTH)::type_id::create(
            "fft_coverage", this
        );

        // Agent configurations
        fft_i_agt.is_active = UVM_ACTIVE;
        fft_o_agt.is_active = UVM_PASSIVE;

    endfunction


    // ------------------------------------------------
    // CONNECT PHASE
    // ------------------------------------------------

    function void connect_phase(uvm_phase phase);

        super.connect_phase(phase);

        // Input monitor -> Scoreboard
        fft_i_agt.fft_i_mtr.ap.connect(
            fft_scbd.input_fifo.analysis_export
        );

        // Output monitor -> Scoreboard
        fft_o_agt.fft_o_mtr.ap.connect(
            fft_scbd.output_fifo.analysis_export
        );

        // Input monitor -> Coverage
        fft_i_agt.fft_i_mtr.ap.connect(
            fft_cov.analysis_export
        );

        // Output monitor -> Coverage
        fft_o_agt.fft_o_mtr.ap.connect(
            fft_cov.output_export
        );

        // Protocol monitor -> Coverage
        fft_p_mtr.ap.connect(
            fft_cov.protocol_export
        );

    endfunction

endclass

`endif
