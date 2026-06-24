`ifndef APB_COVERAGE_SV
`define APB_COVERAGE_SV

import uvm_pkg::*;
`include "uvm_macros.svh"
`include "apb_seq_item.sv"

class apb_coverage extends uvm_subscriber #(apb_seq_item);

    `uvm_component_utils(apb_coverage)

    apb_transfer_e transfer_type;
    bit [9:0]      addr;
    bit [31:0]     wdata;
    bit [31:0]     rdata;
    bit            slverr;

    covergroup apb_cg;

        transfer_cp: coverpoint transfer_type {
            bins read  = {APB_READ};
            bins write = {APB_WRITE};
        }

        addr_region_cp: coverpoint addr {
            bins low_addr  = {[10'h000:10'h0FC]};
            bins mid_addr1 = {[10'h100:10'h1FC]};
            bins mid_addr2 = {[10'h200:10'h2FC]};
            bins high_addr = {[10'h300:10'h3FC]};
        }

        addr_align_cp: coverpoint addr[1:0] {
            bins aligned = {2'b00};
        }

        wdata_cp: coverpoint wdata {
            bins low_data  = {[32'h0000_0000:32'h3FFF_FFFF]};
            bins mid_data1 = {[32'h4000_0000:32'h7FFF_FFFF]};
            bins mid_data2 = {[32'h8000_0000:32'hBFFF_FFFF]};
            bins high_data = {[32'hC000_0000:32'hFFFF_FFFF]};
        }

        slverr_cp: coverpoint slverr {
            bins no_error = {1'b0};
        }

        transfer_addr_cross: cross transfer_cp, addr_region_cp;

    endgroup

    function new(string name = "apb_coverage", uvm_component parent = null);
        super.new(name, parent);
        apb_cg = new();
    endfunction

    function void write(apb_seq_item t);

        transfer_type = t.transfer_type;
        addr          = t.addr;
        wdata         = t.wdata;
        rdata         = t.rdata;
        slverr        = t.slverr;

        apb_cg.sample();

        `uvm_info("COV", $sformatf("Sampled coverage: type=%s addr=0x%0h wdata=0x%08h rdata=0x%08h",
                                   transfer_type.name(), addr, wdata, rdata), UVM_LOW)

    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);

        `uvm_info("COV", $sformatf("APB functional coverage = %0.2f%%",
                                   apb_cg.get_coverage()), UVM_NONE)
    endfunction

endclass

`endif