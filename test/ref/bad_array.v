// Ко всему массиву сразу обратиться нельзя — только по номеру слова.
module top (output wire [7:0] x);
    reg [7:0] mem [0:3];
    assign x = mem;
endmodule
