`timescale 1ns / 1ps

module shift_register
    #(parameter N = 5)(
    input clk,
    input reset_n,
    input clear,
    input shift,
    input SI,
    output [N - 1:0] Q
    );

    reg [N - 1:0] Q_reg;

    always @(posedge clk, negedge reset_n)
    begin
        if (!reset_n)
            Q_reg <= 0;
        else if (clear)
            Q_reg <= 0;
        else if (shift)
            Q_reg <= {Q_reg[N - 2:0], SI};
    end

    assign Q = Q_reg;
endmodule
