`timescale 1ns/1ps
module fifo_tb;
 
reg clk, reset, write, read;
reg [7:0] datain;
wire [7:0] dataout;
wire full, empty;
integer i;
 
fifo #(.DATAWIDTH(8), .DEPTH(16), .PTR(4)) dut (
    .clk(clk), .reset(reset), .write(write), .read(read),
    .datain(datain), .dataout(dataout), .full(full), .empty(empty)
);
 
always #5 clk = ~clk;
 
initial begin
    clk = 0; reset = 1; write = 0; read = 0; datain = 0;
    #20 reset = 0;
 
    @(negedge clk);
    write = 1; datain = 8'hAA;
    @(negedge clk);
    write = 0;
    $display("After 1 write : empty=%b full=%b", empty, full);
 
    read = 1;
    @(negedge clk);
    read = 0;
    $display("After 1 read  : dataout=%h empty=%b", dataout, empty);
 
    for (i = 0; i < 16; i = i + 1) begin
        write = 1; datain = i;
        @(negedge clk);
    end
    write = 0;
    $display("After 16 writes: empty=%b full=%b", empty, full);
 
    write = 1; datain = 8'hFF;
    @(negedge clk);
    write = 0;
    $display("Write when full: full=%b (FF should be dropped)", full);
 
    for (i = 0; i < 16; i = i + 1) begin
        read = 1;
        @(negedge clk);
        $display("Read %0d : dataout=%h", i, dataout);
    end
    read = 0;
    $display("After 16 reads: empty=%b full=%b", empty, full);
 
    read = 1;
    @(negedge clk);
    read = 0;
    $display("Read when empty: dataout=%h empty=%b (should be unchanged)", dataout, empty);
 
    write = 1; datain = 8'h10;
    @(negedge clk);
    datain = 8'h20;
    @(negedge clk);
    for (i = 0; i < 5; i = i + 1) begin
        write = 1; read = 1; datain = 8'h30 + i;
        @(negedge clk);
        $display("Simultaneous R/W %0d : dataout=%h empty=%b full=%b", i, dataout, empty, full);
    end
    write = 0; read = 0;
 
    #50 $finish;
end
 
endmodule
 