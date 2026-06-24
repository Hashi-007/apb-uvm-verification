`ifndef APB_IF_SV
`define APB_IF_SV

interface apb_if (
    input logic PCLK,
    input logic PRESETn
);

    logic [9:0]  PADDR;
    logic        PSEL;
    logic        PENABLE;
    logic        PWRITE;
    logic [31:0] PWDATA;

    logic [31:0] PRDATA;
    logic        PREADY;
    logic        PSLVERR;

    // ------------------------------------------------------------
    // APB Protocol Assertions
    // ------------------------------------------------------------

    // 1. Setup phase must be followed by access phase
    property p_setup_followed_by_access;
        @(posedge PCLK) disable iff (!PRESETn)
        (PSEL && !PENABLE) |=> (PSEL && PENABLE);
    endproperty

    assert property (p_setup_followed_by_access)
        else $error("APB protocol violation: setup phase was not followed by access phase");


    // 2. PENABLE should only be high when PSEL is also high
    property p_enable_requires_select;
        @(posedge PCLK) disable iff (!PRESETn)
        PENABLE |-> PSEL;
    endproperty

    assert property (p_enable_requires_select)
        else $error("APB protocol violation: PENABLE high while PSEL low");


    // 3. Address must remain stable from setup phase to access phase
    property p_addr_stable_setup_to_access;
        @(posedge PCLK) disable iff (!PRESETn)
        (PSEL && !PENABLE) |=> ($stable(PADDR));
    endproperty

    assert property (p_addr_stable_setup_to_access)
        else $error("APB protocol violation: PADDR changed between setup and access phase");


    // 4. Write data must remain stable from setup to access during writes
    property p_wdata_stable_setup_to_access;
        @(posedge PCLK) disable iff (!PRESETn)
        (PSEL && !PENABLE && PWRITE) |=> ($stable(PWDATA));
    endproperty

    assert property (p_wdata_stable_setup_to_access)
        else $error("APB protocol violation: PWDATA changed between setup and access phase");


    // 5. PWRITE must remain stable from setup to access
    property p_pwrite_stable_setup_to_access;
        @(posedge PCLK) disable iff (!PRESETn)
        (PSEL && !PENABLE) |=> ($stable(PWRITE));
    endproperty

    assert property (p_pwrite_stable_setup_to_access)
        else $error("APB protocol violation: PWRITE changed between setup and access phase");

endinterface

`endif