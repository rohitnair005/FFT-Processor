
`ifndef FFT_SEQUENCE_SV
`define FFT_SEQUENCE_SV

`include "uvm_macros.svh"


// ============================================================
// RANDOM SEQUENCE
// ============================================================

class fft_sequence #(
    parameter int FFT_SIZE     = fft_params_pkg::FFT_SIZE,
    parameter int DATA_WIDTH   = fft_params_pkg::DATA_WIDTH,
    parameter int OUTPUT_WIDTH = fft_params_pkg::OUTPUT_WIDTH
) extends uvm_sequence #(fft_transaction #(DATA_WIDTH, OUTPUT_WIDTH));

    `uvm_object_param_utils(
        fft_sequence #(FFT_SIZE, DATA_WIDTH, OUTPUT_WIDTH)
    )

    typedef fft_transaction #(DATA_WIDTH, OUTPUT_WIDTH) transaction_t;

    transaction_t tx;

    function new(string name = "fft_sequence");
        super.new(name);
    endfunction

    task body();

        // Two complete frames plus N-1 flush samples
        for (int i = 0; i < (3*FFT_SIZE - 1); i++) begin

            tx = transaction_t::type_id::create(
                $sformatf("random_tx_%0d", i)
            );

            start_item(tx);

            if (!tx.randomize())
                `uvm_fatal("RAND_FAIL",
                    "Random transaction randomization failed")

            tx.frame_start = ((i % FFT_SIZE) == 0);

            finish_item(tx);

        end

    endtask

endclass


// ============================================================
// DIRECTED SEQUENCE
// ============================================================

class fft_directed_sequence #(
    parameter int FFT_SIZE     = fft_params_pkg::FFT_SIZE,
    parameter int DATA_WIDTH   = fft_params_pkg::DATA_WIDTH,
    parameter int OUTPUT_WIDTH = fft_params_pkg::OUTPUT_WIDTH
) extends uvm_sequence #(fft_transaction #(DATA_WIDTH, OUTPUT_WIDTH));

    `uvm_object_param_utils(
        fft_directed_sequence #(FFT_SIZE, DATA_WIDTH, OUTPUT_WIDTH)
    )

    typedef fft_transaction #(DATA_WIDTH, OUTPUT_WIDTH) transaction_t;

    transaction_t tx;

    string test_mode = "IMPULSE";

    int unsigned num_frames = 2;

    localparam int AMPLITUDE = 4096;

    function new(string name = "fft_directed_sequence");
        super.new(name);
    endfunction


    // --------------------------------------------------------
    // Generate real input sample
    // --------------------------------------------------------

    function automatic integer get_real_sample(int n);

        case (test_mode)

            "IMPULSE": begin
                return (n == 0) ? AMPLITUDE : 0;
            end

            "DC": begin
                return AMPLITUDE;
            end

            "SINGLE_TONE": begin

                case (n % 8)
                    0: return  4096;
                    1: return  2896;
                    2: return     0;
                    3: return -2896;
                    4: return -4096;
                    5: return -2896;
                    6: return     0;
                    7: return  2896;
                    default: return 0;
                endcase

            end

            "COMPLEX_TONE": begin

                case (n % 8)
                    0: return  4096;
                    1: return  2896;
                    2: return     0;
                    3: return -2896;
                    4: return -4096;
                    5: return -2896;
                    6: return     0;
                    7: return  2896;
                    default: return 0;
                endcase

            end

            "ZERO": begin
                return 0;
            end

            default: begin
                return 0;
            end

        endcase

    endfunction


    // --------------------------------------------------------
    // Generate imaginary input sample
    // --------------------------------------------------------

    function automatic integer get_imag_sample(int n);

        case (test_mode)

            "COMPLEX_TONE": begin

                case (n % 8)
                    0: return     0;
                    1: return  2896;
                    2: return  4096;
                    3: return  2896;
                    4: return     0;
                    5: return -2896;
                    6: return -4096;
                    7: return -2896;
                    default: return 0;
                endcase

            end

            default: begin
                return 0;
            end

        endcase

    endfunction


    // --------------------------------------------------------
    // Main directed sequence
    // --------------------------------------------------------

    task body();

        int total_samples;
        int sample_index;

        total_samples = (num_frames * FFT_SIZE) + (FFT_SIZE - 1);

        for (int i = 0; i < total_samples; i++) begin

            tx = transaction_t::type_id::create(
                $sformatf("directed_tx_%0d", i)
            );

            start_item(tx);

            sample_index = i % FFT_SIZE;

            tx.frame_start = (sample_index == 0);

            // Complete input frames
            if (i < (num_frames * FFT_SIZE)) begin

                tx.data_in_real = get_real_sample(sample_index);
                tx.data_in_imag = get_imag_sample(sample_index);

            end

            // Flush samples
            else begin

                tx.data_in_real = 0;
                tx.data_in_imag = 0;

            end

            finish_item(tx);

        end

    endtask

endclass


// ============================================================
// PARTIAL FRAME SEQUENCE - RESET RECOVERY
// ============================================================

class fft_partial_frame_sequence extends
    uvm_sequence #(fft_transaction #(DATA_WIDTH, OUTPUT_WIDTH));

    `uvm_object_utils(fft_partial_frame_sequence)

    function new(string name = "fft_partial_frame_sequence");
        super.new(name);
    endfunction

    task body();

        fft_transaction #(DATA_WIDTH, OUTPUT_WIDTH) tx;

        // Send exactly three samples of an FFT frame
        for (int i = 0; i < 3; i++) begin

            tx = fft_transaction #(DATA_WIDTH, OUTPUT_WIDTH)::type_id::create(
                $sformatf("partial_tx_%0d", i)
            );

            start_item(tx);

            if (!tx.randomize() with {
                data_in_real inside {[-4096:4096]};
                data_in_imag inside {[-4096:4096]};
            }) begin

                `uvm_error("PARTIAL_SEQ",
                    "Transaction randomization failed")

            end

            // First sample marks the beginning of the frame
            tx.frame_start = (i == 0);

            finish_item(tx);

        end

        `uvm_info("PARTIAL_SEQ",
            "Three samples sent. FFT frame is incomplete.",
            UVM_MEDIUM)

    endtask

endclass


`endif
