
`ifndef FFT_DRIVER_SV
`define FFT_DRIVER_SV

`include "uvm_macros.svh"

class fft_driver extends uvm_driver #(fft_transaction #(DATA_WIDTH, OUTPUT_WIDTH));

    `uvm_component_utils(fft_driver)

    typedef fft_transaction #(DATA_WIDTH, OUTPUT_WIDTH) transaction_t;

    virtual fft_if #(DATA_WIDTH, OUTPUT_WIDTH) vif;

    transaction_t tx;

    function new(string name = "fft_driver",
                 uvm_component parent = null);

        super.new(name, parent);

    endfunction


    // ------------------------------------------------
    // BUILD PHASE
    // ------------------------------------------------

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        if (!uvm_config_db #(virtual fft_if #(DATA_WIDTH, OUTPUT_WIDTH))::get(
                this, "", "vif", vif))

            `uvm_fatal("GET_FAIL",
                       "Retrieving interface failed")

    endfunction


    // ------------------------------------------------
    // DRIVE IDLE
    // ------------------------------------------------

    task drive_idle();

        vif.valid_in     = 0;
        vif.frame_start  = 0;
        vif.data_in_real = 0;
        vif.data_in_imag = 0;

    endtask


    // ------------------------------------------------
    // RUN PHASE
    // ------------------------------------------------

    task run_phase(uvm_phase phase);

        bit transaction_done;
        bit transaction_aborted;

        drive_idle();

        forever begin

            // Get next transaction
            seq_item_port.get_next_item(tx);

            transaction_done = 0;
            transaction_aborted = 0;

            // Wait for reset release and initialization
            wait (vif.reset_n === 1'b1);
            wait (vif.init_done === 1'b1);

            // Drive transaction at negative edge
            @(negedge vif.clk);

            // Check reset/initialization again before driving
            if ((vif.reset_n !== 1'b1) ||
                (vif.init_done !== 1'b1)) begin

                drive_idle();
                transaction_aborted = 1;

            end
            else begin

                vif.frame_start  = tx.frame_start;
                vif.data_in_real = tx.data_in_real;
                vif.data_in_imag = tx.data_in_imag;
                vif.valid_in     = 1'b1;

            end


            // Wait for handshake or reset interruption
            while (!transaction_done &&
                   !transaction_aborted) begin

                @(posedge vif.clk or negedge vif.reset_n);

                if (vif.reset_n !== 1'b1) begin

                    transaction_aborted = 1;

                    @(negedge vif.clk);

                    drive_idle();

                    `uvm_warning("FFT_DRIVER",
                        "Transaction interrupted by reset")

                end
                else if (vif.ready_in === 1'b1) begin

                    transaction_done = 1;

                    @(negedge vif.clk);

                    drive_idle();

                    `uvm_info("FFT_DRIVER",
                        "Transaction completed successfully",
                        UVM_MEDIUM)

                end

            end


            // Complete the sequence item exactly once
            seq_item_port.item_done();

            if (transaction_aborted) begin

                `uvm_warning("FFT_DRIVER",
                    "Interrupted transaction discarded")

            end

        end

    endtask

endclass

`endif
