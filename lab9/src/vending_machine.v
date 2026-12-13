`timescale 1ns / 1ps

module vending_machine(
    input clk,
    input btnL,
    input btnC,
    input btnR,
    input btnD,
    input btn_reset_n,
    output [15:0] LED,
    output [6:0] sseg,
    output [7:0] AN,
    output DP
    );

    wire c5, c10, c25, item_taken;
    wire dispense, r5, r10, r20;
    wire [5:0] inserted, change;
    wire [3:0] in_tens, in_ones, ch_tens, ch_ones;

    button B5 (
        .clk(clk),
        .reset_n(btn_reset_n),
        .noisy(btnL),
        .debounced(),
        .p_edge(c5),
        .n_edge(),
        ._edge()
    );

    button B10 (
        .clk(clk),
        .reset_n(btn_reset_n),
        .noisy(btnC),
        .debounced(),
        .p_edge(c10),
        .n_edge(),
        ._edge()
    );

    button B25 (
        .clk(clk),
        .reset_n(btn_reset_n),
        .noisy(btnR),
        .debounced(),
        .p_edge(c25),
        .n_edge(),
        ._edge()
    );

    button BTAKEN (
        .clk(clk),
        .reset_n(btn_reset_n),
        .noisy(btnD),
        .debounced(),
        .p_edge(item_taken),
        .n_edge(),
        ._edge()
    );

    vending_fsm FSM (
        .clk(clk),
        .reset_n(btn_reset_n),
        .c5(c5),
        .c10(c10),
        .c25(c25),
        .item_taken(item_taken),
        .dispense(dispense),
        .r5(r5),
        .r10(r10),
        .r20(r20),
        .inserted(inserted),
        .change(change)
    );

    assign in_tens = inserted / 10;
    assign in_ones = inserted % 10;
    assign ch_tens = change / 10;
    assign ch_ones = change % 10;

    sseg_driver DRV (
        .clk(clk),
        .reset_n(btn_reset_n),
        .I0({dispense, ch_ones, 1'b1}),
        .I1({dispense, ch_tens, 1'b1}),
        .I2(6'b0),
        .I3(6'b0),
        .I4({1'b1, in_ones, 1'b1}),
        .I5({1'b1, in_tens, 1'b1}),
        .I6(6'b0),
        .I7(6'b0),
        .sseg(sseg),
        .AN(AN),
        .DP(DP)
    );

    assign LED[0]  = r5;
    assign LED[1]  = r10;
    assign LED[2]  = r20;
    assign LED[14:3] = 12'b0;
    assign LED[15] = dispense;
endmodule
