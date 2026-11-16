module top (input wire [3:0] a, output wire [3:0] y);
    integer i;
    for (i = 0; i < 4; i = i + 1) begin : g
        assign y[i] = a[3 - i];
    end
endmodule
