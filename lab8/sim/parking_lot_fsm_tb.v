`timescale 1ns / 1ps

module parking_lot_fsm_tb;

    reg clk, reset_n, a, b;
    wire car_enter, car_exit;

    parking_lot_fsm uut (
        .clk(clk),
        .reset_n(reset_n),
        .a(a),
        .b(b),
        .car_enter(car_enter),
        .car_exit(car_exit)
    );

    localparam T = 10;
    always
    begin
        clk = 1'b0;
        #(T / 2);
        clk = 1'b1;
        #(T / 2);
    end

    task sensors(input [1:0] ab);
    begin
        {a, b} = ab;
        repeat(3) @(negedge clk);
    end
    endtask

    initial
    begin
        reset_n = 1'b0;
        {a, b} = 2'b00;
        #2 reset_n = 1'b1;
        @(negedge clk);

        sensors(2'b10); sensors(2'b11); sensors(2'b01); sensors(2'b00);

        sensors(2'b01); sensors(2'b11); sensors(2'b10); sensors(2'b00);

        sensors(2'b10); sensors(2'b00);

        sensors(2'b10); sensors(2'b11); sensors(2'b10); sensors(2'b00);

        sensors(2'b10); sensors(2'b11); sensors(2'b01); sensors(2'b11);
        sensors(2'b01); sensors(2'b00);

        $stop;
        $finish;
    end
endmodule
