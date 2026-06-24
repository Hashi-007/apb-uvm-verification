`ifndef APB_SEQUENCE_SV
`define APB_SEQUENCE_SV

import uvm_pkg::*;
`include "uvm_macros.svh"
`include "apb_seq_item.sv"

class apb_30_test_sequence extends uvm_sequence #(apb_seq_item);

    `uvm_object_utils(apb_30_test_sequence)

    function new(string name = "apb_30_test_sequence");
        super.new(name);
    endfunction

    // ------------------------------------------------------------
    // Helper task: APB WRITE transaction
    // ------------------------------------------------------------
    task send_write(bit [9:0] input_addr, bit [31:0] input_data);

        apb_seq_item tr;

        tr = apb_seq_item::type_id::create("write_tr");

        start_item(tr);

        tr.transfer_type = APB_WRITE;
        tr.addr          = input_addr;
        tr.wdata         = input_data;
        tr.rdata         = 32'h0000_0000;
        tr.slverr        = 1'b0;

        finish_item(tr);

        `uvm_info("SEQ", $sformatf("WRITE sent: addr=0x%0h data=0x%08h",
                                   input_addr, input_data), UVM_MEDIUM)

    endtask


    // ------------------------------------------------------------
    // Helper task: APB READ transaction
    // ------------------------------------------------------------
    task send_read(bit [9:0] input_addr);

        apb_seq_item tr;

        tr = apb_seq_item::type_id::create("read_tr");

        start_item(tr);

        tr.transfer_type = APB_READ;
        tr.addr          = input_addr;
        tr.wdata         = 32'h0000_0000;
        tr.rdata         = 32'h0000_0000;
        tr.slverr        = 1'b0;

        finish_item(tr);

        `uvm_info("SEQ", $sformatf("READ sent: addr=0x%0h",
                                   input_addr), UVM_MEDIUM)

    endtask


    // ------------------------------------------------------------
    // Main sequence body: 30 named APB test cases
    // ------------------------------------------------------------
    task body();

        apb_seq_item rand_wr;
        bit [9:0]    rand_addr;
        bit [31:0]   rand_data;
        int          i;

        // ========================================================
        // TC01: Reset/default memory read
        // ========================================================
        `uvm_info("TC01", "Reset/default memory check: read 0x000 before any write", UVM_LOW)
        send_read(10'h000);


        // ========================================================
        // TC02: Default read from middle address
        // ========================================================
        `uvm_info("TC02", "Default memory check: read unwritten middle address 0x100", UVM_LOW)
        send_read(10'h100);


        // ========================================================
        // TC03: Default read from high address
        // ========================================================
        `uvm_info("TC03", "Default memory check: read unwritten high address 0x3FC", UVM_LOW)
        send_read(10'h3FC);


        // ========================================================
        // TC04: Basic write
        // ========================================================
        `uvm_info("TC04", "Basic write to address 0x040", UVM_LOW)
        send_write(10'h040, 32'h1234_5678);


        // ========================================================
        // TC05: Basic read after write
        // ========================================================
        `uvm_info("TC05", "Basic read after write from address 0x040", UVM_LOW)
        send_read(10'h040);


        // ========================================================
        // TC06: Immediate write-read same address
        // This is the test case that catches stale PRDATA bugs.
        // ========================================================
        `uvm_info("TC06", "Immediate write-read same address to catch stale PRDATA bug", UVM_LOW)
        send_write(10'h080, 32'hA5A5_A5A5);
        send_read (10'h080);


        // ========================================================
        // TC07: Low boundary address 0x000
        // ========================================================
        `uvm_info("TC07", "Low boundary address test at 0x000", UVM_LOW)
        send_write(10'h000, 32'h0000_1111);
        send_read (10'h000);


        // ========================================================
        // TC08: High boundary address 0x3FC
        // Address 0x3FC maps to memory index 255.
        // ========================================================
        `uvm_info("TC08", "High boundary address test at 0x3FC", UVM_LOW)
        send_write(10'h3FC, 32'hFFFF_EEEE);
        send_read (10'h3FC);


        // ========================================================
        // TC09: Low address region
        // ========================================================
        `uvm_info("TC09", "Low address region test: 0x000 - 0x0FC", UVM_LOW)
        send_write(10'h0A0, 32'h1111_AAAA);
        send_read (10'h0A0);


        // ========================================================
        // TC10: Mid address region 1
        // ========================================================
        `uvm_info("TC10", "Mid address region 1 test: 0x100 - 0x1FC", UVM_LOW)
        send_write(10'h140, 32'h2222_BBBB);
        send_read (10'h140);


        // ========================================================
        // TC11: Mid address region 2
        // ========================================================
        `uvm_info("TC11", "Mid address region 2 test: 0x200 - 0x2FC", UVM_LOW)
        send_write(10'h240, 32'h3333_CCCC);
        send_read (10'h240);


        // ========================================================
        // TC12: High address region
        // ========================================================
        `uvm_info("TC12", "High address region test: 0x300 - 0x3FC", UVM_LOW)
        send_write(10'h340, 32'h4444_DDDD);
        send_read (10'h340);


        // ========================================================
        // TC13: Repeated write same address
        // Latest write should overwrite old data.
        // ========================================================
        `uvm_info("TC13", "Repeated write same address test", UVM_LOW)
        send_write(10'h180, 32'hAAAA_0001);
        send_write(10'h180, 32'hBBBB_0002);
        send_read (10'h180);


        // ========================================================
        // TC14: Back-to-back writes
        // ========================================================
        `uvm_info("TC14", "Back-to-back writes to different addresses", UVM_LOW)
        send_write(10'h1A0, 32'hCAFE_0001);
        send_write(10'h1A4, 32'hCAFE_0002);
        send_write(10'h1A8, 32'hCAFE_0003);


        // ========================================================
        // TC15: Read after back-to-back writes
        // ========================================================
        `uvm_info("TC15", "Read back data from back-to-back write addresses", UVM_LOW)
        send_read (10'h1A0);
        send_read (10'h1A4);
        send_read (10'h1A8);


        // ========================================================
        // TC16: Back-to-back reads
        // Consecutive reads should not corrupt PRDATA.
        // ========================================================
        `uvm_info("TC16", "Back-to-back reads test", UVM_LOW)
        send_write(10'h200, 32'hABCD_0001);
        send_write(10'h204, 32'hABCD_0002);
        send_write(10'h208, 32'hABCD_0003);
        send_read (10'h200);
        send_read (10'h204);
        send_read (10'h208);


        // ========================================================
        // TC17: All-zero data pattern
        // ========================================================
        `uvm_info("TC17", "All-zero data pattern test", UVM_LOW)
        send_write(10'h280, 32'h0000_0000);
        send_read (10'h280);


        // ========================================================
        // TC18: All-one data pattern
        // ========================================================
        `uvm_info("TC18", "All-one data pattern test", UVM_LOW)
        send_write(10'h284, 32'hFFFF_FFFF);
        send_read (10'h284);


        // ========================================================
        // TC19: Alternating A5 pattern
        // ========================================================
        `uvm_info("TC19", "Alternating A5 data pattern test", UVM_LOW)
        send_write(10'h288, 32'hA5A5_A5A5);
        send_read (10'h288);


        // ========================================================
        // TC20: Alternating 5A pattern
        // ========================================================
        `uvm_info("TC20", "Alternating 5A data pattern test", UVM_LOW)
        send_write(10'h28C, 32'h5A5A_5A5A);
        send_read (10'h28C);


        // ========================================================
        // TC21: Walking-one data pattern
        // ========================================================
        `uvm_info("TC21", "Walking-one data pattern test", UVM_LOW)

        for (i = 0; i < 4; i++) begin
            send_write(10'h2A0 + (i * 4), (32'h0000_0001 << i));
            send_read (10'h2A0 + (i * 4));
        end


        // ========================================================
        // TC22: Walking-zero data pattern
        // ========================================================
        `uvm_info("TC22", "Walking-zero data pattern test", UVM_LOW)

        for (i = 0; i < 4; i++) begin
            send_write(10'h2B0 + (i * 4), ~(32'h0000_0001 << i));
            send_read (10'h2B0 + (i * 4));
        end


        // ========================================================
        // TC23: Byte-position data patterns
        // ========================================================
        `uvm_info("TC23", "Byte-position data pattern test", UVM_LOW)
        send_write(10'h2C0, 32'h0000_00FF);
        send_read (10'h2C0);

        send_write(10'h2C4, 32'h0000_FF00);
        send_read (10'h2C4);

        send_write(10'h2C8, 32'h00FF_0000);
        send_read (10'h2C8);

        send_write(10'h2CC, 32'hFF00_0000);
        send_read (10'h2CC);


        // ========================================================
        // TC24: Sequential ascending address writes
        // ========================================================
        `uvm_info("TC24", "Sequential ascending address write test", UVM_LOW)
        send_write(10'h300, 32'h3000_0001);
        send_write(10'h304, 32'h3000_0002);
        send_write(10'h308, 32'h3000_0003);
        send_write(10'h30C, 32'h3000_0004);


        // ========================================================
        // TC25: Reverse-order reads
        // ========================================================
        `uvm_info("TC25", "Reverse-order read test", UVM_LOW)
        send_read(10'h30C);
        send_read(10'h308);
        send_read(10'h304);
        send_read(10'h300);


        // ========================================================
        // TC26: Data retention after unrelated writes
        // Data at 0x0E0 should remain unchanged.
        // ========================================================
        `uvm_info("TC26", "Data retention after unrelated writes", UVM_LOW)
        send_write(10'h0E0, 32'hDEAD_BEEF);

        send_write(10'h0E4, 32'h1111_2222);
        send_write(10'h0E8, 32'h3333_4444);
        send_write(10'h0EC, 32'h5555_6666);

        send_read (10'h0E0);


        // ========================================================
        // TC27: Adjacent address non-corruption
        // Writing one address should not corrupt nearby address.
        // ========================================================
        `uvm_info("TC27", "Adjacent address non-corruption test", UVM_LOW)
        send_write(10'h120, 32'hAAAA_BBBB);
        send_write(10'h124, 32'hCCCC_DDDD);

        send_read (10'h120);
        send_read (10'h124);


        // ========================================================
        // TC28: Sparse address access
        // Access far-apart addresses in the memory map.
        // ========================================================
        `uvm_info("TC28", "Sparse address access test", UVM_LOW)
        send_write(10'h010, 32'h1010_1010);
        send_write(10'h1F4, 32'h1F4F_1F4F);
        send_write(10'h2E8, 32'h2E8E_2E8E);
        send_write(10'h3A0, 32'h3A0A_3A0A);

        send_read (10'h010);
        send_read (10'h1F4);
        send_read (10'h2E8);
        send_read (10'h3A0);


        // ========================================================
        // TC29: Rewrite after read
        // Verify that a read does not lock or corrupt the location.
        // ========================================================
        `uvm_info("TC29", "Rewrite after read test", UVM_LOW)
        send_write(10'h220, 32'h1111_0000);
        send_read (10'h220);

        send_write(10'h220, 32'h2222_0000);
        send_read (10'h220);


        // ========================================================
        // TC30: Random stress test
        // Random aligned APB write-read pairs across memory.
        // ========================================================
        `uvm_info("TC30", "Random stress test with 10 random write/read pairs", UVM_LOW)

        repeat (10) begin

            rand_wr = apb_seq_item::type_id::create("rand_wr");

            if (!rand_wr.randomize() with {
                transfer_type == APB_WRITE;
            }) begin
                `uvm_fatal("SEQ", "Random stress write randomization failed")
            end

            rand_addr = rand_wr.addr;
            rand_data = rand_wr.wdata;

            send_write(rand_addr, rand_data);
            send_read (rand_addr);

        end

        `uvm_info("SEQ", "All 30 APB test cases completed", UVM_LOW)

    endtask

endclass


// ----------------------------------------------------------------
// Compatibility wrapper.
// If your apb_test.sv still starts apb_15_test_sequence,
// it will still run the new 30-test-case sequence.
// ----------------------------------------------------------------
class apb_15_test_sequence extends apb_30_test_sequence;

    `uvm_object_utils(apb_15_test_sequence)

    function new(string name = "apb_15_test_sequence");
        super.new(name);
    endfunction

endclass


// ----------------------------------------------------------------
// Compatibility wrapper.
// If your old apb_test.sv starts apb_basic_sequence,
// it will also run the new 30-test-case sequence.
// ----------------------------------------------------------------
class apb_basic_sequence extends apb_30_test_sequence;

    `uvm_object_utils(apb_basic_sequence)

    function new(string name = "apb_basic_sequence");
        super.new(name);
    endfunction

endclass

`endif