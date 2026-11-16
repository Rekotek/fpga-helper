module top (input wire clk, input wire [3:0] n, output reg [3:0] q);
 integer i; always @(posedge clk) begin q <= 0; i = 0; while (i < n) begin q <= q + 1; i = i + 1; end end
endmodule
