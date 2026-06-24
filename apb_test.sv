`ifndef APB_TEST_SV
`define APB_TEST_SV

import uvm_pkg::*;
`include "uvm_macros.svh"

`include "apb_env.sv"
`include "apb_sequence.sv"

class apb_test extends uvm_test;

    `uvm_component_utils(apb_test)

    apb_env env;

    function new(string name = "apb_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        env = apb_env::type_id::create("env", this);

        `uvm_info("TEST", "APB test build_phase completed", UVM_MEDIUM)
    endfunction

    task run_phase(uvm_phase phase);

        apb_30_test_sequence seq;

        phase.raise_objection(this);

        `uvm_info("TEST", "APB 30-test-case verification started", UVM_MEDIUM)

        seq = apb_30_test_sequence::type_id::create("seq");

        seq.start(env.agent.sequencer);

        `uvm_info("TEST", "APB 30-test-case verification completed", UVM_MEDIUM)

        phase.drop_objection(this);

    endtask

endclass

`endif