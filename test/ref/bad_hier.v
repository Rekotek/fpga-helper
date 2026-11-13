// В схеме заглянули внутрь экземпляра.
module sub (input wire clk, output reg q = 1'b0); always @(posedge clk) q <= ~q; endmodule
module top (input wire clk, output wire y);
    sub s0 (.clk(clk), .q());
    assign y = s0.q;
endmodule
