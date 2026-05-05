module mem_bank_1r1w #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 8
)(
    input                       clk_i,
    input                       arstn_i,
    input                       wr_en_i,
    input [ADDR_WIDTH-1:0]      waddr_i,
    input [DATA_WIDTH-1:0]      wdata_i,
    input                       rd_en_i,
    input [ADDR_WIDTH-1:0]      raddr_i,
    output [DATA_WIDTH-1:0]     rdata_o
);

    localparam DEPTH = 2**ADDR_WIDTH;
    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];
    reg [DATA_WIDTH-1:0] data_ff;

    always @(posedge clk_i or negedge arstn_i) begin
        if (!arstn_i) begin
            data_ff <= {DATA_WIDTH{1'b0}};
        end else begin
            if (wr_en_i) begin
                mem[waddr_i] <= wdata_i;
            end
            
            if (rd_en_i) begin
                data_ff <= (wr_en_i && (waddr_i == raddr_i)) ? wdata_i 
                                                             : mem[raddr_i];
            end
        end
    end

    assign rdata_o = data_ff;

endmodule