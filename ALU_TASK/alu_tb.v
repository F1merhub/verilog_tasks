`timescale 1ns/1ps

module fp32_addsub_tb;

    reg         clk_i;
    reg         rst_i;
    reg         is_add_i;
    reg  [31:0] a_i;
    reg  [31:0] b_i;
    wire [31:0] result_o;
    wire        nv_o;

    fp32_addsub dut (
        .clk_i    (clk_i),
        .rst_i    (rst_i),
        .is_add_i (is_add_i),
        .a_i      (a_i),
        .b_i      (b_i),
        .result_o (result_o),
        .nv_o     (nv_o)
    );

    initial begin
        clk_i = 1'b0;
        forever #5 clk_i = ~clk_i;
    end

    initial begin
        $dumpfile("fp32_addsub_tb.vcd");
        $dumpvars(0, fp32_addsub_tb);
    end

    task reset;
    begin
        rst_i = 1'b1;
        is_add_i = 1'b0;
        a_i = 32'd0;
        b_i = 32'd0;
        @(negedge clk_i);
        @(negedge clk_i);
        rst_i = 1'b0;
    end
    endtask

    task apply_op;
        input        is_add;
        input [31:0] a;
        input [31:0] b;
    begin
        @(negedge clk_i);
        is_add_i = is_add;
        a_i = a;
        b_i = b;
    end
    endtask

    initial begin
        rst_i = 1'b0;
        is_add_i = 1'b0;
        a_i = 32'd0;
        b_i = 32'd0;

        reset();

//////////////////////////////////////////////////////////////  пример 1 
        apply_op(1'b0, 32'hff7fffff, 32'hff7fffff);
        @(posedge clk_i);
        @(negedge clk_i);

//////////////////////////////////////////////////////////////  пример 2 
        apply_op(1'b1, 32'hd7627b5f, 32'hd5682615);
        @(posedge clk_i);
        @(negedge clk_i);

//////////////////////////////////////////////////////////////  пример 3 
        apply_op(1'b0, 32'h7fc00000, 32'h00000000);
        @(posedge clk_i);
        @(negedge clk_i);

//////////////////////////////////////////////////////////////  пример 4
        apply_op(1'b1, 32'h7f800000, 32'hff800000);
        @(posedge clk_i);
        @(negedge clk_i);

//////////////////////////////////////////////////////////////  1.0 + 2.0
        apply_op(1'b1, 32'h3f800000, 32'h40000000);
        @(posedge clk_i);
        @(negedge clk_i);

//////////////////////////////////////////////////////////////  3.0 - 1.0
        apply_op(1'b0, 32'h40400000, 32'h3f800000);
        @(posedge clk_i);
        @(negedge clk_i);

//////////////////////////////////////////////////////////////  qNaN + число
        apply_op(1'b1, 32'h7fc00000, 32'h3f800000);
        @(posedge clk_i);
        @(negedge clk_i);

//////////////////////////////////////////////////////////////  +Inf - +Inf
        apply_op(1'b0, 32'h7f800000, 32'h7f800000);
        @(posedge clk_i);
        @(negedge clk_i);

//////////////////////////////////////////////////////////////  -Inf - -Inf
        apply_op(1'b0, 32'hff800000, 32'hff800000);
        @(posedge clk_i);
        @(negedge clk_i);

//////////////////////////////////////////////////////////////  +Inf + число
        apply_op(1'b1, 32'h7f800000, 32'h3f800000);
        @(posedge clk_i);
        @(negedge clk_i);

//////////////////////////////////////////////////////////////  число - +Inf
        apply_op(1'b0, 32'h40000000, 32'h7f800000);
        @(posedge clk_i);
        @(negedge clk_i);

//////////////////////////////////////////////////////////////  0 + 0
        apply_op(1'b1, 32'h00000000, 32'h00000000);
        @(posedge clk_i);
        @(negedge clk_i);

//////////////////////////////////////////////////////////////  0 - 0
        apply_op(1'b0, 32'h00000000, 32'h00000000);
        @(posedge clk_i);
        @(negedge clk_i);

//////////////////////////////////////////////////////////////  subnormal + subnormal
        apply_op(1'b1, 32'h00000001, 32'h00000001);
        @(posedge clk_i);
        @(negedge clk_i);

//////////////////////////////////////////////////////////////  числа разных знаков
        apply_op(1'b1, 32'h40a00000, 32'hc0000000);
        @(posedge clk_i);
        @(negedge clk_i);

//////////////////////////////////////////////////////////////  overflow positive
        apply_op(1'b1, 32'h7f7fffff, 32'h7f7fffff);
        @(posedge clk_i);
        @(negedge clk_i);

//////////////////////////////////////////////////////////////  overflow negative 
        apply_op(1'b1, 32'hff7fffff, 32'hff7fffff);
        @(posedge clk_i);
        @(negedge clk_i);

        #20;
        $finish;
    end

endmodule