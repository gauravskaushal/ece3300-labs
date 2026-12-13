`timescale 1ns / 1ps

module simple_calc_first_sseg(
    input  [15:0] SW,
    output [6:0]  sseg,
    output [7:0]  AN,
    output        DP,
    output [15:14] LED
    );

    wire        negative, carry_out, overflow;
    wire [11:0] bcd;
    wire [3:0]  digit;

    simple_calc CALC (
        .x(SW[3:0]),
        .y(SW[7:4]),
        .op_sel(SW[15:14]),
        .result(bcd),
        .negative(negative),
        .carry_out(carry_out),
        .overflow(overflow)
    );

    mux_4x1_nbit #(.N(4)) MUX (
        .w0(bcd[3:0]),
        .w1(bcd[7:4]),
        .w2(bcd[11:8]),
        .w3(4'd0),
        .s(SW[9:8]),
        .f(digit)
    );

    first_sseg_driver DRV (
        .active_digit({1'b1, SW[9:8]}),
        .num(digit),
        .DP_ctrl(1'b0),
        .sseg(sseg),
        .AN(AN),
        .DP(DP)
    );

    assign LED[14] = carry_out;
    assign LED[15] = overflow;
endmodule
