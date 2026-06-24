module apb_slave #(
    parameter ADDR_WIDTH = 10,
    parameter DATA_WIDTH = 32,
    parameter MEM_DEPTH  = 256
) (
    input  logic PCLK,
    input  logic PRESETn,

    input  logic [ADDR_WIDTH-1:0] PADDR,
    input  logic                  PSEL,
    input  logic                  PENABLE,
    input  logic                  PWRITE,
    input  logic [DATA_WIDTH-1:0] PWDATA,

    output logic [DATA_WIDTH-1:0] PRDATA,
    output logic                  PREADY,
    output logic                  PSLVERR
);

    logic [DATA_WIDTH-1:0] mem [0:MEM_DEPTH-1];
    logic [$clog2(MEM_DEPTH)-1:0] addr_index;

    assign addr_index = PADDR[$clog2(MEM_DEPTH)+1:2];

    assign PREADY  = 1'b1;
    assign PSLVERR = 1'b0;

    // Write happens in the APB access phase.
    always_ff @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            foreach (mem[i]) begin
                mem[i] <= '0;
            end
        end else begin
            if (PSEL && PENABLE && PREADY && PWRITE) begin
                mem[addr_index] <= PWDATA;
            end
        end
    end

    // Zero-wait-state APB read data must be visible during the access phase.
    always_comb begin
        if (!PRESETn) begin
            PRDATA = '0;
        end else if (PSEL && !PWRITE) begin
            PRDATA = mem[addr_index];
        end else begin
            PRDATA = '0;
        end
    end

endmodule