// Задержка # в схеме.
module top (input wire clk, output reg y = 1'b0);
    always @(posedge clk) #5 y <= ~y;
endmodule
