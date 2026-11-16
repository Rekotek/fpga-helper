module top (input wire clk, input wire [3:0] btn, output wire [3:0] q);
    wire [3:0] t;
    genvar k;
    generate for (k = 0; k < 4; k = k + 1) begin : g
        sync2 s0 (clk, q[k], btn[k]);
    end endgenerate
endmodule
