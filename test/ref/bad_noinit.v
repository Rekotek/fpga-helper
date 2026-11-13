// Такт без начального значения.
`timescale 1ns / 100ps
module tb; reg clk; always #18.5 clk = ~clk;
    initial begin #100 $display("clk = %b", clk); $finish; end
endmodule
