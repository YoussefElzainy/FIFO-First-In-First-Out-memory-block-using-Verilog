`timescale 1ns/1ps

module FIFO_tb;
parameter DEPTH = 32;
parameter WIDTH = 8;

reg clk, rst_n, wr_en, r_en;
reg [WIDTH - 1 : 0] data_in;
wire empty, full;
wire [WIDTH - 1 : 0] data_out;


sync_fifo #(
    .WIDTH(WIDTH),
    .DEPTH(DEPTH)
) dut (
    .clk(clk),
    .rst_n(rst_n),
    .wr_en(wr_en),
    .r_en(r_en),
    .data_in(data_in),
    .empty(empty),
    .full(full),
    .data_out(data_out)
);

initial begin
    clk = 0;
    forever begin
        #5 clk = ~clk;
    end
end

initial begin
    rst_n = 0;
    wr_en = 0;
    r_en = 0;
    data_in = 0;

    #20 rst_n = 1;

    repeat (DEPTH) begin
        @(posedge clk);
        wr_en = 1;
        data_in = $random;
    end
    @(posedge clk);
    wr_en = 0;

    repeat (DEPTH) begin
        @(posedge clk);
        r_en = 1;
    end

    @(posedge clk);
    r_en = 0;

    repeat (15) begin
        @(posedge clk);
        wr_en = 1;
        data_in = $random;
        r_en = 1;
    end

    @(posedge clk);
    wr_en = 0;
    r_en = 0;

    #50 $finish;

    
end

initial begin
        $monitor("Time=%0t | wr_en=%b r_en=%b data_in=%h data_out=%h full=%b empty=%b cnt=%d",
                 $time, wr_en, r_en, data_in, data_out, full, empty, dut.cnt);
    end
    
endmodule