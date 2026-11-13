// Число без ширины в склейке.
module top (input wire [6:0] x, output wire [7:0] y);
    assign y = {1, x};
endmodule
