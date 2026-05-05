module fifo #(
    parameter WIDTH = 8,
    parameter DEPTH = 4
)(
    input                  clk_i,
    input                  rst_i,
    input                  write_i,
    input                  read_i,
    input  [WIDTH-1:0]     wr_data_i,
    output reg [WIDTH-1:0] rd_data_o,
    output                 buf_full_o,
    output                 buf_empty_o
);

    function integer clog2;
        input integer value;
        integer i;
        begin
            value = value - 1;
            for (i = 0; value > 0; i = i + 1)
                value = value >> 1;
            clog2 = i;
        end
    endfunction

    localparam ADDR_W = (DEPTH <= 1) ? 1 : clog2(DEPTH);

    reg [WIDTH-1:0] mem [0:DEPTH-1];
    reg [ADDR_W-1:0] wr_ptr;
    reg [ADDR_W-1:0] rd_ptr;
    reg [ADDR_W:0] count;           // count of elements in buffer

    assign buf_empty_o = (count == 0);
    assign buf_full_o  = (count == DEPTH);

    always @(*) begin               // combinational logic
        if (read_i && !buf_empty_o)
            rd_data_o = mem[rd_ptr];
        else
            rd_data_o = {WIDTH{1'b0}};
    end

    always @(posedge clk_i) begin
        if (rst_i) begin
            wr_ptr <= 0;
            rd_ptr <= 0;
            count <= 0;
        end else begin
            if (write_i && !buf_full_o) begin
                mem[wr_ptr] <= wr_data_i;

                if (wr_ptr == DEPTH - 1)
                    wr_ptr <= 0;
                else
                    wr_ptr <= wr_ptr + 1;
            end

            if (read_i && !buf_empty_o) begin
                if (rd_ptr == DEPTH - 1)
                    rd_ptr <= 0;
                else
                    rd_ptr <= rd_ptr + 1;
            end

            if (write_i && !buf_full_o && !(read_i && !buf_empty_o))
                count <= count + 1;
            else if (read_i && !buf_empty_o && !(write_i && !buf_full_o))
                count <= count - 1;
        end
    end

endmodule