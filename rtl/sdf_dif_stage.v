
module sdf_dif_stage #(
    parameter FFT_SIZE = 16,
    parameter STAGE_INDEX = 0,

    parameter DATA_WIDTH = 16,
    parameter TWIDDLE_WIDTH = 16,

    parameter INDEX_WIDTH =
        (FFT_SIZE <= 2) ? 1 : $clog2(FFT_SIZE)
) (
    input wire clk,
    input wire reset_n,

    input wire frame_start,

    input wire valid_in,
    output wire ready_in,

    input wire ready_out,
    output wire valid_out,

    input wire signed [DATA_WIDTH+STAGE_INDEX-1:0] data_in_real,
    input wire signed [DATA_WIDTH+STAGE_INDEX-1:0] data_in_imag,

    output wire signed [DATA_WIDTH+STAGE_INDEX:0] data_out_real,
    output wire signed [DATA_WIDTH+STAGE_INDEX:0] data_out_imag,

    output wire [INDEX_WIDTH-1:0] twiddle_index,

    input wire signed [TWIDDLE_WIDTH-1:0] twiddle_real,
    input wire signed [TWIDDLE_WIDTH-1:0] twiddle_imag
);

    // ------------------------------------------------
    // Parameters
    // ------------------------------------------------

    localparam STAGE_INPUT_WIDTH =
        DATA_WIDTH + STAGE_INDEX;

    localparam STAGE_OUTPUT_WIDTH =
        STAGE_INPUT_WIDTH + 1;

    localparam DELAY_LEN =
        FFT_SIZE >> (STAGE_INDEX + 1);

    localparam PHASE_WIDTH =
        (2*DELAY_LEN <= 2) ? 1 : $clog2(2*DELAY_LEN);

    localparam FILL_WIDTH =
        (DELAY_LEN <= 1) ? 1 : $clog2(DELAY_LEN+1);

    localparam PRODUCT_WIDTH =
        STAGE_OUTPUT_WIDTH + TWIDDLE_WIDTH + 1;

    localparam FRACTION_BITS = TWIDDLE_WIDTH - 1;

    localparam [PRODUCT_WIDTH:0] ROUND_BIAS =
        (1 << (FRACTION_BITS-1));

    // ------------------------------------------------
    // Internal registers
    // ------------------------------------------------

    reg [PHASE_WIDTH-1:0] sample_counter;
    reg [FILL_WIDTH-1:0] fill_counter;

    reg delay_valid;

    wire [PHASE_WIDTH-1:0] phase_position;
    wire butterfly_phase;

    wire sample_accepted;

    // Delay line
    wire signed [STAGE_OUTPUT_WIDTH-1:0] delay_real;
    wire signed [STAGE_OUTPUT_WIDTH-1:0] delay_imag;

    wire signed [STAGE_OUTPUT_WIDTH-1:0] delay_input_real;
    wire signed [STAGE_OUTPUT_WIDTH-1:0] delay_input_imag;

    // Butterfly inputs: STAGE_INPUT_WIDTH
    wire signed [STAGE_INPUT_WIDTH-1:0] butterfly_a_real;
    wire signed [STAGE_INPUT_WIDTH-1:0] butterfly_a_imag;
    wire signed [STAGE_INPUT_WIDTH-1:0] butterfly_b_real;
    wire signed [STAGE_INPUT_WIDTH-1:0] butterfly_b_imag;

    // Butterfly outputs: STAGE_OUTPUT_WIDTH
    wire signed [STAGE_OUTPUT_WIDTH-1:0] sum_real;
    wire signed [STAGE_OUTPUT_WIDTH-1:0] sum_imag;
    wire signed [STAGE_OUTPUT_WIDTH-1:0] diff_real;
    wire signed [STAGE_OUTPUT_WIDTH-1:0] diff_imag;

    // Complex multiplier
    wire signed [PRODUCT_WIDTH-1:0] product_real;
    wire signed [PRODUCT_WIDTH-1:0] product_imag;

    // Feedback
    wire signed [STAGE_OUTPUT_WIDTH-1:0] feedback_real;
    wire signed [STAGE_OUTPUT_WIDTH-1:0] feedback_imag;

    // Twiddle address intermediate
    wire [INDEX_WIDTH-1:0] position_extended;

    // ------------------------------------------------
    // Handshake
    // ------------------------------------------------

    assign ready_in = ready_out;

    assign sample_accepted = valid_in && ready_in;

    assign phase_position =
        (frame_start && valid_in) ?
        {PHASE_WIDTH{1'b0}} : sample_counter;

    assign butterfly_phase =
        (phase_position >= DELAY_LEN);

    // ------------------------------------------------
    // Phase counter
    // ------------------------------------------------

    always @(posedge clk or negedge reset_n) begin

        if (!reset_n) begin
            sample_counter <= 0;
        end

        else if (sample_accepted) begin

            if (frame_start) begin
                sample_counter <= 1;
            end

            else if (sample_counter == (2*DELAY_LEN)-1) begin
                sample_counter <= 0;
            end

            else begin
                sample_counter <= sample_counter + 1'b1;
            end

        end

    end

    // ------------------------------------------------
    // Initial delay fill tracking
    // ------------------------------------------------

    always @(posedge clk or negedge reset_n) begin

        if (!reset_n) begin
            fill_counter <= 0;
            delay_valid <= 0;
        end

        else if (sample_accepted && !delay_valid) begin

            if (fill_counter == DELAY_LEN-1) begin
                delay_valid <= 1'b1;
            end

            else begin
                fill_counter <= fill_counter + 1'b1;
            end

        end

    end

    // ------------------------------------------------
    // Butterfly input connections
    // ------------------------------------------------

    assign butterfly_a_real =
        delay_real[STAGE_INPUT_WIDTH-1:0];

    assign butterfly_a_imag =
        delay_imag[STAGE_INPUT_WIDTH-1:0];

    assign butterfly_b_real = data_in_real;
    assign butterfly_b_imag = data_in_imag;

    // ------------------------------------------------
    // Butterfly
    // ------------------------------------------------

    butterfly #(
        .DATA_WIDTH(STAGE_INPUT_WIDTH)
    ) butterfly_inst (

        .a_real(butterfly_a_real),
        .a_imag(butterfly_a_imag),

        .b_real(butterfly_b_real),
        .b_imag(butterfly_b_imag),

        .sum_real(sum_real),
        .sum_imag(sum_imag),

        .diff_real(diff_real),
        .diff_imag(diff_imag)

    );

    // ------------------------------------------------
    // Twiddle address generation
    // ------------------------------------------------

    assign position_extended =
        phase_position - DELAY_LEN;

    assign twiddle_index =
        butterfly_phase ?
        (position_extended << STAGE_INDEX) :
        {INDEX_WIDTH{1'b0}};

    // ------------------------------------------------
    // Complex multiplier
    // ------------------------------------------------

    complex_multiplier #(
        .DIFF_WIDTH(STAGE_OUTPUT_WIDTH),
        .TWIDDLE_WIDTH(TWIDDLE_WIDTH),
        .PRODUCT_WIDTH(PRODUCT_WIDTH)
    ) multiplier_inst (

        .data_real(diff_real),
        .data_imag(diff_imag),

        .twiddle_real(twiddle_real),
        .twiddle_imag(twiddle_imag),

        .product_real(product_real),
        .product_imag(product_imag)

    );

    // ------------------------------------------------
    // Fixed-point quantization
    // ------------------------------------------------

    function signed [STAGE_OUTPUT_WIDTH-1:0] quantize;

        input signed [PRODUCT_WIDTH-1:0] value;

        reg signed [PRODUCT_WIDTH:0] extended_value;
        reg [PRODUCT_WIDTH:0] magnitude;
        reg [PRODUCT_WIDTH:0] rounded_magnitude;

        reg [PRODUCT_WIDTH:0] max_positive;
        reg [PRODUCT_WIDTH:0] max_negative;

        begin

            extended_value = {value[PRODUCT_WIDTH-1], value};

            if (extended_value < 0)
                magnitude = -extended_value;
            else
                magnitude = extended_value;

            rounded_magnitude =
                (magnitude + ROUND_BIAS) >> FRACTION_BITS;

            max_positive =
                (1 << (STAGE_OUTPUT_WIDTH-1)) - 1;

            max_negative =
                (1 << (STAGE_OUTPUT_WIDTH-1));

            if (extended_value >= 0) begin

                if (rounded_magnitude > max_positive)
                    quantize =
                        {1'b0, {(STAGE_OUTPUT_WIDTH-1){1'b1}}};

                else
                    quantize =
                        rounded_magnitude[STAGE_OUTPUT_WIDTH-1:0];

            end

            else begin

                if (rounded_magnitude >= max_negative)
                    quantize =
                        {1'b1, {(STAGE_OUTPUT_WIDTH-1){1'b0}}};

                else
                    quantize =
                        -$signed(rounded_magnitude[STAGE_OUTPUT_WIDTH-1:0]);

            end

        end

    endfunction

    assign feedback_real = quantize(product_real);
    assign feedback_imag = quantize(product_imag);

    // ------------------------------------------------
    // Delay line feedback selection
    // ------------------------------------------------

    assign delay_input_real =
        butterfly_phase ?
        feedback_real :
        {{1{data_in_real[STAGE_INPUT_WIDTH-1]}}, data_in_real};

    assign delay_input_imag =
        butterfly_phase ?
        feedback_imag :
        {{1{data_in_imag[STAGE_INPUT_WIDTH-1]}}, data_in_imag};

    delay_line #(
        .SAMPLE_WIDTH(STAGE_OUTPUT_WIDTH),
        .DELAY_LEN(DELAY_LEN)
    ) delay_inst (

        .clk(clk),
        .reset_n(reset_n),
        .enable(sample_accepted),

        .data_in_real(delay_input_real),
        .data_in_imag(delay_input_imag),

        .data_out_real(delay_real),
        .data_out_imag(delay_imag)

    );

    // ------------------------------------------------
    // Output selection
    // ------------------------------------------------

    assign data_out_real =
        butterfly_phase ? sum_real : delay_real;

    assign data_out_imag =
        butterfly_phase ? sum_imag : delay_imag;

    assign valid_out =
        valid_in && (butterfly_phase || delay_valid);

endmodule
