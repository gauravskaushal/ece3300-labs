`timescale 1ns / 1ps

module conseq_sequence(
    input clk,
    input reset_n,
    input x,
    output y
    );

    localparam S0    = 3'd0;
    localparam ONE1  = 3'd1;
    localparam ONE2  = 3'd2;
    localparam ONE3  = 3'd3;
    localparam ZERO1 = 3'd4;
    localparam ZERO2 = 3'd5;
    localparam ZERO3 = 3'd6;

    reg [2:0] state_reg, state_next;

    always @(posedge clk, negedge reset_n)
    begin
        if (!reset_n)
            state_reg <= S0;
        else
            state_reg <= state_next;
    end

    always @(*)
    begin
        case (state_reg)
            S0:    state_next = x ? ONE1 : ZERO1;
            ONE1:  state_next = x ? ONE2 : ZERO1;
            ONE2:  state_next = x ? ONE3 : ZERO1;
            ONE3:  state_next = x ? ONE3 : ZERO1;
            ZERO1: state_next = x ? ONE1 : ZERO2;
            ZERO2: state_next = x ? ONE1 : ZERO3;
            ZERO3: state_next = x ? ONE1 : ZERO3;
            default: state_next = S0;
        endcase
    end

    assign y = (state_reg == ONE3) | (state_reg == ZERO3);
endmodule
