// Сумма восьми 16-битных чисел за один такт: один длинный путь.
module sum_comb (
    input  wire       clk,               // вывод 4, 27 МГц
    output wire [5:0] led                // выводы 15–20, активный 0
);
    // источник данных: 128-битный регистр сдвига с обратной связью (LFSR),
    // чтобы синтез не свернул сумму в константу
    reg [127:0] src = 128'h1;
    always @(posedge clk)
        src <= {src[126:0], src[127] ^ src[125] ^ src[100] ^ src[98]};

    // #region comb
    reg [18:0] sum = 19'd0;              // 8 × 16 бит → 19 бит
    always @(posedge clk)
        sum <= src[15:0]    + src[31:16]  + src[47:32]  + src[63:48]
             + src[79:64]   + src[95:80]  + src[111:96] + src[127:112];
    // #endregion comb

    assign led = ~sum[18:13];
endmodule
