module top (input wire clk, input wire [3:0] btn, output wire [3:0] q);
    genvar k;
    generate
        for (k = 0; k < 4; k = k + 1) begin : g_sync
            sync2 s0 (.clk(clk), .d(btn), .q(q[k]));
        end
    endgenerate
endmodule
