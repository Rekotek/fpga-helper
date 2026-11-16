module top (input wire [31:0] d, input wire [1:0] k, input wire [2:0] w, output wire [7:0] y);
    assign y = d[8*k +: w];
endmodule
