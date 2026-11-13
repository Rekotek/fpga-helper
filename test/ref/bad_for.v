// Граница цикла for — сигнал, а не константа.
module top (input wire [3:0] n, input wire [15:0] d, output reg [4:0] s);
    integer i;
    always @(*) begin
        s = 5'd0;
        for (i = 0; i < n; i = i + 1) s = s + d[i];
    end
endmodule
