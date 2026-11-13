// Опечатка в имени порта экземпляра.
module sub (input wire start, output wire y);
    assign y = start;
endmodule
module top (input wire a, output wire y);
    sub s0 (.startt(a), .y(y));
endmodule
