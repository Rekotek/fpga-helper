// Урок 13: такты для HDMI 720p — параметры PLL из примера Sipeed hdmi
// (ключ задания «Такт для HDMI» урока 12) плюс делитель CLKDIV.
// CLKOUT = 27 × (FBDIV_SEL + 1) / (IDIV_SEL + 1) = 27 × 55 / 4 = 371,25 МГц
// ГУН = 371,25 × ODIV_SEL = 742,5 МГц; PFD = 27 / 4 = 6,75 МГц (пределы DS226 соблюдены).
// CLKDIV делит на 5: 371,25 / 5 = 74,25 МГц — пиксельный такт.
// Только для сборки: в симуляции вместо этого файла — pll_sim.v.
module pll (
    input  wire clkin,          // 27 МГц, вывод 4
    output wire clk_x5,         // 371,25 МГц — только для сериализаторов OSER10
    output wire clk_pix,        // 74,25 МГц — для всей нашей логики
    output wire lock            // 1 — PLL захватил частоту
);
    rPLL #(
        .FCLKIN       ("27"),
        .IDIV_SEL     (3),           // 27 / 4 = 6,75 МГц на фазовый детектор
        .FBDIV_SEL    (54),          // 6,75 × 55 = 371,25 МГц
        .ODIV_SEL     (2),           // ГУН 742,5 МГц
        .DYN_SDIV_SEL (2),           // CLKOUTD не нужен: ÷ 5 нечётное — SDIV так не умеет
        .DEVICE       ("GW2AR-18C")
    ) rpll0 (
        .CLKIN    (clkin),
        .CLKOUT   (clk_x5),
        .LOCK     (lock),
        .CLKOUTP  (),
        .CLKOUTD  (),
        .CLKOUTD3 (),
        .RESET    (1'b0),
        .RESET_P  (1'b0),
        .CLKFB    (1'b0),
        .FBDSEL   (6'd0),
        .IDSEL    (6'd0),
        .ODSEL    (6'd0),
        .PSDA     (4'd0),
        .DUTYDA   (4'd0),
        .FDLY     (4'd0)
    );

    // Делитель такта рядом с сериализаторами: фронты clk_pix совпадают с фронтами clk_x5.
    CLKDIV #(
        .DIV_MODE ("5"),
        .GSREN    ("false")
    ) clkdiv0 (
        .HCLKIN (clk_x5),
        .RESETN (lock),              // пока нет LOCK — делитель стоит
        .CALIB  (1'b0),
        .CLKOUT (clk_pix)
    );
endmodule
