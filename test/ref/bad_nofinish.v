// Забыли $finish: такт тикает вечно.
`timescale 1ns / 100ps
module tb; reg clk = 1'b0; always #18.5 clk = ~clk;
    initial #100 $display("готово");
endmodule
