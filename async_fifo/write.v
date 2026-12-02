module write #(parameter N=4)(input writeen, 
input clk, 
input resetw, 
input [N-1:0] gray_read, 
output full, 
output [N-1:0] gray_write, 
output [N-2:0] waddr);
reg [N-1:0] writeptr;
reg [N-1:0] gwr;
wire dowrite ;
wire [N-1:0] next;
assign next = writeptr+1'b1;
assign dowrite = writeen&~full;
always @(posedge clk or posedge resetw) begin
    if(resetw) begin
        writeptr<={N{1'b0}};
        gwr<={N{1'b0}};
    end
    else begin
        if(dowrite) begin
            writeptr<=writeptr+1'b1;
            gwr<=next^(next>>1);
        end
    end
    
end
assign waddr = writeptr[N-2:0];
assign gray_write= gwr;
assign full = (gray_write == {~gray_read[N-1:N-2], gray_read[N-3:0]});

endmodule
