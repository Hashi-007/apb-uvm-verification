`ifndef APB_MONITOR_SV
`define APB_MONITOR_SV

import uvm_pkg::*;
`include "uvm_macros.svh"
`include "apb_seq_item.sv"
`include "apb_if.sv"

class apb_monitor extends uvm_monitor;

    `uvm_component_utils(apb_monitor)

    virtual apb_if vif;
    uvm_analysis_port #(apb_seq_item) mon_ap;

    function new(string name = "apb_monitor", uvm_component parent = null);
        super.new(name, parent);
        mon_ap = new("mon_ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db #(virtual apb_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("MON", "Could not get virtual interface")
        end
    endfunction

    task run_phase(uvm_phase phase);

        apb_seq_item tr;

        wait (vif.PRESETn == 1'b1);

        forever begin
            @(posedge vif.PCLK);

            if (vif.PSEL && vif.PENABLE && vif.PREADY) begin
                tr = apb_seq_item::type_id::create("tr", this);

                tr.addr          = vif.PADDR;
                tr.transfer_type = vif.PWRITE ? APB_WRITE : APB_READ;
                tr.wdata         = vif.PWDATA;
                tr.rdata         = vif.PRDATA;
                tr.slverr        = vif.PSLVERR;

                `uvm_info("MON", $sformatf("Observed transaction: %s", tr.convert2string()), UVM_MEDIUM)

                mon_ap.write(tr);
            end
        end

    endtask

endclass

`endif
