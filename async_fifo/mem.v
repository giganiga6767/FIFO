module dpram #(
    parameter DATAWIDTH = 8,
    parameter N         = 4
) (
    input  wire                   clk,
    input  wire                   dowrite,
    input  wire [DATAWIDTH-1:0]   w_data,
    input  wire [N-2:0]           waddr,
    input  wire [N-2:0]           raddr,
    output wire [DATAWIDTH-1:0]   rdata
);
    parameter DEPTH = (1 << (N - 1));

    reg [DATAWIDTH-1:0] mem [0:DEPTH-1];

    always @(posedge clk) begin
        if (dowrite) begin
            mem[waddr] <= w_data;
        end
    end

   
    assign rdata = mem[raddr];
endmodule