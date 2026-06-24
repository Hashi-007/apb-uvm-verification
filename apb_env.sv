`ifndef APB_ENV_SV
`define APB_ENV_SV

import uvm_pkg::*;
`include "uvm_macros.svh"

`include "apb_agent.sv"
`include "apb_scoreboard.sv"
`include "apb_coverage.sv"

class apb_env extends uvm_env;

    `uvm_component_utils(apb_env)

    apb_agent      agent;
    apb_scoreboard scoreboard;
    apb_coverage   coverage;

    function new(string name = "apb_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        agent      = apb_agent::type_id::create("agent", this);
        scoreboard = apb_scoreboard::type_id::create("scoreboard", this);
        coverage   = apb_coverage::type_id::create("coverage", this);

        `uvm_info("ENV", "APB environment build_phase completed", UVM_MEDIUM)
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);

        agent.monitor.mon_ap.connect(scoreboard.sb_imp);
        agent.monitor.mon_ap.connect(coverage.analysis_export);

        `uvm_info("ENV", "APB environment connect_phase completed", UVM_MEDIUM)
    endfunction

endclass

`endif
