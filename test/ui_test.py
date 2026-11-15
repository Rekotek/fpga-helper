# Проверка интерфейса в браузере (Playwright + Chrome) на собранном сайте:
#   npm run docs:build && npx vitepress preview docs --port 4173 &  python3 test/ui_test.py
# Калькуляторы: ввод → вывод на странице совпадает с числами уроков;
# pll.v со страницы сохраняется в файл для сборки (test/ui_pll.v);
# LUT-конструктор: клики по ячейкам → строка INIT; симулятор вентилей: таблицы истинности;
# ошибки JavaScript в консоли — на всех страницах.
import json, re, sys
from playwright.sync_api import sync_playwright

BASE = "http://localhost:4173"
fails, passes = [], 0

def eq(name, got, want):
    global passes
    if got == want: passes += 1
    else: fails.append(f"{name}: получили {got!r}, ждали {want!r}")

def num(s):  # «13 499 999» → 13499999
    return int(re.sub(r"[^\d-]", "", s.split("(")[0]))

with sync_playwright() as p:
    b = p.chromium.launch(executable_path="/usr/bin/google-chrome")
    pg = b.new_page(viewport={"width": 1440, "height": 1000})
    errors = []
    pg.on("pageerror", lambda e: errors.append(f"pageerror: {e}"))
    pg.on("console", lambda m: errors.append(f"console.{m.type}: {m.text}") if m.type == "error" else None)

    pg.goto(BASE + "/tools/calculators"); pg.wait_for_timeout(800)
    calcs = pg.locator(".calc")
    eq("калькуляторов на странице", calcs.count(), 5)
    D, U, W, P, N = (calcs.nth(i) for i in range(5))
    r = lambda c, k: c.locator(f'[data-r="{k}"]').first.inner_text()

    # --- Делитель
    D.locator('[data-t="hz"]').fill("2"); pg.wait_for_timeout(100)
    eq("делитель 2 Гц LAST", num(r(D, "last")), 13499999); eq("делитель 2 Гц бит", num(r(D, "bits")), 24)
    D.locator('[data-t="hz"]').fill("100"); pg.wait_for_timeout(100)
    eq("делитель 100 Гц LAST", num(r(D, "last")), 269999); eq("бит", num(r(D, "bits")), 19)
    D.locator('[data-t="mode"]').select_option("time"); D.locator('[data-t="amount"]').fill("300"); D.locator('[data-t="unit"]').select_option("us"); pg.wait_for_timeout(100)
    eq("пауза 300 мкс тактов", num(r(D, "ticks")), 8100); eq("пауза LAST", num(r(D, "last")), 8099); eq("пауза бит", num(r(D, "bits")), 13)

    # --- UART
    U.locator('[data-t="baud"]').fill("115200"); pg.wait_for_timeout(100)
    eq("UART BIT_LAST", num(r(U, "bitLast")), 233); eq("UART HALF_LAST", num(r(U, "halfLast")), 116); eq("UART бит", num(r(U, "bits")), 8)
    eq("UART ошибка", r(U, "err").split(" %")[0].strip(), "+0,16")
    U.locator('[data-t="clk"]').fill("74250000"); pg.wait_for_timeout(100)
    eq("UART от clk_pix BIT_LAST", num(r(U, "bitLast")), 643)

    # --- WS2812
    eq("WS T0H", num(r(W, "t0h")), 9); eq("WS T1H", num(r(W, "t1h")), 21); eq("WS BIT_LAST", num(r(W, "bitLast")), 34)
    eq("WS RES_LAST", num(r(W, "resLast")), 8099); eq("WS бит", num(r(W, "divBits")), 13)
    eq("WS допуски", [r(W, k)[0] for k in ("c0", "c1", "cr")], ["✓", "✓", "✓"])
    W.locator('[data-t="clk"]').fill("1000"); pg.wait_for_timeout(100)
    eq("WS при 1 кГц — ошибка", W.locator(".calc-err").count() > 0, True)

    # --- PLL
    P.locator('[data-t="want"]').fill("81"); pg.wait_for_timeout(300)
    row = P.locator('[data-r="row"]').first.locator("td").all_inner_texts()
    eq("PLL 81", row[:5] + row[6:], ["81", "точно", "0", "2", "8", "648"])
    P.locator('[data-t="want"]').fill("371.25"); pg.wait_for_timeout(300)
    row = P.locator('[data-r="row"]').first.locator("td").all_inner_texts()
    eq("PLL 371,25", row[2:5], ["3", "54", "2"])
    P.locator('[data-t="want"]').fill("27.648"); P.locator('[data-t="sdiv"]').check(); pg.wait_for_timeout(400)
    row = P.locator('[data-r="row"]').first.locator("td").all_inner_texts()
    eq("PLL 48 кГц", row[2:6], ["2", "42", "2", "14"])
    P.locator('[data-t="sdiv"]').uncheck(); P.locator('[data-t="want"]').fill("74.25"); pg.wait_for_timeout(300)
    open("test/ui_pll.v", "w").write(P.locator('[data-r="code"]').inner_text())
    # 9K: пределы GW1NR-9 (CLKOUT до 600 МГц), DEVICE и вывод такта
    P.locator('[data-t="board"]').select_option("9k"); P.locator('[data-t="want"]').fill("625"); pg.wait_for_timeout(300)
    row = P.locator('[data-r="row"]').first.locator("td").all_inner_texts()
    eq("PLL 9K 625 → не выше 600", float(row[0].replace(",", ".").replace(" ", "")) <= 600, True)
    code9 = P.locator('[data-r="code"]').inner_text()
    eq("PLL 9K DEVICE", '"GW1NR-9C"' in code9 and "вывод 52" in code9, True)
    P.locator('[data-t="board"]').select_option("20k"); pg.wait_for_timeout(200)

    # --- Числа
    N.locator('[data-t="num"]').fill("-1000"); N.locator('[data-t="width"]').fill("16"); pg.wait_for_timeout(100)
    eq("-1000 hex", r(N, "hex"), "FC18"); eq("-1000 со знаком", r(N, "s"), "-1000"); eq("-1000 без знака", r(N, "u"), "64536")
    N.locator('[data-t="num"]').fill("5"); N.locator('[data-t="width"]').fill("2"); pg.wait_for_timeout(100)
    eq("2'd5 не помещается", N.locator('[data-r="nofit"]').count(), 1); eq("2'd5 → 1", r(N, "u"), "1")
    N.locator('[data-t="num"]').fill("8'hC8"); N.locator('[data-t="width"]').fill("0"); pg.wait_for_timeout(100)
    eq("8'hC8 бин", r(N, "bin"), "1100_1000"); eq("8'hC8 дес", r(N, "u"), "200")

    # --- LUT-конструктор (во встроенном окне)
    pg.goto(BASE + "/board/lut"); pg.wait_for_timeout(1500)
    f = pg.frame_locator("iframe")
    def program(task_label, cells):
        f.locator("#task").select_option(label=task_label); pg.wait_for_timeout(100)
        for c in cells: f.locator(f'g.cell[aria-label^="Ячейка {c},"]').click()
        f.locator("#check").click(); pg.wait_for_timeout(100)
        init = f.locator("#init").inner_text().split("\n")[0].split()[-1]
        return init, f.locator("#prog-msg").inner_text()
    init, msg = program("AND двух входов", [3]);              eq("LUT AND INIT", init, "4'1000"); eq("LUT AND проверка", msg.startswith("Верно"), True)
    init, msg = program("Ровно две из четырёх", [3, 5, 6, 9, 10, 12]); eq("LUT 2из4 INIT", init, "16'0001011001101000"); eq("LUT 2из4 проверка", msg.startswith("Верно"), True)
    init, msg = program("Кодовый замок 0101", [5]);           eq("LUT замок INIT", init, "16'0000000000100000"); eq("LUT замок проверка", msg.startswith("Верно"), True)
    init, msg = program("XOR двух входов", [1]);              eq("LUT XOR неполный — ошибка", msg.startswith("Ошибок: 1"), True)
    f.locator("#inv").check(); pg.wait_for_timeout(100)
    eq("LUT замок с ~", (program("Кодовый замок 0101", [5])[0]), "16'1111111111011111")
    json.dump({"and2": "1000", "two4": "0001011001101000", "lock": "0000000000100000"}, open("test/ui_lut.json", "w"))

    # --- Симулятор вентилей
    pg.goto(BASE + "/verilog/gates"); pg.wait_for_timeout(1500)
    g = pg.frame_locator("iframe")
    TRUTH = {"AND": "0001", "OR": "0111", "XOR": "0110", "NAND": "1110", "NOR": "1000"}
    for name, want in TRUTH.items():
        g.locator(f'#gates button[data-gate="{name}"]').click()
        g.locator("#fillTable").click(); pg.wait_for_timeout(100)
        ys = "".join(t.strip() for t in g.locator("#tbody td.y").all_inner_texts())
        eq(f"вентиль {name}", ys, want)
    g.locator('#gates button[data-gate="NOT"]').click(); g.locator("#fillTable").click(); pg.wait_for_timeout(100)
    eq("вентиль NOT", "".join(t.strip() for t in g.locator("#tbody td.y").all_inner_texts()), "10")
    g.locator('#gates button[data-gate="AND"]').click(); g.locator("#swA").click(); g.locator("#swB").click(); pg.wait_for_timeout(100)
    eq("AND 1,1 → лампа", "y=1" in g.locator("#circuit").get_attribute("aria-label"), True)
    g.locator("#modeQuiz").click(); pg.wait_for_timeout(100)
    eq("викторина: вентиль скрыт", g.locator("#code").inner_text().strip(), "assign y = ???;")

    # --- Распиновка после переименования компонента
    pg.goto(BASE + "/board/pinout"); pg.wait_for_timeout(1500)
    eq("распиновка: строк гребёнок", pg.frame_locator("iframe").locator(".row").count(), 40)

    # --- Тёмная тема: встроенные окна получают data-theme
    d = b.new_page(viewport={"width": 1440, "height": 1000}, color_scheme="dark")
    d.on("pageerror", lambda e: errors.append(f"pageerror(dark): {e}"))
    for u, shot in (("/verilog/gates", "dark_gates"), ("/board/lut", "dark_lut"), ("/tools/calculators", "dark_calc")):
        d.goto(BASE + u); d.wait_for_timeout(1500)
        if u != "/tools/calculators":
            eq(f"тёмная тема {u}", d.frames[1].evaluate("document.documentElement.dataset.theme"), "dark")
        d.screenshot(path=f"/tmp/shots/{shot}.png")
    pg.goto(BASE + "/tools/calculators"); pg.wait_for_timeout(500); pg.screenshot(path="/tmp/shots/light_calc.png", full_page=True)

    eq("ошибки JavaScript", errors, [])
    b.close()

print(f"UI-проверок: {passes + len(fails)}, ошибок: {len(fails)}")
for x in fails: print("ОШИБКА", x)
sys.exit(1 if fails else 0)
