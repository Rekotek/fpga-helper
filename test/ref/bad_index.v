// Бит за пределами шины.
module top (input wire [7:0] data, output wire y);
    assign y = data[8];
endmodule
