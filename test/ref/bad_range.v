module tb;
    reg [0:7] d = 8'b1000_0000;
    initial $display("%b", d[3:0]);
endmodule
