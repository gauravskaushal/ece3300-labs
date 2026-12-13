`timescale 1ns / 1ps

module even_odd_conseq00(
    input clk,
    input reset_n,
    input x,
    output y
    );

    localparam EVEN_NONE  = 3'd0;
    localparam EVEN_ONE0  = 3'd1;
    localparam EVEN_SEEN  = 3'd2;
    localparam ODD_NONE   = 3'd3;
    localparam ODD_ONE0   = 3'd4;
    localparam ODD_SEEN   = 3'd5;

    reg [2:0] state_reg, state_next;

    always @(posedge clk, negedge reset_n)
    begin
        if (!reset_n)
            state_reg <= EVEN_NONE;
        else
            state_reg <= state_next;
    end

    always @(*)
    begin
        case (state_reg)
            EVEN_NONE: state_next = x ? ODD_NONE  : EVEN_ONE0;
            EVEN_ONE0: state_next = x ? ODD_NONE  : EVEN_SEEN;
            EVEN_SEEN: state_next = x ? ODD_SEEN  : EVEN_SEEN;
            ODD_NONE:  state_next = x ? EVEN_NONE : ODD_ONE0;
            ODD_ONE0:  state_next = x ? EVEN_NONE : ODD_SEEN;
            ODD_SEEN:  state_next = x ? EVEN_SEEN : ODD_SEEN;
            default:   state_next = EVEN_NONE;
        endcase
    end

    assign y = (state_reg == ODD_SEEN);
endmodule
