module fifo #(parameter DATAWIDTH = 8, DEPTH = 16, PTR = 4)(input clk, reset, write, read, input wire [DATAWIDTH-1:0] datain,output wire [DATAWIDTH-1:0] dataout, output full, empty );

reg [DATAWIDTH-1:0]mem[0:DEPTH-1];
reg [PTR:0] readptr;
reg [PTR:0] writeptr;

wire dowrite, doread;
reg [DATAWIDTH-1:0] data;
assign dowrite = write&!full;
assign doread = read&!empty;
//write
always @(posedge clk or posedge reset) begin
    if(reset) writeptr<=0;
    else begin
        if(dowrite) begin mem[writeptr[PTR-1:0]] <= datain;
        writeptr<= writeptr+1'b1;
        end
    end


end
//read
always @(posedge clk or posedge reset) begin
    if(reset) begin readptr<=0; data<=0; end
    else begin
        if(doread) begin
            data<= mem[readptr[PTR-1:0]];
            readptr <= readptr+1'b1;
        end
    end
end
assign dataout = data;
assign empty = (readptr==writeptr); 
assign full = (readptr!=writeptr)&&(readptr[PTR-1:0]==writeptr[PTR-1:0]);
endmodule




