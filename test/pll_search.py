# Копия course/code/lesson12_i2s48/pll_search.py (урок 12) — эталон для test/calc.test.mjs.
ODIVS = [2, 4, 8, 16, 32, 48, 64, 80, 96, 112, 128]
FIN = 27.0

for H in range(1, 17):
    want = 3.072 * H
    best = None
    for idiv in range(1, 65):                       # IDIV = IDIV_SEL + 1
        if FIN / idiv < 3.0:                        # PFD не ниже 3 МГц
            continue
        for fbdiv in range(1, 65):                  # FBDIV = FBDIV_SEL + 1
            clkout = FIN * fbdiv / idiv
            if not (3.90625 < clkout <= 625.0):
                continue
            odiv = [o for o in ODIVS if 500.0 <= clkout * o <= 1250.0]
            if not odiv:
                continue
            for sdiv in [1] + list(range(2, 129, 2)):   # 1 — берём CLKOUT, иначе CLKOUTD
                f = clkout / sdiv
                ppm = (f / want - 1.0) * 1e6
                if best is None or abs(ppm) < abs(best[0]):
                    best = (ppm, idiv - 1, fbdiv - 1, odiv[0], sdiv, f)
    ppm, isel, fsel, odiv, sdiv, f = best
    print(f"H={H:2d}: нужно {want:7.3f} МГц, rPLL {f:10.6f} МГц ({ppm:+7.1f} ppm), "
          f"IDIV_SEL={isel} FBDIV_SEL={fsel} ODIV_SEL={odiv} SDIV={sdiv}, "
          f"fs = {f * 1e6 / (64 * H):.0f} Гц")
