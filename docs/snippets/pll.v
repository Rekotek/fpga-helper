// Урок 12: блок PLL (rPLL Gowin) — из 27 МГц делает 81 МГц.
// f_CLKOUT = 27 МГц × (FBDIV_SEL + 1) / (IDIV_SEL + 1) = 27 × 3 / 1 = 81 МГц.
// Частоту ГУН задаёт ODIV_SEL: f_VCO = f_CLKOUT × ODIV_SEL = 81 × 8 = 648 МГц.
// Допустимо (GW2AR-18 C8/I7, даташит DS226): PFD 3…500, VCO 500…1250, CLKOUT 3,9…625 МГц.
// Только для сборки: в симуляции вместо этого файла — pll_sim.v.
module pll (
    input  wire clkin,          // 27 МГц, вывод 4
    output wire clkout,         // 81 МГц — новый такт
    output wire lock            // 1 — PLL захватил частоту, clkout можно брать
);
    rPLL #(
        .FCLKIN       ("27"),        // входная частота, МГц
        .IDIV_SEL     (0),           // IDIV = 1: на фазовый детектор 27 / 1 = 27 МГц
        .FBDIV_SEL    (2),           // FBDIV = 3: CLKOUT = 27 × 3 / 1 = 81 МГц
        .ODIV_SEL     (8),           // ГУН = 81 × 8 = 648 МГц
        .DYN_SDIV_SEL (2),           // делитель CLKOUTD (здесь не нужен)
        .DEVICE       ("GW2AR-18C")
    ) rpll0 (
        .CLKIN    (clkin),
        .CLKOUT   (clkout),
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
endmodule
