`timescale 1ns / 1ps

module parking_lot_fsm(
    input clk,
    input reset_n,
    input a,
    input b,
    output car_enter,
    output car_exit
    );

    localparam IDLE    = 3'd0;
    localparam ENTER1  = 3'd1;
    localparam ENTER2  = 3'd2;
    localparam ENTER3  = 3'd3;
    localparam EXIT1   = 3'd4;
    localparam EXIT2   = 3'd5;
    localparam EXIT3   = 3'd6;

    reg [2:0] state_reg, state_next;

    always @(posedge clk, negedge reset_n)
    begin
        if (!reset_n)
            state_reg <= IDLE;
        else
            state_reg <= state_next;
    end

    always @(*)
    begin
        state_next = IDLE;
        case (state_reg)
            IDLE:
                if ({a, b} == 2'b10)      state_next = ENTER1;
                else if ({a, b} == 2'b01) state_next = EXIT1;
                else                      state_next = IDLE;

            ENTER1:
                if ({a, b} == 2'b10)      state_next = ENTER1;
                else if ({a, b} == 2'b11) state_next = ENTER2;
                else                      state_next = IDLE;

            ENTER2:
                if ({a, b} == 2'b11)      state_next = ENTER2;
                else if ({a, b} == 2'b01) state_next = ENTER3;
                else if ({a, b} == 2'b10) state_next = ENTER1;
                else                      state_next = IDLE;

            ENTER3:
                if ({a, b} == 2'b01)      state_next = ENTER3;
                else if ({a, b} == 2'b11) state_next = ENTER2;
                else                      state_next = IDLE;

            EXIT1:
                if ({a, b} == 2'b01)      state_next = EXIT1;
                else if ({a, b} == 2'b11) state_next = EXIT2;
                else                      state_next = IDLE;

            EXIT2:
                if ({a, b} == 2'b11)      state_next = EXIT2;
                else if ({a, b} == 2'b10) state_next = EXIT3;
                else if ({a, b} == 2'b01) state_next = EXIT1;
                else                      state_next = IDLE;

            EXIT3:
                if ({a, b} == 2'b10)      state_next = EXIT3;
                else if ({a, b} == 2'b11) state_next = EXIT2;
                else                      state_next = IDLE;

            default: state_next = IDLE;
        endcase
    end

    assign car_enter = (state_reg == ENTER3) & ({a, b} == 2'b00);
    assign car_exit  = (state_reg == EXIT3)  & ({a, b} == 2'b00);
endmodule
