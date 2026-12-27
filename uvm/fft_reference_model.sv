`ifndef FFT_REFERENCE_MODEL_SV
`define FFT_REFERENCE_MODEL_SV

class fft_reference_model #(
    parameter int FFT_SIZE     = fft_params_pkg::FFT_SIZE,
    parameter int DATA_WIDTH   = fft_params_pkg::DATA_WIDTH,
    parameter int OUTPUT_WIDTH = fft_params_pkg::OUTPUT_WIDTH
);

    localparam int INDEX_WIDTH = $clog2(FFT_SIZE);

    localparam real PI = 3.14159265358979323846;

    logic signed [DATA_WIDTH-1:0] input_real [FFT_SIZE-1:0];
    logic signed [DATA_WIDTH-1:0] input_imag [FFT_SIZE-1:0];

    logic signed [OUTPUT_WIDTH-1:0] expected_real [FFT_SIZE-1:0];
    logic signed [OUTPUT_WIDTH-1:0] expected_imag [FFT_SIZE-1:0];

    function new();

        if (FFT_SIZE < 2 || ((FFT_SIZE & (FFT_SIZE-1)) != 0))
            $fatal(1, "FFT_SIZE must be a power of two and at least 2");

    endfunction

    // Calculate the forward DFT

    function void calculate_dft();

        real sum_real;
        real sum_imag;
        real angle;

        for (int k = 0; k < FFT_SIZE; k++) begin

            sum_real = 0.0;
            sum_imag = 0.0;

            for (int n = 0; n < FFT_SIZE; n++) begin

                angle = (2.0 * PI * k * n) / FFT_SIZE;

                sum_real += (input_real[n] * $cos(angle))
                          + (input_imag[n] * $sin(angle));

                sum_imag += (input_imag[n] * $cos(angle))
                          - (input_real[n] * $sin(angle));

            end

            // Round real output

            if (sum_real >= 0.0)
                expected_real[k] = $rtoi(sum_real + 0.5);
            else
                expected_real[k] = $rtoi(sum_real - 0.5);

            // Round imaginary output

            if (sum_imag >= 0.0)
                expected_imag[k] = $rtoi(sum_imag + 0.5);
            else
                expected_imag[k] = $rtoi(sum_imag - 0.5);

        end

    endfunction

    // Reverse the bits of an FFT index

    function automatic int bit_reverse(input int index);

        int reversed = 0;
        int temp_index = index;

        for (int i = 0; i < INDEX_WIDTH; i++) begin

            reversed = (reversed << 1) | (temp_index & 1);

            temp_index = temp_index >> 1;

        end

        return reversed;

    endfunction

    // Return expected output in DIF bit-reversed order

    function void get_expected_output(
        input int output_index,
        output logic signed [OUTPUT_WIDTH-1:0] expected_real_out,
        output logic signed [OUTPUT_WIDTH-1:0] expected_imag_out
    );

        int natural_index;

        if (output_index < 0 || output_index >= FFT_SIZE) begin

            $fatal(1, "Invalid output index: %0d", output_index);

        end
        else begin

            natural_index = bit_reverse(output_index);

            expected_real_out = expected_real[natural_index];
            expected_imag_out = expected_imag[natural_index];

        end

    endfunction

endclass

`endif