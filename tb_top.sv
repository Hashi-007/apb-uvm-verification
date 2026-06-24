`timescale 1ns/1ps

import uvm_pkg::*;
`include "uvm_macros.svh"

`include "apb_if.sv"
`include "apb_test.sv"

module tb_top;

    logic PCLK;
    logic PRESETn;

    apb_if apb_vif (
        .PCLK    (PCLK),
        .PRESETn (PRESETn)
    );

    apb_slave dut (
        .PCLK    (PCLK),
        .PRESETn (PRESETn),

        .PADDR   (apb_vif.PADDR),
        .PSEL    (apb_vif.PSEL),
        .PENABLE (apb_vif.PENABLE),
        .PWRITE  (apb_vif.PWRITE),
        .PWDATA  (apb_vif.PWDATA),

        .PRDATA  (apb_vif.PRDATA),
        .PREADY  (apb_vif.PREADY),
        .PSLVERR (apb_vif.PSLVERR)
    );

    initial begin
        PCLK = 1'b0;
        forever #5 PCLK = ~PCLK;
    end

    initial begin
        PRESETn = 1'b0;

        apb_vif.PADDR   = '0;
        apb_vif.PSEL    = 1'b0;
        apb_vif.PENABLE = 1'b0;
        apb_vif.PWRITE  = 1'b0;
        apb_vif.PWDATA  = '0;

        #25;
        PRESETn = 1'b1;
    end

    initial begin
        uvm_config_db #(virtual apb_if)::set(null, "*", "vif", apb_vif);
        run_test();
    end

endmodule
