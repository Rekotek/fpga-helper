`timescale 1ns / 100ps
module tb; reg clk = 1'b0; wire y; always #18.5 clk = ~clk; top dut (.clk(clk), .y(y));
    initial #100 $finish;
endmodule
