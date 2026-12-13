`timescale 1ns / 1ps

module reg_file_tb;

    reg clk, WE;
    reg [6:0] address_w, address_r;
    reg [3:0] data_w;
    wire [3:0] data_r;

    integer i, errors;

    reg_file #(.N(7), .BITS(4)) uut (
        .clk(clk),
        .WE(WE),
        .address_w(address_w),
        .address_r(address_r),
        .data_w(data_w),
        .data_r(data_r)
    );

    localparam T = 10;
    always
    begin
        clk = 1'b0;
        #(T / 2);
        clk = 1'b1;
        #(T / 2);
    end

    task write(input [6:0] addr, input [3:0] value);
    begin
        @(negedge clk);
        address_w = addr;
        data_w = value;
        WE = 1'b1;
        @(negedge clk);
        WE = 1'b0;
    end
    endtask

    task read_check(input [6:0] addr, input [3:0] expected);
    begin
        address_r = addr;
        #1;
        if (data_r !== expected)
        begin
            errors = errors + 1;
            $display("FAIL  read address %0d = %h, expected %h", addr, data_r, expected);
        end
    end
    endtask

    initial
    begin
        errors = 0;
        WE = 0;
        address_w = 0;
        address_r = 0;
        data_w = 0;
        @(negedge clk);

        for (i = 0; i < 128; i = i + 1)
            write(i, i % 16);

        for (i = 0; i < 128; i = i + 1)
            read_check(i, i % 16);
        $display("Wrote address i <- (i mod 16) to all 128 rows and read them back");

        write(7'd5, 4'h9);
        write(7'd100, 4'hA);
        read_check(7'd5, 4'h9);
        $display("address 5   = %h", data_r);
        read_check(7'd100, 4'hA);
        $display("address 100 = %h", data_r);

        address_w = 7'd5;
        data_w = 4'h3;
        WE = 1'b0;
        @(negedge clk);
        read_check(7'd5, 4'h9);
        $display("With WE = 0 the write is ignored: address 5 still = %h", data_r);

        address_w = 7'd6;
        data_w = 4'hE;
        WE = 1'b1;
        address_r = 7'd6;
        #1;
        $display("Before the clock edge, address 6 = %h (old value)", data_r);
        @(negedge clk);
        WE = 1'b0;
        read_check(7'd6, 4'hE);
        $display("After the clock edge,  address 6 = %h (new value)", data_r);

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TESTS FAILED", errors);
        $stop;
        $finish;
    end
endmodule
