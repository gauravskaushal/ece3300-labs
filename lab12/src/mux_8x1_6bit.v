`timescale 1ns / 1ps

module mux_8x1_6bit(
    input [5:0] I0, I1, I2, I3, I4, I5, I6, I7,
    input [2:0] s,
    output reg [5:0] f
    );

    always @(*)
    begin
        case (s)
            3'd0: f = I0;
            3'd1: f = I1;
            3'd2: f = I2;
            3'd3: f = I3;
            3'd4: f = I4;
            3'd5: f = I5;
            3'd6: f = I6;
            3'd7: f = I7;
        endcase
    end
endmodule
