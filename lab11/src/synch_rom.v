`timescale 1ns / 1ps

module synch_rom(
    input clk,
    input [7:0] addr,
    output reg [7:0] data
    );

    always @(posedge clk)
    begin
        case (addr)
            8'b001_00000: data <= "E";
            8'b001_00001: data <= "T";
            8'b010_00000: data <= "I";
            8'b010_00001: data <= "A";
            8'b010_00010: data <= "N";
            8'b010_00011: data <= "M";
            8'b011_00000: data <= "S";
            8'b011_00001: data <= "U";
            8'b011_00010: data <= "R";
            8'b011_00011: data <= "W";
            8'b011_00100: data <= "D";
            8'b011_00101: data <= "K";
            8'b011_00110: data <= "G";
            8'b011_00111: data <= "O";
            8'b100_00000: data <= "H";
            8'b100_00001: data <= "V";
            8'b100_00010: data <= "F";
            8'b100_00100: data <= "L";
            8'b100_00110: data <= "P";
            8'b100_00111: data <= "J";
            8'b100_01000: data <= "B";
            8'b100_01001: data <= "X";
            8'b100_01010: data <= "C";
            8'b100_01011: data <= "Y";
            8'b100_01100: data <= "Z";
            8'b100_01101: data <= "Q";
            8'b101_00000: data <= "5";
            8'b101_00001: data <= "4";
            8'b101_00011: data <= "3";
            8'b101_00111: data <= "2";
            8'b101_01111: data <= "1";
            8'b101_10000: data <= "6";
            8'b101_11000: data <= "7";
            8'b101_11100: data <= "8";
            8'b101_11110: data <= "9";
            8'b101_11111: data <= "0";
            8'b111_00000: data <= " ";
            default: data <= "?";
        endcase
    end
endmodule
