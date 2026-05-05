`timescale 1ns/1ps

module fifo_tb;

    parameter WIDTH = 8;
    parameter DEPTH = 4;

    reg clk_i;
    reg rst_i;
    reg write_i;
    reg read_i;
    reg [WIDTH-1:0] wr_data_i;
    wire [WIDTH-1:0] rd_data_o;
    wire buf_full_o;
    wire buf_empty_o;

    fifo #(
        .WIDTH(WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .clk_i(clk_i),
        .rst_i(rst_i),
        .write_i(write_i),
        .read_i(read_i),
        .wr_data_i(wr_data_i),
        .rd_data_o(rd_data_o),
        .buf_full_o(buf_full_o),
        .buf_empty_o(buf_empty_o)
    );

    initial begin
        clk_i = 0;
        forever #5 clk_i = ~clk_i;
    end

    initial begin
        $dumpfile("fifo.vcd");
        $dumpvars(0, fifo_tb);
    end

    initial begin
        rst_i = 1;
        write_i = 0;
        read_i = 0;
        wr_data_i = 0;

        // reset
        @(posedge clk_i);
        @(negedge clk_i);
        rst_i = 0;
        #1;

        // read empty
        read_i = 1;
        #1;
        @(posedge clk_i);
        @(negedge clk_i);
        read_i = 0;

        // write one
        wr_data_i = 8'h11;
        write_i = 1;
        @(posedge clk_i);
        @(negedge clk_i);
        write_i = 0;
        #1;

        // read one
        read_i = 1;
        #1;
        @(posedge clk_i);
        @(negedge clk_i);
        read_i = 0;

        // write+read on empty
        wr_data_i = 8'h22;
        write_i = 1;
        read_i = 1;
        #1;
        @(posedge clk_i);
        @(negedge clk_i);
        write_i = 0;
        read_i = 0;

        // read stored
        read_i = 1;
        #1;
        @(posedge clk_i);
        @(negedge clk_i);
        read_i = 0;

        // fill fifo
        wr_data_i = 8'hA1; write_i = 1; @(posedge clk_i); @(negedge clk_i); write_i = 0;
        wr_data_i = 8'hA2; write_i = 1; @(posedge clk_i); @(negedge clk_i); write_i = 0;
        wr_data_i = 8'hA3; write_i = 1; @(posedge clk_i); @(negedge clk_i); write_i = 0;
        wr_data_i = 8'hA4; write_i = 1; @(posedge clk_i); @(negedge clk_i); write_i = 0;
        #1;

        // write when full
        wr_data_i = 8'hFF;
        write_i = 1;
        @(posedge clk_i);
        @(negedge clk_i);
        write_i = 0;

        #1;

        // read all
        read_i = 1;
        repeat(4) begin
            #1;
            @(posedge clk_i);
            @(negedge clk_i);
        end
        read_i = 0;
        #1;

        // simultaneous read/write
        wr_data_i = 8'h55; write_i = 1; @(posedge clk_i); @(negedge clk_i); write_i = 0;
        wr_data_i = 8'h66; write_i = 1; @(posedge clk_i); @(negedge clk_i); write_i = 0;

        wr_data_i = 8'h77;
        write_i = 1;
        read_i = 1;
        #1;
        @(posedge clk_i);
        @(negedge clk_i);
        write_i = 0;
        read_i = 0;

        // read remaining
        read_i = 1; #1; @(posedge clk_i); @(negedge clk_i);
        read_i = 1; #1; @(posedge clk_i); @(negedge clk_i);
        read_i = 0;
        #1;

        $finish;
    end

endmodule