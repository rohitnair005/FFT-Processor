
`ifndef FFT_TESTS_SV
`define FFT_TESTS_SV

`include "uvm_macros.svh"


// ============================================================
// BASE TEST
// ============================================================

class fft_base_test extends uvm_test;

    `uvm_component_utils(fft_base_test)

    fft_env fft_e;

    function new(string name = "fft_base_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        fft_e = fft_env::type_id::create(
            "fft_e", this
        );

    endfunction

endclass


// ============================================================
// MAIN TEST
// ============================================================

class fft_main_test extends fft_base_test;

    `uvm_component_utils(fft_main_test)

    localparam int FFT_SIZE = fft_params_pkg::FFT_SIZE;

    string test_name;

    int unsigned expected_frames;
    int unsigned expected_outputs;

    int base_outputs;
    int base_input_frames;
    int base_output_frames;

    fft_sequence #(FFT_SIZE, DATA_WIDTH, OUTPUT_WIDTH) random_seq;
    fft_directed_sequence #(FFT_SIZE, DATA_WIDTH, OUTPUT_WIDTH) directed_seq;

    fft_partial_frame_sequence partial_seq;
    fft_directed_sequence #(FFT_SIZE, DATA_WIDTH, OUTPUT_WIDTH) recovery_seq;


    function new(string name = "fft_main_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction


    // ========================================================
    // RUN PHASE
    // ========================================================

    task run_phase(uvm_phase phase);

        phase.raise_objection(this);


        // ----------------------------------------------------
        // TEST SELECTION
        // ----------------------------------------------------

        test_name = "RANDOM";

        void'($value$plusargs("FFT_TEST=%s", test_name));

        `uvm_info("FFT_TEST",
            $sformatf("Selected test: %s", test_name),
            UVM_LOW)


        // ----------------------------------------------------
        // SCENARIO COVERAGE SAMPLING
        // ----------------------------------------------------

        case (test_name)

            "IMPULSE":
                fft_e.fft_cov.sample_scenario(FFT_IMPULSE);

            "DC":
                fft_e.fft_cov.sample_scenario(FFT_DC);

            "SINGLE_TONE":
                fft_e.fft_cov.sample_scenario(FFT_SINGLE_TONE);

            "COMPLEX_TONE":
                fft_e.fft_cov.sample_scenario(FFT_COMPLEX_TONE);

            "ZERO":
                fft_e.fft_cov.sample_scenario(FFT_ZERO);

            "RANDOM":
                fft_e.fft_cov.sample_scenario(FFT_RANDOM);

            "MULTI_FRAME":
                fft_e.fft_cov.sample_scenario(FFT_MULTI_FRAME);

            "BACKPRESSURE":
                fft_e.fft_cov.sample_scenario(FFT_BACKPRESSURE);

            "RESET_INIT":
                fft_e.fft_cov.sample_scenario(FFT_RESET_INIT);

            default:
                `uvm_fatal("FFT_COVERAGE",
                    $sformatf("Unknown scenario: %s", test_name))

        endcase


        // ----------------------------------------------------
        // INITIAL RESET AND INITIALIZATION
        // ----------------------------------------------------

        fft_e.fft_rst_drvr.apply_initial_reset();

        fft_e.fft_rst_drvr.initialize_fft();


        // ----------------------------------------------------
        // SAVE INITIAL SCOREBOARD COUNTERS
        // ----------------------------------------------------

        base_outputs =
            fft_e.fft_scbd.completed_outputs;

        base_input_frames =
            fft_e.fft_scbd.completed_input_frames;

        base_output_frames =
            fft_e.fft_scbd.completed_output_frames;


        expected_frames  = 2;
        expected_outputs = 2 * FFT_SIZE;


        // ----------------------------------------------------
        // TEST CASES
        // ----------------------------------------------------

        case (test_name)


            // ------------------------------------------------
            // RANDOM TEST
            // ------------------------------------------------

            "RANDOM": begin

                random_seq =
                    fft_sequence #(FFT_SIZE, DATA_WIDTH, OUTPUT_WIDTH)::type_id::create(
                        "random_seq"
                    );

                random_seq.start(
                    fft_e.fft_i_agt.fft_sqncr
                );

            end


            // ------------------------------------------------
            // IMPULSE TEST
            // ------------------------------------------------

            "IMPULSE": begin

                directed_seq =
                    fft_directed_sequence #(FFT_SIZE, DATA_WIDTH, OUTPUT_WIDTH)::type_id::create(
                        "directed_seq"
                    );

                directed_seq.test_mode = "IMPULSE";
                directed_seq.num_frames = 2;

                directed_seq.start(
                    fft_e.fft_i_agt.fft_sqncr
                );

            end


            // ------------------------------------------------
            // DC TEST
            // ------------------------------------------------

            "DC": begin

                directed_seq =
                    fft_directed_sequence #(FFT_SIZE, DATA_WIDTH, OUTPUT_WIDTH)::type_id::create(
                        "directed_seq"
                    );

                directed_seq.test_mode = "DC";
                directed_seq.num_frames = 2;

                directed_seq.start(
                    fft_e.fft_i_agt.fft_sqncr
                );

            end


            // ------------------------------------------------
            // SINGLE TONE TEST
            // ------------------------------------------------

            "SINGLE_TONE": begin

                directed_seq =
                    fft_directed_sequence #(FFT_SIZE, DATA_WIDTH, OUTPUT_WIDTH)::type_id::create(
                        "directed_seq"
                    );

                directed_seq.test_mode = "SINGLE_TONE";
                directed_seq.num_frames = 2;

                directed_seq.start(
                    fft_e.fft_i_agt.fft_sqncr
                );

            end


            // ------------------------------------------------
            // COMPLEX TONE TEST
            // ------------------------------------------------

            "COMPLEX_TONE": begin

                directed_seq =
                    fft_directed_sequence #(FFT_SIZE, DATA_WIDTH, OUTPUT_WIDTH)::type_id::create(
                        "directed_seq"
                    );

                directed_seq.test_mode = "COMPLEX_TONE";
                directed_seq.num_frames = 2;

                directed_seq.start(
                    fft_e.fft_i_agt.fft_sqncr
                );

            end


            // ------------------------------------------------
            // ZERO INPUT TEST
            // ------------------------------------------------

            "ZERO": begin

                directed_seq =
                    fft_directed_sequence #(FFT_SIZE, DATA_WIDTH, OUTPUT_WIDTH)::type_id::create(
                        "directed_seq"
                    );

                directed_seq.test_mode = "ZERO";
                directed_seq.num_frames = 2;

                directed_seq.start(
                    fft_e.fft_i_agt.fft_sqncr
                );

            end


            // ------------------------------------------------
            // BACKPRESSURE TEST
            // ------------------------------------------------

            "BACKPRESSURE": begin

                random_seq =
                    fft_sequence #(FFT_SIZE, DATA_WIDTH, OUTPUT_WIDTH)::type_id::create(
                        "random_seq"
                    );

                random_seq.start(
                    fft_e.fft_i_agt.fft_sqncr
                );

            end


            // ------------------------------------------------
            // MULTI-FRAME TEST
            // ------------------------------------------------

            "MULTI_FRAME": begin

                expected_frames  = 4;
                expected_outputs = 4 * FFT_SIZE;

                directed_seq =
                    fft_directed_sequence #(FFT_SIZE, DATA_WIDTH, OUTPUT_WIDTH)::type_id::create(
                        "directed_seq"
                    );

                directed_seq.test_mode = "DC";
                directed_seq.num_frames = 4;

                directed_seq.start(
                    fft_e.fft_i_agt.fft_sqncr
                );

            end


            // ------------------------------------------------
            // RESET RECOVERY TEST
            // ------------------------------------------------

            "RESET_INIT": begin

                `uvm_info("RESET_TEST",
                    "Starting reset recovery test",
                    UVM_LOW)


                // STEP 1: Send three samples of a frame

                partial_seq =
                    fft_partial_frame_sequence::type_id::create(
                        "partial_seq"
                    );

                partial_seq.start(
                    fft_e.fft_i_agt.fft_sqncr
                );


                // STEP 2: Wait for scoreboard to collect all
                // three accepted input samples

                fork

                    begin
                        wait (fft_e.fft_scbd.sample_count == 3);
                    end

                    begin
                        #10000ns;

                        `uvm_fatal("RESET_TIMEOUT",
                            "Scoreboard did not collect three partial samples")

                    end

                join_any

                disable fork;


                `uvm_info("RESET_TEST",
                    "Three partial-frame samples collected",
                    UVM_MEDIUM)


                // STEP 3: Assert reset during incomplete frame

                fft_e.fft_rst_drvr.reset_during_operation();


                `uvm_info("RESET_TEST",
                    "Reset asserted during incomplete frame",
                    UVM_MEDIUM)


                // STEP 4: Release reset and reinitialize

                fft_e.fft_rst_drvr.initialize_fft();


                `uvm_info("RESET_TEST",
                    "FFT reinitialized successfully",
                    UVM_MEDIUM)


                // STEP 5: Send one fresh DC frame

                recovery_seq =
                    fft_directed_sequence #(FFT_SIZE, DATA_WIDTH, OUTPUT_WIDTH)::type_id::create(
                        "recovery_seq"
                    );

                recovery_seq.test_mode = "DC";
                recovery_seq.num_frames = 1;

                recovery_seq.start(
                    fft_e.fft_i_agt.fft_sqncr
                );


                // STEP 6: Expected recovery counts

                expected_frames  = 1;
                expected_outputs = FFT_SIZE;

            end


            // ------------------------------------------------
            // INVALID TEST NAME
            // ------------------------------------------------

            default: begin

                `uvm_fatal("FFT_TEST",
                    $sformatf(
                        "Unknown FFT_TEST: %s",
                        test_name
                    ))

            end

        endcase


        // ----------------------------------------------------
        // WAIT FOR EXPECTED OUTPUTS
        // ----------------------------------------------------

        fork

            begin
                fft_e.fft_scbd.wait_for_outputs(
                    base_outputs + expected_outputs
                );
            end

            begin
                #50000ns;

                `uvm_fatal("FFT_TIMEOUT",
                    "Timed out waiting for FFT outputs")

            end

        join_any

        disable fork;


        // ----------------------------------------------------
        // OUTPUT COUNT VERIFICATION
        // ----------------------------------------------------

        if ((fft_e.fft_scbd.completed_outputs -
             base_outputs) != expected_outputs) begin

            `uvm_error("FFT_TEST",
                $sformatf(
                    "Output count mismatch. Expected=%0d, Actual=%0d",
                    expected_outputs,
                    fft_e.fft_scbd.completed_outputs - base_outputs
                ))

        end
        else begin

            `uvm_info("FFT_TEST",
                "Output count verification PASSED",
                UVM_LOW)

        end


        // ----------------------------------------------------
        // INPUT FRAME COUNT VERIFICATION
        // ----------------------------------------------------

        if ((fft_e.fft_scbd.completed_input_frames -
             base_input_frames) != expected_frames) begin

            `uvm_error("FFT_TEST",
                $sformatf(
                    "Input frame count mismatch. Expected=%0d, Actual=%0d",
                    expected_frames,
                    fft_e.fft_scbd.completed_input_frames -
                    base_input_frames
                ))

        end
        else begin

            `uvm_info("FFT_TEST",
                "Input frame count verification PASSED",
                UVM_LOW)

        end


        // ----------------------------------------------------
        // OUTPUT FRAME COUNT VERIFICATION
        // ----------------------------------------------------

        if ((fft_e.fft_scbd.completed_output_frames -
             base_output_frames) != expected_frames) begin

            `uvm_error("FFT_TEST",
                $sformatf(
                    "Output frame count mismatch. Expected=%0d, Actual=%0d",
                    expected_frames,
                    fft_e.fft_scbd.completed_output_frames -
                    base_output_frames
                ))

        end
        else begin

            `uvm_info("FFT_TEST",
                "Output frame count verification PASSED",
                UVM_LOW)

        end


        // ----------------------------------------------------
        // TEST COMPLETION
        // ----------------------------------------------------

        `uvm_info("FFT_TEST",
            $sformatf("%s test completed", test_name),
            UVM_LOW)

        phase.drop_objection(this);

    endtask

endclass

`endif
