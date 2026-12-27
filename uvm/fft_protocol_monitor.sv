
`ifndef FFT_PROTOCOL_MONITOR_SV
`define FFT_PROTOCOL_MONITOR_SV

`include "uvm_macros.svh"

class fft_protocol_monitor #(
    parameter int DATA_WIDTH   = fft_params_pkg::DATA_WIDTH,
    parameter int OUTPUT_WIDTH = fft_params_pkg::OUTPUT_WIDTH
) extends uvm_component;

    `uvm_component_param_utils(
        fft_protocol_monitor #(DATA_WIDTH, OUTPUT_WIDTH)
    )

    // Virtual interface
    virtual fft_if #(DATA_WIDTH, OUTPUT_WIDTH) vif;

    // Analysis port
    uvm_analysis_port #(fft_protocol_transaction) ap;


    // Constructor
    function new(string name = "fft_protocol_monitor",
                 uvm_component parent = null);

        super.new(name, parent);

        ap = new("ap", this);

    endfunction


    // Build phase
    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        if (!uvm_config_db #(
            virtual fft_if #(DATA_WIDTH, OUTPUT_WIDTH)
        )::get(this, "", "vif", vif))

            `uvm_fatal("PROTOCOL_MONITOR",
                       "Virtual interface not found")

    endfunction


    // Run phase
    task run_phase(uvm_phase phase);

        fft_protocol_transaction protocol_tx;

        forever begin

            @(posedge vif.clk);

            // Sample only when reset is inactive
            if (vif.reset_n === 1'b1) begin

                protocol_tx =
                    fft_protocol_transaction::type_id::create(
                        "protocol_tx"
                    );

                // Capture protocol signals
                protocol_tx.valid_in  = vif.valid_in;
                protocol_tx.ready_in  = vif.ready_in;

                protocol_tx.valid_out = vif.valid_out;
                protocol_tx.ready_out = vif.ready_out;

                // Publish every active clock cycle
                ap.write(protocol_tx);

            end

        end

    endtask

endclass

`endif
