// В файле схемы нет `timescale, а в тестбенче есть.
module top (input wire clk, output reg y = 1'b0);
    always @(posedge clk) y <= ~y;
endmodule
