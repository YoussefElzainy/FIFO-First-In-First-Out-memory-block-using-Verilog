// Self-checking testbench: random reads and writes against a reference model.
`timescale 1ns/1ps
module FIFO_tb;
    parameter DEPTH = 32;
    parameter WIDTH = 8;

    reg clk = 0, rst_n = 0, wr_en = 0, r_en = 0;
    reg [WIDTH-1:0] data_in = 0;
    wire empty, full;
    wire [WIDTH-1:0] data_out;

    reg [WIDTH-1:0] model [0:DEPTH-1];
    reg [WIDTH-1:0] expected;
    reg check_read;
    integer head = 0, tail = 0, count = 0, errors = 0, i;

    sync_fifo #(.WIDTH(WIDTH), .DEPTH(DEPTH)) dut (
        .clk(clk), .rst_n(rst_n), .wr_en(wr_en), .r_en(r_en),
        .data_in(data_in), .empty(empty), .full(full), .data_out(data_out));

    always #5 clk = ~clk;

    initial begin
        repeat (2) @(negedge clk);
        rst_n = 1;
        for (i = 0; i < 2000; i = i + 1) begin
            // Bias toward writes, then reads, to reach both full and empty
            wr_en = ($urandom % 4) < ((i / 200) % 2 ? 1 : 3);
            r_en  = ($urandom % 4) < ((i / 200) % 2 ? 3 : 1);
            data_in = $urandom;

            if (full !== (count == DEPTH) || empty !== (count == 0))
                errors = errors + 1;

            check_read = r_en && count > 0;
            if (check_read) expected = model[head];
            if (wr_en && count < DEPTH) begin
                model[tail] = data_in;
                tail = (tail + 1) % DEPTH;
            end
            if (check_read) head = (head + 1) % DEPTH;
            count = count + (wr_en && count < DEPTH) - check_read;

            @(negedge clk);
            if (check_read && data_out !== expected) errors = errors + 1;
        end
        $display("2000 cycles checked, %0d errors", errors);
        $finish;
    end
endmodule
