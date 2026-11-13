// localparam пытаются поменять снаружи.
module sub #(parameter integer N = 1) (output wire [7:0] y);
    localparam integer HALF = N / 2;
    assign y = HALF;
endmodule
module top (output wire [7:0] y);
    sub #(.HALF(3)) s0 (.y(y));
endmodule
