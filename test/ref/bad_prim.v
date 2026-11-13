// Примитив Gowin в Icarus без модели.
module top (input wire clk, output wire o);
    rPLL pll0 (.CLKIN(clk), .CLKOUT(o));
endmodule
