module read #(parameter N = 4)( input clk, 
input readen,
input resetr,
input [N-1:0]gray_write,
output [N-2:0]raddr, 
output [N-1:0] gray_read, 
output empty );
reg [N-1:0] readptr;

wire doread ;
assign doread = readen&~empty;
always @(posedge clk or posedge resetr) begin
    if(resetr) begin 
    readptr<= 4'b0;
    end
    else begin
        if(doread) begin readptr <= readptr +1'b1;
        end
    end
end
assign raddr = readptr[N-2:0];
assign empty = ((readptr^(readptr>>1))==gray_write);
assign gray_read = readptr^(readptr>>1);
endmodule






