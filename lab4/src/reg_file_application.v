`timescale 1ns / 1ps

module reg_file_application(
    input clk,
    input [15:0] SW,
    input btnD,
    input btn_reset_n,
    output [6:0] sseg,
    output [7:0] AN,
    output DP
    );

    wire WE;
    wire [3:0] data_r;
    reg [6:0] address_w = 0;
    reg [6:0] address_r = 0;

    always @(posedge clk)
    begin
        if (SW[15] == 1'b1)
            address_r <= SW[10:4];
        else
            address_w <= SW[10:4];
    end

    button BTN (
        .clk(clk),
        .in(btnD),
        .out(WE)
    );

    reg_file #(.N(7), .BITS(4)) RF (
        .clk(clk),
        .WE(WE),
        .address_w(address_w),
        .address_r(address_r),
        .data_w(SW[3:0]),
        .data_r(data_r)
    );

    hex2sseg H2S (
        .hex(data_r),
        .sseg(sseg)
    );

    assign AN = 8'b1111_1110;
    assign DP = 1'b1;
endmodule
