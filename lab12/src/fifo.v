`timescale 1ns / 1ps

module fifo
    #(parameter WIDTH = 8, DEPTH = 16)(
    input clk,
    input reset_n,
    input [WIDTH - 1:0] din,
    input we,
    input re,
    output [WIDTH - 1:0] dout,
    output full,
    output empty
    );

    localparam PTR_BITS = $clog2(DEPTH);

    reg [WIDTH - 1:0] mem [0:DEPTH - 1];
    reg [PTR_BITS - 1:0] wr_ptr, rd_ptr;
    reg [PTR_BITS:0] count;

    wire do_write, do_read;

    assign do_write = we & ~full;
    assign do_read  = re & ~empty;

    always @(posedge clk)
    begin
        if (do_write)
            mem[wr_ptr] <= din;
    end

    always @(posedge clk, negedge reset_n)
    begin
        if (!reset_n)
        begin
            wr_ptr <= 0;
            rd_ptr <= 0;
            count  <= 0;
        end
        else
        begin
            if (do_write)
                wr_ptr <= wr_ptr + 1;
            if (do_read)
                rd_ptr <= rd_ptr + 1;

            if (do_write & ~do_read)
                count <= count + 1;
            else if (do_read & ~do_write)
                count <= count - 1;
        end
    end

    assign dout  = mem[rd_ptr];
    assign full  = (count == DEPTH);
    assign empty = (count == 0);
endmodule
