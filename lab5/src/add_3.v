`timescale 1ns / 1ps

module add_3(
    input  [3:0] A,
    output reg [3:0] S
    );

    always @(A)
        if (A >= 4'd5)
            S = A + 4'd3;
        else
            S = A;
endmodule
