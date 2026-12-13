`timescale 1ns / 1ps

module prior_encoder_test(
    input  [15:0] SW,
    output [6:0]  sseg,
    output [7:0]  AN,
    output        DP,
    output [15:14] LED
    );

    wire [3:0] code;
    wire       valid;

    priority_encoder_generic #(.N(16)) PE (
        .w(SW),
        .z(valid),
        .y(code)
    );

    hex2sseg H2S (
        .hex(code),
        .sseg(sseg)
    );

    assign AN = valid ? 8'b1111_1110 : 8'b1111_1111;
    assign DP = 1'b1;
    assign LED = 2'b00;
endmodule
