// Проверка базового top.cst со страницы «Файлы .cst и .sdc»: модуль использует
// все порты из него, чтобы сборка дошла до top.fs. Это не урок, а стенд.
module top (
    input  wire       clk,          // 4: генератор 27 МГц
    input  wire       btn_s1,       // 88: кнопка S1, нажата = 1
    input  wire       btn_s2,       // 87: кнопка S2, нажата = 1
    output wire [5:0] led,          // 15…20: LED0…LED5, горят при 0
    output wire       ws2812,       // 79: цветной светодиод
    output wire       uart_tx,      // 69: к BL616 → USB
    input  wire       uart_rx,      // 70: от BL616
    output wire       i2s_bclk,     // 56
    output wire       i2s_lrck,     // 55
    output wire       i2s_din,      // 54
    output wire       pa_en,        // 51: включить усилитель
    output wire       sd_clk,       // 83
    output wire       sd_mosi,      // 82
    input  wire       sd_miso,      // 84
    output wire       sd_cs_n,      // 81
    output wire       tmds_clk_p,   // 33
    output wire       tmds_clk_n,   // 34
    output wire [2:0] tmds_d_p,     // 35, 37, 39
    output wire [2:0] tmds_d_n      // 36, 38, 40
);
    reg [27:0] c = 28'd0;
    always @(posedge clk) c <= c + 1'b1;

    assign led      = ~c[27:22] ^ {6{btn_s1 ^ btn_s2}};
    assign ws2812   = c[3];
    assign uart_tx  = uart_rx;
    assign i2s_bclk = c[1];
    assign i2s_lrck = c[6];
    assign i2s_din  = c[9];
    assign pa_en    = 1'b1;
    assign sd_clk   = c[2];
    assign sd_mosi  = sd_miso;
    assign sd_cs_n  = c[20];

    TLVDS_OBUF clk0 (.I(c[0]), .O(tmds_clk_p), .OB(tmds_clk_n));

    genvar i;
    generate
        for (i = 0; i < 3; i = i + 1) begin : g_tmds
            TLVDS_OBUF d0 (.I(c[i + 4]), .O(tmds_d_p[i]), .OB(tmds_d_n[i]));
        end
    endgenerate
endmodule
