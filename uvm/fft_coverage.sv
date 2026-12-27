
`ifndef FFT_COVERAGE_SV
`define FFT_COVERAGE_SV

`include "uvm_macros.svh"

`uvm_analysis_imp_decl(_out)
`uvm_analysis_imp_decl(_protocol)

typedef enum int {
    FFT_IMPULSE,
    FFT_DC,
    FFT_SINGLE_TONE,
    FFT_COMPLEX_TONE,
    FFT_ZERO,
    FFT_RANDOM,
    FFT_MULTI_FRAME,
    FFT_BACKPRESSURE,
    FFT_RESET_INIT
} fft_scenario_e;


class fft_coverage #(
    parameter int FFT_SIZE     = fft_params_pkg::FFT_SIZE,
    parameter int DATA_WIDTH   = fft_params_pkg::DATA_WIDTH,
    parameter int OUTPUT_WIDTH = fft_params_pkg::OUTPUT_WIDTH
) extends uvm_subscriber #(
    fft_transaction #(DATA_WIDTH, OUTPUT_WIDTH)
);

    `uvm_component_param_utils(
        fft_coverage #(FFT_SIZE, DATA_WIDTH, OUTPUT_WIDTH)
    )

    typedef fft_transaction #(DATA_WIDTH, OUTPUT_WIDTH) transaction_t;

    uvm_analysis_imp_out #(
        transaction_t,
        fft_coverage #(FFT_SIZE, DATA_WIDTH, OUTPUT_WIDTH)
    ) output_export;

    uvm_analysis_imp_protocol #(
        fft_protocol_transaction,
        fft_coverage #(FFT_SIZE, DATA_WIDTH, OUTPUT_WIDTH)
    ) protocol_export;


    // ------------------------------------------------
    // COVERAGE VARIABLES
    // ------------------------------------------------

    logic signed [DATA_WIDTH-1:0] data_in_real, data_in_imag;

    logic [$clog2(FFT_SIZE)-1:0] sample_position;
    bit frame_start;

    logic signed [OUTPUT_WIDTH-1:0] data_out_real, data_out_imag;

    bit valid_in, ready_in;
    bit valid_out, ready_out;

    bit input_handshake;
    bit output_handshake;
    bit input_stall;
    bit output_stall;

    fft_scenario_e scenario;


    // ------------------------------------------------
    // INPUT DATA COVERAGE
    // ------------------------------------------------

    covergroup in_data_cg;

        in_data_real_cp : coverpoint data_in_real {
            bins neg  = {[-(2**(DATA_WIDTH-1))+1 : -1]};
            bins zero = {0};
            bins pos  = {[1 : (2**(DATA_WIDTH-1))-2]};
            bins min  = {-(2**(DATA_WIDTH-1))};
            bins max  = {(2**(DATA_WIDTH-1))-1};
        }

        in_data_imag_cp : coverpoint data_in_imag {
            bins neg  = {[-(2**(DATA_WIDTH-1))+1 : -1]};
            bins zero = {0};
            bins pos  = {[1 : (2**(DATA_WIDTH-1))-2]};
            bins min  = {-(2**(DATA_WIDTH-1))};
            bins max  = {(2**(DATA_WIDTH-1))-1};
        }

        in_data_cross_cp : cross in_data_real_cp, in_data_imag_cp;

    endgroup


    // ------------------------------------------------
    // FRAME COVERAGE
    // ------------------------------------------------

    covergroup frame_cg;

        sample_position_cp : coverpoint sample_position {
            bins sample_position[] = {[0:FFT_SIZE-1]};
        }

        frame_start_cp : coverpoint frame_start {
            bins zero = {1'b0};
            bins one  = {1'b1};
        }

        frame_cross_cp : cross sample_position_cp, frame_start_cp;

    endgroup


    // ------------------------------------------------
    // OUTPUT DATA COVERAGE
    // ------------------------------------------------

    covergroup out_data_cg;

        out_data_real_cp : coverpoint data_out_real {
            bins neg  = {[-(2**(OUTPUT_WIDTH-1))+1 : -1]};
            bins zero = {0};
            bins pos  = {[1 : (2**(OUTPUT_WIDTH-1))-2]};
            bins min  = {-(2**(OUTPUT_WIDTH-1))};
            bins max  = {(2**(OUTPUT_WIDTH-1))-1};
        }

        out_data_imag_cp : coverpoint data_out_imag {
            bins neg  = {[-(2**(OUTPUT_WIDTH-1))+1 : -1]};
            bins zero = {0};
            bins pos  = {[1 : (2**(OUTPUT_WIDTH-1))-2]};
            bins min  = {-(2**(OUTPUT_WIDTH-1))};
            bins max  = {(2**(OUTPUT_WIDTH-1))-1};
        }

        out_data_cross_cp : cross out_data_real_cp, out_data_imag_cp;

    endgroup


    // ------------------------------------------------
    // PROTOCOL COVERAGE
    // ------------------------------------------------

    covergroup protocol_cg;

        valid_in_cp : coverpoint valid_in {
            bins low  = {0};
            bins high = {1};
        }

        ready_in_cp : coverpoint ready_in {
            bins low  = {0};
            bins high = {1};
        }

        valid_out_cp : coverpoint valid_out {
            bins low  = {0};
            bins high = {1};
        }

        ready_out_cp : coverpoint ready_out {
            bins low  = {0};
            bins high = {1};
        }

        input_handshake_cp : coverpoint input_handshake {
            bins no_transfer = {0};
            bins transfer    = {1};
        }

        output_handshake_cp : coverpoint output_handshake {
            bins no_transfer = {0};
            bins transfer    = {1};
        }

        input_stall_cp : coverpoint input_stall {
            bins no_stall = {0};
            bins stalled  = {1};
        }

        output_stall_cp : coverpoint output_stall {
            bins no_stall = {0};
            bins stalled  = {1};
        }

    endgroup


    // ------------------------------------------------
    // SCENARIO COVERAGE
    // ------------------------------------------------

    covergroup scenario_cg;

        scenario_cp : coverpoint scenario {

            bins impulse      = {FFT_IMPULSE};
            bins dc           = {FFT_DC};
            bins single_tone  = {FFT_SINGLE_TONE};
            bins complex_tone = {FFT_COMPLEX_TONE};
            bins zero         = {FFT_ZERO};
            bins random       = {FFT_RANDOM};
            bins multi_frame  = {FFT_MULTI_FRAME};
            bins backpressure = {FFT_BACKPRESSURE};
            bins reset_init   = {FFT_RESET_INIT};

        }

    endgroup


    // ------------------------------------------------
    // CONSTRUCTOR
    // ------------------------------------------------

    function new(string name = "fft_coverage",
                 uvm_component parent = null);

        super.new(name, parent);

        output_export   = new("output_export", this);
        protocol_export = new("protocol_export", this);

        in_data_cg   = new();
        frame_cg     = new();
        out_data_cg  = new();
        protocol_cg  = new();
        scenario_cg   = new();

        sample_position = 0;
        frame_start = 0;

        scenario = FFT_ZERO;

    endfunction


    // ------------------------------------------------
    // INPUT MONITOR CALLBACK
    // ------------------------------------------------

    function void write(transaction_t t);

        data_in_real = t.data_in_real;
        data_in_imag = t.data_in_imag;
        frame_start  = t.frame_start;

        if (t.frame_start)
            sample_position = 0;
        else
            sample_position++;

        in_data_cg.sample();
        frame_cg.sample();

    endfunction


    // ------------------------------------------------
    // OUTPUT MONITOR CALLBACK
    // ------------------------------------------------

    function void write_out(transaction_t t);

        data_out_real = t.data_out_real;
        data_out_imag = t.data_out_imag;

        out_data_cg.sample();

    endfunction


    // ------------------------------------------------
    // PROTOCOL MONITOR CALLBACK
    // ------------------------------------------------

    function void write_protocol(fft_protocol_transaction t);

        valid_in  = t.valid_in;
        ready_in  = t.ready_in;

        valid_out = t.valid_out;
        ready_out = t.ready_out;

        input_handshake  = valid_in && ready_in;
        output_handshake = valid_out && ready_out;

        input_stall  = valid_in && !ready_in;
        output_stall = valid_out && !ready_out;

        protocol_cg.sample();

    endfunction


    // ------------------------------------------------
    // SCENARIO SAMPLING
    // ------------------------------------------------

    function void sample_scenario(fft_scenario_e selected_scenario);

        scenario = selected_scenario;

        scenario_cg.sample();

        `uvm_info("FFT_COVERAGE",
            $sformatf("Scenario sampled: %s",
                scenario.name()),
            UVM_MEDIUM)

    endfunction


    // ------------------------------------------------
    // COVERAGE REPORT
    // ------------------------------------------------

    function void report_phase(uvm_phase phase);

        super.report_phase(phase);

        $display("\n============================================================");
        $display("                FFT FUNCTIONAL COVERAGE");
        $display("============================================================");

        $display("\n[1] INPUT DATA COVERAGE");

        $display(" Overall coverage = %.2f%%", in_data_cg.get_coverage());

        $display(" Input Data Coverage : Real = %.2f%%, Imaginary = %.2f%%",
            in_data_cg.in_data_real_cp.get_inst_coverage(),
            in_data_cg.in_data_imag_cp.get_inst_coverage());

        $display(" Cross coverage = %.2f%%",
            in_data_cg.in_data_cross_cp.get_coverage());


        $display("\n[2] FRAME COVERAGE");

        $display(" Overall coverage = %.2f%%", frame_cg.get_coverage());

        $display(" Sample Position coverage = %.2f%%",
            frame_cg.sample_position_cp.get_coverage());

        $display(" Frame Start coverage = %.2f%%",
            frame_cg.frame_start_cp.get_coverage());

        $display(" Frame Cross coverage = %.2f%%",
            frame_cg.frame_cross_cp.get_coverage());


        $display("\n[3] OUTPUT DATA COVERAGE");

        $display(" Overall coverage = %.2f%%", out_data_cg.get_coverage());

        $display(" Output Data Coverage : Real = %.2f%%, Imaginary = %.2f%%",
            out_data_cg.out_data_real_cp.get_inst_coverage(),
            out_data_cg.out_data_imag_cp.get_inst_coverage());

        $display(" Output Cross coverage = %.2f%%",
            out_data_cg.out_data_cross_cp.get_coverage());


        $display("\n[4] PROTOCOL COVERAGE");

        $display(" Overall coverage = %.2f%%", protocol_cg.get_coverage());

        $display(" Input handshake coverage = %.2f%%",
            protocol_cg.input_handshake_cp.get_inst_coverage());

        $display(" Output handshake coverage = %.2f%%",
            protocol_cg.output_handshake_cp.get_inst_coverage());

        $display(" Input stall coverage = %.2f%%",
            protocol_cg.input_stall_cp.get_inst_coverage());

        $display(" Output stall coverage = %.2f%%",
            protocol_cg.output_stall_cp.get_inst_coverage());


        $display("\n[5] FFT SCENARIO COVERAGE");

        $display(" Overall scenario coverage = %.2f%%",
            scenario_cg.get_coverage());

        $display(" Scenario coverpoint coverage = %.2f%%",
            scenario_cg.scenario_cp.get_inst_coverage());

    endfunction

endclass

`endif
