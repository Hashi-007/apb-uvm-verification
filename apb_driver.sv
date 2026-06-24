`ifndef APB_DRIVER_SV
`define APB_DRIVER_SV

import uvm_pkg::*;
`include "uvm_macros.svh"
`include "apb_if.sv"
`include "apb_seq_item.sv"

class apb_driver extends uvm_driver #(apb_seq_item);

    `uvm_component_utils(apb_driver)

    virtual apb_if vif;

    function new(string name = "apb_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db #(virtual apb_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("DRV", "Could not get virtual interface")
        end
    endfunction

    task run_phase(uvm_phase phase);

        drive_idle();

        wait (vif.PRESETn == 1'b1);
        @(posedge vif.PCLK);

        forever begin
            seq_item_port.get_next_item(req);
            drive_transfer(req);
            seq_item_port.item_done();
        end

    endtask

    task drive_idle();
        vif.PADDR   <= '0;
        vif.PSEL    <= 1'b0;
        vif.PENABLE <= 1'b0;
        vif.PWRITE  <= 1'b0;
        vif.PWDATA  <= '0;
    endtask

    task drive_transfer(apb_seq_item tr);

        `uvm_info("DRV", $sformatf("Driving transaction: %s", tr.convert2string()), UVM_MEDIUM)

        @(posedge vif.PCLK);

        vif.PADDR   <= tr.addr;
        vif.PWRITE  <= (tr.transfer_type == APB_WRITE);
        vif.PSEL    <= 1'b1;
        vif.PENABLE <= 1'b0;

        if (tr.transfer_type == APB_WRITE) begin
            vif.PWDATA <= tr.wdata;
        end else begin
            vif.PWDATA <= '0;
        end

        @(posedge vif.PCLK);

        vif.PENABLE <= 1'b1;

        wait (vif.PREADY == 1'b1);

        if (tr.transfer_type == APB_READ) begin
            tr.rdata  = vif.PRDATA;
            tr.slverr = vif.PSLVERR;

            `uvm_info("DRV", $sformatf("Read completed: addr=0x%0h rdata=0x%08h",
                                       tr.addr, tr.rdata), UVM_MEDIUM)
        end

        @(posedge vif.PCLK);
        drive_idle();

    endtask

endclass

`endif
