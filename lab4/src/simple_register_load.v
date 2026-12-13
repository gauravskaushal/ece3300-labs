`timescale 1ns / 1ps

module simple_register_load
    #(parameter N = 4)(
        input clk,
        input reset_n,
        input load,
        input [N - 1:0] I,
        output [N - 1:0] Q
    );

    reg [N - 1:0] Q_reg, Q_next;

    always @(posedge clk, negedge reset_n)
    begin
        if (!reset_n)
            Q_reg <= 0;
        else
            Q_reg <= Q_next;
    end

    always @(load, I, Q_reg)
    begin
        if (load)
            Q_next = I;
        else
            Q_next = Q_reg;
    end

    assign Q = Q_reg;
endmodule
