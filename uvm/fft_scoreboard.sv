
`ifndef FFT_SCOREBOARD_SV
`define FFT_SCOREBOARD_SV

`include "uvm_macros.svh"

class fft_scoreboard #(
    parameter int FFT_SIZE     = fft_params_pkg::FFT_SIZE,
    parameter int DATA_WIDTH   = fft_params_pkg::DATA_WIDTH,
    parameter int OUTPUT_WIDTH = fft_params_pkg::OUTPUT_WIDTH,
    parameter int TOLERANCE    = fft_params_pkg::TOLERANCE
) extends uvm_scoreboard;

    `uvm_component_param_utils(
        fft_scoreboard #(FFT_SIZE, DATA_WIDTH, OUTPUT_WIDTH, TOLERANCE)
    )

    typedef fft_transaction #(DATA_WIDTH, OUTPUT_WIDTH) transaction_t;

    // ------------------------------------------------
    // VIRTUAL INTERFACE
    // ------------------------------------------------

    virtual fft_if #(DATA_WIDTH, OUTPUT_WIDTH) vif;

    // ------------------------------------------------
    // ANALYSIS FIFOS
    // ------------------------------------------------

    uvm_tlm_analysis_fifo #(transaction_t) input_fifo;
    uvm_tlm_analysis_fifo #(transaction_t) output_fifo;

    // ------------------------------------------------
    // REFERENCE MODEL
    // ------------------------------------------------

    fft_reference_model #(FFT_SIZE, DATA_WIDTH, OUTPUT_WIDTH) fft_ref;

    mailbox #(transaction_t) expected_mb;

    // ------------------------------------------------
    // COUNTERS
    // ------------------------------------------------

    int sample_count;

    int completed_input_frames;
    int completed_output_frames;
    int completed_outputs;
    int total_input_samples;

    // ------------------------------------------------
    // RESET TRACKING
    // ------------------------------------------------

    bit reset_active;
    int reset_count;


    // =================================================
    // CONSTRUCTOR
    // =================================================

    function new(string name = "fft_scoreboard",
                 uvm_component parent = null);

        super.new(name, parent);

        input_fifo = new("input_fifo", this);
        output_fifo = new("output_fifo", this);

        expected_mb = new();

        fft_ref = new();

        sample_count = 0;

        completed_input_frames = 0;
        completed_output_frames = 0;
        completed_outputs = 0;
        total_input_samples = 0;

        reset_active = 1;
        reset_count = 0;

    endfunction


    // =================================================
    // BUILD PHASE
    // =================================================

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        if (!uvm_config_db #(
            virtual fft_if #(DATA_WIDTH, OUTPUT_WIDTH)
        )::get(this, "", "vif", vif))

            `uvm_fatal("SCOREBOARD",
                       "Virtual interface not found")

    endfunction


    // =================================================
    // ABSOLUTE DIFFERENCE
    // =================================================

    function automatic int abs_value(input int value);

        if (value < 0)
            return -value;
        else
            return value;

    endfunction


    // =================================================
    // WAIT FOR REQUIRED OUTPUT COUNT
    // =================================================

    task wait_for_outputs(input int required_outputs);

        wait (completed_outputs >= required_outputs);

    endtask


    // =================================================
    // CLEAR EXPECTED OUTPUT MAILBOX
    // =================================================

    function void clear_expected_outputs();

        transaction_t tx;

        while (expected_mb.try_get(tx)) begin
            // Discard stale expected transaction
        end

    endfunction


    // =================================================
    // FLUSH ANALYSIS FIFOS
    // =================================================

    function void flush_analysis_fifos();

        transaction_t tx;

        // Flush input FIFO
        while (input_fifo.try_get(tx)) begin
            // Discard stale input transaction
        end

        // Flush output FIFO
        while (output_fifo.try_get(tx)) begin
            // Discard stale output transaction
        end

        `uvm_info("FFT_SCOREBOARD",
            "Analysis FIFOs flushed",
            UVM_MEDIUM)

    endfunction


    // =================================================
    // RESET FRAME STATE
    // =================================================

    function void reset_frame_state();

        // Discard incomplete input frame
        sample_count = 0;

        // Clear expected output transactions
        clear_expected_outputs();

        // Clear pending analysis transactions
        flush_analysis_fifos();

        // Clear reference model input buffers
        foreach (fft_ref.input_real[i])
            fft_ref.input_real[i] = 0;

        foreach (fft_ref.input_imag[i])
            fft_ref.input_imag[i] = 0;

        `uvm_info("FFT_SCOREBOARD",
            "Frame state reset successfully",
            UVM_MEDIUM)

    endfunction


    // =================================================
    // RESET MONITOR
    // =================================================

    task monitor_reset();

        forever begin

            // Detect initial reset or subsequent reset
            wait (vif.reset_n === 1'b0);

            reset_active = 1'b1;

            reset_count++;

            reset_frame_state();

            `uvm_info("FFT_SCOREBOARD",
                $sformatf(
                    "Reset detected. Reset count = %0d",
                    reset_count
                ),
                UVM_MEDIUM)

            // Wait for reset release
            wait (vif.reset_n === 1'b1);

            // Wait for twiddle initialization
            wait (vif.init_done === 1'b1);

            // Synchronize to clock
            @(negedge vif.clk);

            reset_active = 1'b0;

            `uvm_info("FFT_SCOREBOARD",
                "Scoreboard resumed after initialization",
                UVM_MEDIUM)

        end

    endtask


    // =================================================
    // INPUT FRAME COLLECTION
    // =================================================

    task collect_input_frames();

        transaction_t tx;

        forever begin

            @(posedge vif.clk);

            if (input_fifo.try_get(tx)) begin

                // Discard transactions during reset/init
                if (reset_active ||
                    vif.reset_n !== 1'b1 ||
                    vif.init_done !== 1'b1) begin

                    continue;

                end

                total_input_samples++;

                // First sample of a frame
                if (sample_count == 0) begin

                    if (!tx.frame_start)
                        `uvm_error("FRAME_ERROR",
                            "Expected frame_start on first sample")

                end

                // Unexpected frame marker
                else begin

                    if (tx.frame_start)
                        `uvm_error("FRAME_ERROR",
                            "Unexpected frame_start inside a frame")

                end

                // Store input samples
                fft_ref.input_real[sample_count] =
                    tx.data_in_real;

                fft_ref.input_imag[sample_count] =
                    tx.data_in_imag;

                sample_count++;

                // Complete input frame
                if (sample_count == FFT_SIZE) begin

                    fft_ref.calculate_dft();

                    completed_input_frames++;

                    // Queue expected outputs
                    for (int i = 0; i < FFT_SIZE; i++) begin

                        transaction_t expected_tx;

                        expected_tx =
                            transaction_t::type_id::create(
                                $sformatf(
                                    "expected_%0d_%0d",
                                    completed_input_frames, i
                                )
                            );

                        fft_ref.get_expected_output(
                            i,
                            expected_tx.data_out_real,
                            expected_tx.data_out_imag
                        );

                        expected_mb.put(expected_tx);

                    end

                    `uvm_info("FFT_SCOREBOARD",
                        $sformatf(
                            "Reference frame %0d calculated",
                            completed_input_frames
                        ),
                        UVM_MEDIUM)

                    sample_count = 0;

                end

            end

        end

    endtask


    // =================================================
    // OUTPUT COLLECTION AND COMPARISON
    // =================================================

    task collect_output_frames();

        transaction_t actual_tx;
        transaction_t expected_tx;

        int real_error;
        int imag_error;

        forever begin

            @(posedge vif.clk);

            if (output_fifo.try_get(actual_tx)) begin

                // Discard transactions during reset/init
                if (reset_active ||
                    vif.reset_n !== 1'b1 ||
                    vif.init_done !== 1'b1) begin

                    continue;

                end

                // Find corresponding expected output
                if (expected_mb.try_get(expected_tx)) begin

                    real_error = abs_value(
                        int'(expected_tx.data_out_real) -
                        int'(actual_tx.data_out_real)
                    );

                    imag_error = abs_value(
                        int'(expected_tx.data_out_imag) -
                        int'(actual_tx.data_out_imag)
                    );

                    if ((real_error > TOLERANCE) ||
                        (imag_error > TOLERANCE)) begin

                        `uvm_error("FFT_MISMATCH",
                            $sformatf(
                                "Output %0d mismatch: Expected=(%0d,%0d), Actual=(%0d,%0d), Error=(%0d,%0d)",
                                completed_outputs,
                                expected_tx.data_out_real,
                                expected_tx.data_out_imag,
                                actual_tx.data_out_real,
                                actual_tx.data_out_imag,
                                real_error,
                                imag_error
                            )
                        )

                    end
                    else begin

                        `uvm_info("FFT_MATCH",
                            $sformatf(
                                "Output %0d matched: Expected=(%0d,%0d), Actual=(%0d,%0d)",
                                completed_outputs,
                                expected_tx.data_out_real,
                                expected_tx.data_out_imag,
                                actual_tx.data_out_real,
                                actual_tx.data_out_imag
                            ),
                            UVM_MEDIUM)

                    end

                    completed_outputs++;

                    if ((completed_outputs % FFT_SIZE) == 0) begin

                        completed_output_frames++;

                        `uvm_info("FFT_SCOREBOARD",
                            $sformatf(
                                "Completed output frame %0d",
                                completed_output_frames
                            ),
                            UVM_MEDIUM)

                    end

                end
                else begin

                    `uvm_warning("FFT_SCOREBOARD",
                        "Output received without expected transaction")

                end

            end

        end

    endtask


    // =================================================
    // RUN PHASE
    // =================================================

    task run_phase(uvm_phase phase);

        fork

            collect_input_frames();

            collect_output_frames();

            monitor_reset();

        join

    endtask


    // =================================================
    // REPORT PHASE
    // =================================================

    function void report_phase(uvm_phase phase);

        super.report_phase(phase);

        $display("\n================================================");
        $display("              FFT SCOREBOARD REPORT");
        $display("================================================");

        $display("Total input samples       : %0d",
                 total_input_samples);

        $display("Completed input frames   : %0d",
                 completed_input_frames);

        $display("Completed output frames  : %0d",
                 completed_output_frames);

        $display("Completed output samples : %0d",
                 completed_outputs);

        $display("Reset count              : %0d",
                 reset_count);

        $display("================================================");

    endfunction

endclass

`endif
