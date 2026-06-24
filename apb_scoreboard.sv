`ifndef APB_SCOREBOARD_SV
`define APB_SCOREBOARD_SV

import uvm_pkg::*;
`include "uvm_macros.svh"
`include "apb_seq_item.sv"

class apb_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(apb_scoreboard)

    uvm_analysis_imp #(apb_seq_item, apb_scoreboard) sb_imp;

    bit [31:0] expected_mem [0:255];

    function new(string name = "apb_scoreboard", uvm_component parent = null);
        super.new(name, parent);
        sb_imp = new("sb_imp", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        foreach (expected_mem[i]) begin
            expected_mem[i] = 32'h0000_0000;
        end
    endfunction

    function void write(apb_seq_item tr);

        int unsigned index;
        index = tr.addr[9:2];

        if (tr.transfer_type == APB_WRITE) begin
            expected_mem[index] = tr.wdata;

            `uvm_info("SB", $sformatf("WRITE stored: addr=0x%0h index=%0d data=0x%08h",
                                      tr.addr, index, tr.wdata), UVM_MEDIUM)
        end else begin
            if (tr.rdata == expected_mem[index]) begin
                `uvm_info("SB", $sformatf("READ PASS: addr=0x%0h index=%0d expected=0x%08h got=0x%08h",
                                          tr.addr, index, expected_mem[index], tr.rdata), UVM_MEDIUM)
            end else begin
                `uvm_error("SB", $sformatf("READ FAIL: addr=0x%0h index=%0d expected=0x%08h got=0x%08h",
                                           tr.addr, index, expected_mem[index], tr.rdata))
            end
        end

    endfunction

endclass

`endif
