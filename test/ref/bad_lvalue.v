// Выход объявлен wire, а присваивается в always.
module top (input wire clk, output wire led0);
    always @(posedge clk) led0 <= ~led0;
endmodule
