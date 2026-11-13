// Один операнд без знака — всё выражение без знака.
module tb;
    wire signed [7:0]  w  = -8'sd3;
    wire        [7:0]  u  = 8'd2;       // забыли signed
    wire signed [7:0]  x  = 8'sd2;
    wire signed [15:0] p1 = w * x;
    wire signed [15:0] p2 = w * u;
    initial #1 $display("w*x = %0d, w*u = %0d", p1, p2);
endmodule
