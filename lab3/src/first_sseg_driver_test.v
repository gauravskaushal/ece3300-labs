`timescale 1ns / 1ps

module first_sseg_driver_test(
    input  [15:0] SW,
    output [6:0] sseg,
    output [7:0] AN,
    output       DP,
    output [15:14] LED
    );

    first_sseg_driver DRV (
        .active_digit(SW[2:0]),
        .num({1'b0, SW[2:0]}),
        .DP_ctrl(1'b0),
        .sseg(sseg),
        .AN(AN),
        .DP(DP)
    );
    assign LED = 2'b00;
endmodule
