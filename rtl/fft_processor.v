
module fft_processor #(
    parameter FFT_SIZE = 16,
    parameter DATA_WIDTH = 16,
    parameter TWIDDLE_WIDTH = 16,

    parameter NUM_STAGES = $clog2(FFT_SIZE),

    parameter INDEX_WIDTH =
        (FFT_SIZE <= 2) ? 1 : $clog2(FFT_SIZE),

    parameter ADDR_WIDTH =
        (FFT_SIZE <= 2) ? 1 : $clog2(FFT_SIZE/2),

    parameter GUARD_BITS = 1,
    parameter OUTPUT_WIDTH = DATA_WIDTH + NUM_STAGES + GUARD_BITS
) (
    input wire clk,
    input wire reset_n,

    // Initialization control
    input wire start_init,
    output wire init_busy,
    output wire init_done,

    // FFT input interface
    input wire frame_start,
    input wire valid_in,
    output wire ready_in,

    input wire signed [DATA_WIDTH-1:0] data_in_real,
    input wire signed [DATA_WIDTH-1:0] data_in_imag,

    // FFT output interface
    output wire valid_out,
    input wire ready_out,

    output wire signed [OUTPUT_WIDTH-1:0] data_out_real,
    output wire signed [OUTPUT_WIDTH-1:0] data_out_imag
);

    localparam MAX_WIDTH = OUTPUT_WIDTH;
    localparam INTERNAL_DATA_WIDTH = DATA_WIDTH + GUARD_BITS;

    // ------------------------------------------------
    // Twiddle initialization signals
    // ------------------------------------------------

    wire coeff_request_valid;
    wire [INDEX_WIDTH-1:0] coeff_request_index;

    wire coeff_valid;
    wire signed [TWIDDLE_WIDTH-1:0] coeff_real;
    wire signed [TWIDDLE_WIDTH-1:0] coeff_imag;

    wire mem_write_enable;
    wire [INDEX_WIDTH-1:0] mem_write_addr;

    wire signed [TWIDDLE_WIDTH-1:0] mem_write_real;
    wire signed [TWIDDLE_WIDTH-1:0] mem_write_imag;

    // ------------------------------------------------
    // Twiddle memory signals
    // ------------------------------------------------

    wire [NUM_STAGES*ADDR_WIDTH-1:0] mem_read_addr;

    wire [NUM_STAGES*TWIDDLE_WIDTH-1:0] mem_read_real;
    wire [NUM_STAGES*TWIDDLE_WIDTH-1:0] mem_read_imag;

    // ------------------------------------------------
    // FFT stage interconnection
    // ------------------------------------------------

    wire signed [MAX_WIDTH-1:0] stage_real [0:NUM_STAGES];
    wire signed [MAX_WIDTH-1:0] stage_imag [0:NUM_STAGES];

    wire stage_valid [0:NUM_STAGES];
    wire stage_ready [0:NUM_STAGES];

    wire [INDEX_WIDTH-1:0] stage_twiddle_index
        [0:NUM_STAGES-1];

    // ------------------------------------------------
    // 1. Initialization controller
    // ------------------------------------------------

    twiddle_init_controller #(
        .FFT_SIZE(FFT_SIZE),
        .INDEX_WIDTH(INDEX_WIDTH),
        .CORDIC_LATENCY(21),
        .TWIDDLE_WIDTH(TWIDDLE_WIDTH)
    ) init_controller_inst (
        .clk(clk),
        .reset_n(reset_n),
        .start_init(start_init),

        .coeff_valid_in(coeff_request_valid),
        .coeff_index(coeff_request_index),

        .coeff_valid_out(coeff_valid),
        .coeff_real(coeff_real),
        .coeff_imag(coeff_imag),

        .mem_write_enable(mem_write_enable),
        .mem_write_addr(mem_write_addr),
        .mem_write_real(mem_write_real),
        .mem_write_imag(mem_write_imag),

        .init_busy(init_busy),
        .init_done(init_done)
    );

    // ------------------------------------------------
    // 2. Twiddle coefficient generator
    // ------------------------------------------------

    twiddle_coefficient_gen #(
        .FFT_SIZE(FFT_SIZE),
        .INDEX_WIDTH(INDEX_WIDTH),
        .DATA_WIDTH(24),
        .ANGLE_WIDTH(24),
        .TWIDDLE_WIDTH(TWIDDLE_WIDTH),
        .ITERATIONS(20)
    ) twiddle_generator_inst (
        .clk(clk),
        .reset_n(reset_n),

        .valid_in(coeff_request_valid),
        .twiddle_index(coeff_request_index),

        .valid_out(coeff_valid),

        .coeff_real(coeff_real),
        .coeff_imag(coeff_imag)
    );

    // ------------------------------------------------
    // 3. Twiddle coefficient memory
    // ------------------------------------------------

    twiddle_coeff_mem #(
        .FFT_SIZE(FFT_SIZE),
        .TWIDDLE_WIDTH(TWIDDLE_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .NUM_READ_PORTS(NUM_STAGES)
    ) twiddle_memory_inst (
        .clk(clk),
        .reset_n(reset_n),

        .write_enable(mem_write_enable),
        .write_addr(mem_write_addr[ADDR_WIDTH-1:0]),
        .write_real(mem_write_real),
        .write_imag(mem_write_imag),

        .read_addr(mem_read_addr),
        .read_real(mem_read_real),
        .read_imag(mem_read_imag)
    );

    // ------------------------------------------------
    // 4. FFT input connection
    // ------------------------------------------------

    assign stage_real[0] =
        {{(MAX_WIDTH-DATA_WIDTH){data_in_real[DATA_WIDTH-1]}},
          data_in_real};

    assign stage_imag[0] =
        {{(MAX_WIDTH-DATA_WIDTH){data_in_imag[DATA_WIDTH-1]}},
          data_in_imag};

    assign stage_valid[0] = valid_in && init_done;

    assign ready_in = init_done && stage_ready[0];

    // Final stage connects directly to the output handshake.
    assign stage_ready[NUM_STAGES] = ready_out;

    assign valid_out = stage_valid[NUM_STAGES];

    assign data_out_real =
        stage_real[NUM_STAGES][OUTPUT_WIDTH-1:0];

    assign data_out_imag =
        stage_imag[NUM_STAGES][OUTPUT_WIDTH-1:0];

    // ------------------------------------------------
    // 5. Generate all SDF stages
    // ------------------------------------------------

    genvar s;

    generate
        for (s = 0; s < NUM_STAGES; s = s + 1) begin : FFT_STAGES

            localparam STAGE_INPUT_WIDTH =
                INTERNAL_DATA_WIDTH + s;

            localparam STAGE_OUTPUT_WIDTH =
                INTERNAL_DATA_WIDTH + s + 1;

            wire signed [STAGE_OUTPUT_WIDTH-1:0]
                stage_output_real;

            wire signed [STAGE_OUTPUT_WIDTH-1:0]
                stage_output_imag;

            wire signed [TWIDDLE_WIDTH-1:0]
                stage_twiddle_real;

            wire signed [TWIDDLE_WIDTH-1:0]
                stage_twiddle_imag;

            // Each stage gets its own coefficient read port.
            assign mem_read_addr[
                s*ADDR_WIDTH +: ADDR_WIDTH
            ] = stage_twiddle_index[s][ADDR_WIDTH-1:0];

            assign stage_twiddle_real =
                mem_read_real[
                    s*TWIDDLE_WIDTH +: TWIDDLE_WIDTH
                ];

            assign stage_twiddle_imag =
                mem_read_imag[
                    s*TWIDDLE_WIDTH +: TWIDDLE_WIDTH
                ];

            // Extend stage output to the common interconnect width.
            assign stage_real[s+1] =
                {{(MAX_WIDTH-STAGE_OUTPUT_WIDTH)
                    {stage_output_real[STAGE_OUTPUT_WIDTH-1]}},
                    stage_output_real};

            assign stage_imag[s+1] =
                {{(MAX_WIDTH-STAGE_OUTPUT_WIDTH)
                    {stage_output_imag[STAGE_OUTPUT_WIDTH-1]}},
                    stage_output_imag};

            sdf_dif_stage #(
                .FFT_SIZE(FFT_SIZE),
                .STAGE_INDEX(s),
                .DATA_WIDTH(INTERNAL_DATA_WIDTH),
                .TWIDDLE_WIDTH(TWIDDLE_WIDTH),
                .INDEX_WIDTH(INDEX_WIDTH)
            ) stage_inst (
                .clk(clk),
                .reset_n(reset_n),

                // Only stage 0 receives the external frame marker.
                .frame_start((s == 0) ? frame_start : 1'b0),

                .valid_in(stage_valid[s]),
                .ready_in(stage_ready[s]),

                .ready_out(stage_ready[s+1]),
                .valid_out(stage_valid[s+1]),

                .data_in_real(
                    stage_real[s][STAGE_INPUT_WIDTH-1:0]
                ),

                .data_in_imag(
                    stage_imag[s][STAGE_INPUT_WIDTH-1:0]
                ),

                .data_out_real(stage_output_real),
                .data_out_imag(stage_output_imag),

                .twiddle_index(stage_twiddle_index[s]),

                .twiddle_real(stage_twiddle_real),
                .twiddle_imag(stage_twiddle_imag)
            );

        end
    endgenerate

endmodule
