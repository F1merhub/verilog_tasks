module fp32_addsub (
    input         clk_i,
    input         rst_i,
    input         is_add_i,
    input  [31:0] a_i,
    input  [31:0] b_i,
    output reg [31:0] result_o,
    output reg        nv_o
);

    function [32:0] fp32_addsub_comb;
        input        is_add;
        input [31:0] a;
        input [31:0] b;

        // разбиение чисел на (s)знак, (e)экспоненту и (f)fraction
        reg        sa;
        reg        sb;
        reg        sb_eff;  // для смены знака b, если будет sub
        reg [7:0]  ea;
        reg [7:0]  eb;
        reg [22:0] fa;
        reg [22:0] fb;

        reg a_is_nan;
        reg b_is_nan;
        reg a_is_inf;
        reg b_is_inf;
        reg a_is_zero;
        reg b_is_zero;

        reg [7:0]  ea_eff;
        reg [7:0]  eb_eff;
        reg [23:0] ma;          // для получения мантисы из fraction
        reg [23:0] mb;          //

        reg [7:0]  exp_more;
        reg [7:0]  exp_less;
        reg [23:0] mant_more;
        reg [23:0] mant_less;
        reg        sign_more;
        reg        sign_less;

        // промежуточные переменные
        reg [23:0] mant_less_shifted;
        reg [24:0] mant_add;
        reg [24:0] mant_sub;
        reg [24:0] mant_res;

        reg [7:0]  exp_res;
        reg        sign_res;

        reg [31:0] result;
        reg        nv;

        integer shift;
        integer i;

        begin
            sa = a[31];
            sb = b[31];
            sb_eff = sb ^ (~is_add);   

            ea = a[30:23];
            eb = b[30:23];
            fa = a[22:0];
            fb = b[22:0];

/////////////////////////////////////////////////////////////////////////////// qnan inf и zero
            a_is_nan  = (ea == 8'hff) && (fa != 0);
            b_is_nan  = (eb == 8'hff) && (fb != 0);

            a_is_inf  = (ea == 8'hff) && (fa == 0);
            b_is_inf  = (eb == 8'hff) && (fb == 0);

            a_is_zero = (ea == 0) && (fa == 0);
            b_is_zero = (eb == 0) && (fb == 0);

            result = 32'd0;
            nv = 1'b0;

            // если хотя бы один nan, то nan
            if (a_is_nan || b_is_nan) begin
                result = 32'h7fc00000;
                nv = 1'b0;
            end

            // сумма, разность inf
            else if (a_is_inf && b_is_inf && (sa != sb_eff)) begin
                result = 32'h7fc00000;
                nv = 1'b1;
            end

            // одно из чисел inf
            else if (a_is_inf) begin
                result = {sa, 8'hff, 23'd0};
                nv = 1'b0;
            end

            else if (b_is_inf) begin
                result = {sb_eff, 8'hff, 23'd0};
                nv = 1'b0;
            end

///////////////////////////////////////////////////////////////////////////////  осталные случаи
            else begin

                ea_eff = (ea == 0) ? 8'd1 : ea;
                eb_eff = (eb == 0) ? 8'd1 : eb;

                // восстанавливаем мантиссу в зависимости от normal или subnormal
                ma = (ea == 0) ? {1'b0, fa} : {1'b1, fa};
                mb = (eb == 0) ? {1'b0, fb} : {1'b1, fb};

                // выбираем большее по модулю число
                if ((ea_eff > eb_eff) || ((ea_eff == eb_eff) && (ma >= mb))) begin
                    exp_more  = ea_eff;
                    exp_less  = eb_eff;
                    mant_more = ma;
                    mant_less = mb;
                    sign_more = sa;
                    sign_less = sb_eff;
                end
                else begin
                    exp_more  = eb_eff;
                    exp_less  = ea_eff;
                    mant_more = mb;
                    mant_less = ma;
                    sign_more = sb_eff;
                    sign_less = sa;
                end

                // выравниваем exp
                shift = exp_more - exp_less;

                if (shift >= 24)
                    mant_less_shifted = 24'd0;
                else
                    mant_less_shifted = mant_less >> shift;

                // ADD
                if (sign_more == sign_less) begin

                    mant_add = {1'b0, mant_more} + {1'b0, mant_less_shifted};
                    exp_res = exp_more;
                    sign_res = sign_more;

                    // нормализация 
                    if (mant_add[24]) begin
                        mant_add = mant_add >> 1;
                        exp_res = exp_res + 1'b1;
                    end

                    // при переполнении просто inf
                    if (exp_res >= 8'hff) begin
                        result = {sign_res, 8'hfe, 23'h7fffff};
                    end

                    // subnormal 
                    else if ((exp_res == 8'd1) && (mant_add[23] == 1'b0)) begin
                        result = {sign_res, 8'd0, mant_add[22:0]};
                    end

                    else begin
                        result = {sign_res, exp_res, mant_add[22:0]};
                    end
                end

                // SUB
                else begin

                    mant_sub = {1'b0, mant_more} - {1'b0, mant_less_shifted};
                    exp_res = exp_more;
                    sign_res = sign_more;

                    if (mant_sub == 0) begin
                        result = 32'd0;
                    end
                    else begin
                        mant_res = mant_sub;

                        // нормализация 
                        for (i = 0; i < 24; i = i + 1) begin
                            if ((mant_res[23] == 1'b0) && (exp_res > 8'd1)) begin
                                mant_res = mant_res << 1;
                                exp_res = exp_res - 1'b1;
                            end
                        end

                        // subnormal 
                        if ((exp_res == 8'd1) && (mant_res[23] == 1'b0))
                            result = {sign_res, 8'd0, mant_res[22:0]};
                        else
                            result = {sign_res, exp_res, mant_res[22:0]};
                    end
                end
            end

            fp32_addsub_comb = {nv, result};
        end
    endfunction

    reg [32:0] comb_res;

    always @(*) begin
        comb_res = fp32_addsub_comb(is_add_i, a_i, b_i);
    end

    always @(posedge clk_i or posedge rst_i) begin
        if (rst_i) begin
            result_o <= 32'd0;
            nv_o <= 1'b0;
        end
        else begin
            result_o <= comb_res[31:0];
            nv_o <= comb_res[32];
        end
    end

endmodule