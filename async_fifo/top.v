module top#(parameter N=4, DATAWIDTH=8)(input wclk, rclk, readen, writeen, resetr, resetw,
input [DATAWIDTH-1:0] w_data,
output [DATAWIDTH-1:0] rdata,
output empty, full);
wire dowrite;
wire [N-2:0] waddr, raddr;
wire [N-1:0] gray_write, gray_read;
wire [N-1:0] gray_write_sync, gray_read_sync;

assign dowrite = writeen & ~full;

dpram #(.DATAWIDTH(DATAWIDTH), .N(N)) inst_mem(.clk(wclk), .dowrite(dowrite), .w_data(w_data), .waddr(waddr), .raddr(raddr), .rdata(rdata));
write #(.N(N)) inst_write(.writeen(writeen), .clk(wclk), .resetw(resetw), .gray_read(gray_read_sync), .full(full), .gray_write(gray_write), .waddr(waddr));
read #(.N(N)) inst_read(.clk(rclk), .readen(readen), .resetr(resetr), .gray_write(gray_write_sync), .raddr(raddr), .gray_read(gray_read), .empty(empty));
sync #(.N(N)) inst_sync_w2r(.in(gray_write), .clk(rclk), .reset(resetr), .out(gray_write_sync));
sync #(.N(N)) inst_sync_r2w(.in(gray_read), .clk(wclk), .reset(resetw), .out(gray_read_sync));
endmodule