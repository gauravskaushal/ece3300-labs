`timescale 1ns / 1ps

module first_sseg_driver(
    input  [2:0] active_digit,
    input  [3:0] num,
    input        DP_ctrl,
    output [6:0] sseg,
    output [7:0] AN,
    output       DP
    );

    wire [0:7] dec;

    decoder_generic #(.N(3)) DEC (
        .w(active_digit),
        .en(1'b1),
        .y(dec)
    );

    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin : an_map
            assign AN[i] = ~dec[i];
        end
    endgenerate

    hex2sseg H2S (
        .hex(num),
        .sseg(sseg)
    );

    assign DP = ~DP_ctrl;
endmodule
