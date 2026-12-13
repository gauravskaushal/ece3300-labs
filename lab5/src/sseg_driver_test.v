`timescale 1ns / 1ps

module sseg_driver_test(
    input clk,
    input [15:0] SW,
    input btnU,
    input btnD,
    input btnC,
    input btn_reset_n,
    output [6:0] sseg,
    output [7:0] AN,
    output DP
    );

    sseg_driver DRV (
        .clk(clk),
        .reset_n(btn_reset_n),
        .I0({SW[0], 4'h0, ~SW[8]}),
        .I1({SW[1], 4'h1, ~SW[9]}),
        .I2({SW[2], 4'h2, ~SW[10]}),
        .I3({SW[3], 4'h3, ~SW[11]}),
        .I4({SW[4], 4'h4, ~SW[12]}),
        .I5({SW[5], 4'h5, ~SW[13]}),
        .I6({SW[6], 4'h6, ~SW[14]}),
        .I7({SW[7], 4'h7, ~SW[15]}),
        .sseg(sseg),
        .AN(AN),
        .DP(DP)
    );
endmodule
