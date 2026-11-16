module top (input wire clk, input wire rst, output reg q);
    always @(posedge clk or rst)
        if (rst) q <= 1'b0; else q <= ~q;
endmodule
