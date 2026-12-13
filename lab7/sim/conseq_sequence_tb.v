`timescale 1ns / 1ps

module conseq_sequence_tb;

    reg clk, reset_n, x;
    wire y;
    integer i;

    reg [0:23] pattern = 24'b110111001100001011111000;

    conseq_sequence uut (
        .clk(clk),
        .reset_n(reset_n),
        .x(x),
        .y(y)
    );

    localparam T = 10;
    always
    begin
        clk = 1'b0;
        #(T / 2);
        clk = 1'b1;
        #(T / 2);
    end

    initial
    begin
        reset_n = 1'b0;
        x = 1'b0;
        #2 reset_n = 1'b1;

        for (i = 0; i < 24; i = i + 1)
        begin
            x = pattern[i];
            @(negedge clk);
            $display("x = %b   y = %b", x, y);
        end

        $stop;
        $finish;
    end
endmodule
