`ifndef APB_SEQ_ITEM_SV
`define APB_SEQ_ITEM_SV

import uvm_pkg::*;
`include "uvm_macros.svh"

typedef enum bit {
    APB_READ  = 1'b0,
    APB_WRITE = 1'b1
} apb_transfer_e;

class apb_seq_item extends uvm_sequence_item;

    rand apb_transfer_e transfer_type;
    rand bit [9:0]      addr;
    rand bit [31:0]     wdata;

    bit [31:0]          rdata;
    bit                 slverr;

    constraint addr_align_c {
        addr[1:0] == 2'b00;
        addr inside {[10'd0:10'd1020]};
    }

    `uvm_object_utils_begin(apb_seq_item)
        `uvm_field_enum(apb_transfer_e, transfer_type, UVM_ALL_ON)
        `uvm_field_int(addr,          UVM_ALL_ON)
        `uvm_field_int(wdata,         UVM_ALL_ON)
        `uvm_field_int(rdata,         UVM_ALL_ON)
        `uvm_field_int(slverr,        UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "apb_seq_item");
        super.new(name);
    endfunction

    function string convert2string();
        return $sformatf("type=%s addr=0x%0h wdata=0x%08h rdata=0x%08h slverr=%0b",
                         transfer_type.name(), addr, wdata, rdata, slverr);
    endfunction

endclass

`endif
