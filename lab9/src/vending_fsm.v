`timescale 1ns / 1ps

module vending_fsm(
    input clk,
    input reset_n,
    input c5,
    input c10,
    input c25,
    input item_taken,
    output dispense,
    output r5,
    output r10,
    output r20,
    output reg [5:0] inserted,
    output reg [5:0] change
    );

    localparam S0  = 4'd0;
    localparam S5  = 4'd1;
    localparam S10 = 4'd2;
    localparam S15 = 4'd3;
    localparam S20 = 4'd4;
    localparam D0  = 4'd5;
    localparam D5  = 4'd6;
    localparam D10 = 4'd7;
    localparam D15 = 4'd8;
    localparam D20 = 4'd9;

    reg [3:0] state_reg, state_next;

    always @(posedge clk, negedge reset_n)
    begin
        if (!reset_n)
            state_reg <= S0;
        else
            state_reg <= state_next;
    end

    always @(*)
    begin
        state_next = state_reg;
        case (state_reg)
            S0:
                if (c25)      state_next = D0;
                else if (c10) state_next = S10;
                else if (c5)  state_next = S5;

            S5:
                if (c25)      state_next = D5;
                else if (c10) state_next = S15;
                else if (c5)  state_next = S10;

            S10:
                if (c25)      state_next = D10;
                else if (c10) state_next = S20;
                else if (c5)  state_next = S15;

            S15:
                if (c25)      state_next = D15;
                else if (c10) state_next = D0;
                else if (c5)  state_next = S20;

            S20:
                if (c25)      state_next = D20;
                else if (c10) state_next = D5;
                else if (c5)  state_next = D0;

            D0, D5, D10, D15, D20:
                if (item_taken) state_next = S0;

            default: state_next = S0;
        endcase
    end

    assign dispense = (state_reg == D0) | (state_reg == D5) | (state_reg == D10) |
                      (state_reg == D15) | (state_reg == D20);
    assign r5  = (state_reg == D5)  | (state_reg == D15);
    assign r10 = (state_reg == D10) | (state_reg == D15);
    assign r20 = (state_reg == D20);

    always @(*)
    begin
        case (state_reg)
            S0:  begin inserted = 0;  change = 0;  end
            S5:  begin inserted = 5;  change = 0;  end
            S10: begin inserted = 10; change = 0;  end
            S15: begin inserted = 15; change = 0;  end
            S20: begin inserted = 20; change = 0;  end
            D0:  begin inserted = 25; change = 0;  end
            D5:  begin inserted = 30; change = 5;  end
            D10: begin inserted = 35; change = 10; end
            D15: begin inserted = 40; change = 15; end
            D20: begin inserted = 45; change = 20; end
            default: begin inserted = 0; change = 0; end
        endcase
    end
endmodule
