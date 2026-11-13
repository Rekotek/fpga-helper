// Число со знаком сравнили с константой без знака: сравнение стало беззнаковым.
module tb;
    wire signed [24:0] sh = -25'sd5;
    initial #1 $display("sh > 8'd127: %b, sh > 127: %b", sh > 8'd127, sh > 127);
endmodule
