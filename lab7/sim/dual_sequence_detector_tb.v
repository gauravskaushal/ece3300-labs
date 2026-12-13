`timescale 1ns / 1ps

module dual_sequence_detector_tb;

    reg clk, reset_n, x;
    wire y;
    integer i;

    reg [0:16] pattern = 17'b00101001000100110;

    dual_sequence_detector uut (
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

        for (i = 0; i < 17; i = i + 1)
        begin
            x = pattern[i];
            #1 $display("time %0d:  x = %b   y = %b", i, x, y);
            @(negedge clk);
        end

        $stop;
        $finish;
    end
endmodule
