module sync #(parameter N = 4)(input wire [N-1:0] in, input clk, input reset, output [N-1:0] out );
reg [N-1:0] q1, q2;
always @(posedge clk or posedge reset) begin
    if(reset) begin q1<=4'b0;
    q2<=4'b0;
    end
    else begin
        q1<=in;
        q2<=q1;
		  end
end
assign out = q2;
endmodule
