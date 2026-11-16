module top (input wire clk, input wire a, output reg q);
 always @(posedge clk) begin wait (a); q <= 1; end
endmodule
