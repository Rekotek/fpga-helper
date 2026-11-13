// >> вместо >>> для числа со знаком.
module tb;
    wire signed [15:0] a = -16'sd1000;
    wire signed [15:0] b = a >>> 2;
    wire signed [15:0] c = a >> 2;
    initial #1 $display(">>> 2: %0d, >> 2: %0d", b, c);
endmodule
