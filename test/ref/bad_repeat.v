// Повторение без внешних скобок внутри склейки.
module top (input wire [7:0] s, output wire [11:0] y);
    // правильно: {{4{s[7]}}, s}
    // ошибка:
    assign y = {4{s[7]}, s};
endmodule
