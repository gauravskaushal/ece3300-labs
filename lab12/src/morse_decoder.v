`timescale 1ns / 1ps

module morse_decoder
    #(parameter UNIT = 4_999_999)(
    input clk,
    input reset_n,
    input b,
    output dot,
    output dash,
    output lg,
    output wg
    );

    localparam IDLE  = 2'd0;
    localparam PRESS = 2'd1;
    localparam GAP   = 2'd2;

    reg [1:0]  state_reg, state_next;
    reg        b_prev;
    reg [23:0] timer;
    reg [3:0]  units;
    wire       edge_b;
    wire       tick;

    assign edge_b = (b != b_prev);
    assign tick   = (timer == UNIT);

    always @(posedge clk, negedge reset_n)
    begin
        if (!reset_n)
        begin
            b_prev <= 1'b0;
            timer  <= 0;
            units  <= 0;
        end
        else
        begin
            b_prev <= b;

            if (edge_b || tick)
                timer <= 0;
            else
                timer <= timer + 1;

            if (edge_b)
                units <= 0;
            else if (tick && units != 4'd15)
                units <= units + 1;
        end
    end

    always @(posedge clk, negedge reset_n)
    begin
        if (!reset_n)
            state_reg <= IDLE;
        else
            state_reg <= state_next;
    end

    always @(*)
    begin
        state_next = state_reg;
        case (state_reg)
            IDLE:
                if (b) state_next = PRESS;

            PRESS:
                if (!b) state_next = GAP;

            GAP:
                if (b)
                    state_next = PRESS;
                else if (wg)
                    state_next = IDLE;

            default: state_next = IDLE;
        endcase
    end

    assign dot  = (state_reg == PRESS) & ~b & (units <= 1);
    assign dash = (state_reg == PRESS) & ~b & (units >= 2);
    assign lg   = (state_reg == GAP) & ~b & tick & (units == 1);
    assign wg   = (state_reg == GAP) & ~b & tick & (units == 4);
endmodule
