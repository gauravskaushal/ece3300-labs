`timescale 1ns / 1ps

module button(
    input clk,
    input in,
    output out
    );

    localparam N = 3;

    reg [N - 1:0] Q_reg, Q_next;
    reg [17:0] count = 0;
    wire tick;

    always @(posedge clk)
    begin
        count <= count + 1;
    end

    assign tick = (count == 0);

    always @(posedge clk)
    begin
        if (tick)
            Q_reg <= Q_next;
    end

    always @(Q_reg, in)
    begin
        Q_next = {in, Q_reg[N - 1:1]};
    end

    assign out = tick & (&Q_reg[N - 1:1]) & ~Q_reg[0];
endmodule
