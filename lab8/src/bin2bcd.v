`timescale 1ns / 1ps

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
