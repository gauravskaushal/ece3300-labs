`timescale 1ns / 1ps

module fa_cell(
    input  a, b, cin,
    output s, cout
    );
    assign s    = a ^ b ^ cin;
    assign cout = (a & b) | (a & cin) | (b & cin);
endmodule

module adder_subtractor(
    input  [3:0] x, y,
    input        add_n,
    output [3:0] s,
    output       c_out, overflow
    );
    wire [3:0] yy = y ^ {4{add_n}};
    wire [4:0] c;
    assign c[0] = add_n;

    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : stage
            fa_cell FA (.a(x[i]), .b(yy[i]), .cin(c[i]), .s(s[i]), .cout(c[i+1]));
        end
    endgenerate

    assign c_out    = c[4];
    assign overflow = c[4] ^ c[3];
endmodule

module csa_multiplier(
    input  [3:0] m, q,
    output [7:0] p
    );

    wire [3:0] pp [0:3];
    genvar i, j;
    generate
        for (j = 0; j < 4; j = j + 1) begin : row
            for (i = 0; i < 4; i = i + 1) begin : col
                assign pp[j][i] = m[i] & q[j];
            end
        end
    endgenerate

    wire [3:0] s1, c1, s2, c2, s3, c3;

    fa_cell R1_0 (.a(pp[0][1]), .b(pp[1][0]), .cin(1'b0), .s(s1[0]), .cout(c1[0]));
    fa_cell R1_1 (.a(pp[0][2]), .b(pp[1][1]), .cin(1'b0), .s(s1[1]), .cout(c1[1]));
    fa_cell R1_2 (.a(pp[0][3]), .b(pp[1][2]), .cin(1'b0), .s(s1[2]), .cout(c1[2]));
    fa_cell R1_3 (.a(1'b0),     .b(pp[1][3]), .cin(1'b0), .s(s1[3]), .cout(c1[3]));

    fa_cell R2_0 (.a(s1[1]), .b(pp[2][0]), .cin(c1[0]), .s(s2[0]), .cout(c2[0]));
    fa_cell R2_1 (.a(s1[2]), .b(pp[2][1]), .cin(c1[1]), .s(s2[1]), .cout(c2[1]));
    fa_cell R2_2 (.a(s1[3]), .b(pp[2][2]), .cin(c1[2]), .s(s2[2]), .cout(c2[2]));
    fa_cell R2_3 (.a(1'b0),  .b(pp[2][3]), .cin(c1[3]), .s(s2[3]), .cout(c2[3]));

    fa_cell R3_0 (.a(s2[1]), .b(pp[3][0]), .cin(c2[0]), .s(s3[0]), .cout(c3[0]));
    fa_cell R3_1 (.a(s2[2]), .b(pp[3][1]), .cin(c2[1]), .s(s3[1]), .cout(c3[1]));
    fa_cell R3_2 (.a(s2[3]), .b(pp[3][2]), .cin(c2[2]), .s(s3[2]), .cout(c3[2]));
    fa_cell R3_3 (.a(1'b0),  .b(pp[3][3]), .cin(c2[3]), .s(s3[3]), .cout(c3[3]));

    wire [3:0] rc;
    fa_cell F0 (.a(s3[1]), .b(c3[0]), .cin(1'b0),  .s(p[4]), .cout(rc[0]));
    fa_cell F1 (.a(s3[2]), .b(c3[1]), .cin(rc[0]), .s(p[5]), .cout(rc[1]));
    fa_cell F2 (.a(s3[3]), .b(c3[2]), .cin(rc[1]), .s(p[6]), .cout(rc[2]));
    assign p[7] = c3[3] | rc[2];

    assign p[0] = pp[0][0];
    assign p[1] = s1[0];
    assign p[2] = s2[0];
    assign p[3] = s3[0];
endmodule

module mux_2x1_8bit(
    input  [7:0] x, y,
    input        s,
    output [7:0] m
    );
    assign m = s ? y : x;
endmodule

module add_3(
    input  [3:0] A,
    output reg [3:0] S
    );
    always @(A)
        if (A >= 4'd5) S = A + 4'd3;
        else           S = A;
endmodule

module bin2bcd(
    input  [7:0]  bin,
    output [11:0] bcd
    );
    wire [3:0] c1, c2, c3, c4, c5, c6, c7;

    add_3 U1 (.A({1'b0, bin[7], bin[6], bin[5]}), .S(c1));
    add_3 U2 (.A({c1[2], c1[1], c1[0], bin[4]}),  .S(c2));
    add_3 U3 (.A({c2[2], c2[1], c2[0], bin[3]}),  .S(c3));
    add_3 U4 (.A({1'b0, c1[3], c2[3], c3[3]}),    .S(c4));
    add_3 U5 (.A({c3[2], c3[1], c3[0], bin[2]}),  .S(c5));
    add_3 U6 (.A({c4[2], c4[1], c4[0], c5[3]}),   .S(c6));
    add_3 U7 (.A({c5[2], c5[1], c5[0], bin[1]}),  .S(c7));

    assign bcd = {2'b00, c4[3], c6, c7, bin[0]};
endmodule

module simple_calc(
    input  [3:0]  x, y,
    input  [1:0]  op_sel,
    output [11:0] result,
    output        negative, carry_out, overflow
    );
    wire [3:0] s, s_mag;
    wire [7:0] p, mux_out;

    adder_subtractor AS0 (.x(x), .y(y), .add_n(op_sel[0]), .s(s), .c_out(carry_out), .overflow(overflow));
    csa_multiplier   MUL0 (.m(x), .q(y), .p(p));

    assign negative = ~op_sel[1] & op_sel[0] & ~carry_out;
    assign s_mag    = negative ? (~s + 4'b0001) : s;

    mux_2x1_8bit MUX0 (.x({4'b0000, s_mag}), .y(p), .s(op_sel[1]), .m(mux_out));
    bin2bcd      B2B0 (.bin(mux_out), .bcd(result));
endmodule
