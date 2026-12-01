module write #(parameter N=4)(input writeen, 
input clk, 
input resetw, 
input [N-1:0] gray_read, 
output full, 
output [N-1:0] gray_write, 
output [N-2:0] waddr);
reg [N-1:0] writeptr;
wire dowrite ;
assign dowrite = writeen&~full;
always @(posedge clk or posedge resetw) begin
    if(resetw) begin
        writeptr<=4'b0;
    end
    else begin
        if(dowrite) begin
            writeptr<=writeptr+1'b1;
        end
    end
end
assign waddr = writeptr[N-2:0];
assign gray_write= writeptr^(writeptr>>1);
assign full = (gray_write[N-1:N-2] != gray_read[N-1:N-2]) &&
              (gray_write[N-3:0]   == gray_read[N-3:0]);

endmodule
