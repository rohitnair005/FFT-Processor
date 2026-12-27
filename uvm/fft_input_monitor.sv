`ifndef FFT_INPUT_MONITOR_SV
`define FFT_INPUT_MONITOR_SV

`include "uvm_macros.svh"

class fft_input_monitor extends uvm_monitor;

    `uvm_component_utils(fft_input_monitor)

    typedef fft_transaction #(DATA_WIDTH, OUTPUT_WIDTH) transaction_t;

    virtual fft_if #(DATA_WIDTH, OUTPUT_WIDTH) vif;

    transaction_t fft_i_mtr_tx;

    uvm_analysis_port #(transaction_t) ap;

    function new(string name = "fft_input_monitor", uvm_component parent = null);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db #(virtual fft_if #(DATA_WIDTH, OUTPUT_WIDTH))::get(this, "", "vif", vif))
            `uvm_fatal("MON_NO_VIF", "Could not retrieve virtual interface")

    endfunction

    task run_phase(uvm_phase phase);

        forever begin

            @(posedge vif.clk);

            if (vif.reset_n && vif.valid_in && vif.ready_in) begin

                fft_i_mtr_tx = transaction_t::type_id::create("fft_i_mtr_tx");

                fft_i_mtr_tx.frame_start = vif.frame_start;
                fft_i_mtr_tx.data_in_real = vif.data_in_real;
                fft_i_mtr_tx.data_in_imag = vif.data_in_imag;

                ap.write(fft_i_mtr_tx);

                `uvm_info("FFT_INPUT_MON",
                    $sformatf("Input captured: frame_start=%0b real=%0d imag=%0d",
                    fft_i_mtr_tx.frame_start,
                    fft_i_mtr_tx.data_in_real,
                    fft_i_mtr_tx.data_in_imag),
                    UVM_MEDIUM)

            end

        end

    endtask

endclass

`endif