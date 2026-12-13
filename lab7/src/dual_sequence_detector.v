`timescale 1ns / 1ps

module dual_sequence_detector(
    input clk,
    input reset_n,
    input x,
    output y
    );

    localparam S_START = 3'd0;
    localparam S_0     = 3'd1;
    localparam S_01    = 3'd2;
    localparam S_1     = 3'd3;
    localparam S_10    = 3'd4;
    localparam S_100   = 3'd5;

    reg [2:0] state_reg, state_next;

    always @(posedge clk, negedge reset_n)
    begin
        if (!reset_n)
            state_reg <= S_START;
        else
            state_reg <= state_next;
    end

    always @(*)
    begin
        case (state_reg)
            S_START: state_next = x ? S_1  : S_0;
            S_0:     state_next = x ? S_01 : S_0;
            S_01:    state_next = x ? S_1  : S_10;
            S_1:     state_next = x ? S_1  : S_10;
            S_10:    state_next = x ? S_01 : S_100;
            S_100:   state_next = x ? S_01 : S_0;
            default: state_next = S_START;
        endcase
    end

    assign y = ((state_reg == S_01)  & ~x) |
               ((state_reg == S_100) &  x);
endmodule
