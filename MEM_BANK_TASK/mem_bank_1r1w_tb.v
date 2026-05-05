`timescale 1ns/1ps

module mem_bank_1r1w_tb;

    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 4;

    reg                     clk_i;
    reg                     arstn_i;
    reg                     wr_en_i;
    reg  [ADDR_WIDTH-1:0]   waddr_i;
    reg  [DATA_WIDTH-1:0]   wdata_i;
    reg                     rd_en_i;
    reg  [ADDR_WIDTH-1:0]   raddr_i;
    wire [DATA_WIDTH-1:0]   rdata_o;

    mem_bank_1r1w #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) mem_bank_1r1w_inst (
        .clk_i   (clk_i),
        .arstn_i (arstn_i),
        .wr_en_i (wr_en_i),
        .waddr_i (waddr_i),
        .wdata_i (wdata_i),
        .rd_en_i (rd_en_i),
        .raddr_i (raddr_i),
        .rdata_o (rdata_o)
    );

    initial begin
        clk_i = 1'b0;
        forever #5 clk_i = ~clk_i;
    end

    initial begin
        $dumpfile("mem_bank_1r1w_tb.vcd");
        $dumpvars(0, mem_bank_1r1w_tb);
    end

    task reset;
    begin
        arstn_i = 1'b1;
        #2;
        arstn_i = 1'b0;
        #7;
        arstn_i = 1'b1;
    end
    endtask

    task write;
        input [ADDR_WIDTH-1:0] addr;
        input [DATA_WIDTH-1:0] data;
    begin
        @(negedge clk_i);
        wr_en_i = 1'b1;
        waddr_i = addr;
        wdata_i = data;
    end
    endtask

    task read;
        input [ADDR_WIDTH-1:0] addr;
    begin
        @(negedge clk_i);
        rd_en_i = 1'b1;
        raddr_i = addr;
    end
    endtask

    initial begin
        arstn_i = 1'b1;
        wr_en_i = 1'b0;
        waddr_i = 0;
        wdata_i = 0;
        rd_en_i = 1'b0;
        raddr_i = 0;

        reset();

//////////////////////////////////////////////////////////////////  Запись и чтение по очереди по одному адресу + сброс
        write(4'd3, 8'hA5);
        @(negedge clk_i);
        wr_en_i = 1'b0;

        read(4'd3);
        @(negedge clk_i);
        rd_en_i = 1'b0;

        reset();
///////////////////////////////////////////////////////////////////  Запись и чтение в разные адреса + сброс
        write(4'd5, 8'h55);
        @(negedge clk_i);
        wr_en_i = 1'b0;

        @(negedge clk_i);
        wr_en_i = 1'b1;
        waddr_i = 4'd6;
        wdata_i = 8'hCC;
        rd_en_i = 1'b1;
        raddr_i = 4'd5;

        @(negedge clk_i);
        wr_en_i = 1'b0;
        rd_en_i = 1'b0;

        reset();
///////////////////////////////////////////////////////////////////   Одновременные запись и чтение по одному адресу + сброс
        @(negedge clk_i);
        wr_en_i = 1'b1;
        waddr_i = 4'd7;
        wdata_i = 8'h3C;
        rd_en_i = 1'b1;
        raddr_i = 4'd7;

        @(negedge clk_i);
        wr_en_i = 1'b0;
        rd_en_i = 1'b0;

        reset();

        #20;
        $finish;
    end

endmodule