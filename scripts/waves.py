#!/usr/bin/env python3
"""Временные диаграммы страницы «Основы» из вывода tb_waves.v.

Использование:
    vvp -n tb_waves.vvp | python3 scripts/waves.py ПАПКА

Пишет ПАПКА/wave_cnt.md и ПАПКА/wave_assign.md — встроенные SVG, которые
страница вставляет через <!--@include: …-->. Цвета — переменные темы VitePress,
поэтому диаграммы читаются и в светлой, и в тёмной теме.
"""
import sys
from html import escape
from pathlib import Path

LABEL_W = 150   # колонка подписей
CYC_W = 52      # ширина одного такта
ROW_H = 34      # высота строки
SIG_H = 18      # размах сигнала внутри строки
PAD = 10

FG = "var(--vp-c-text-1)"
MUTED = "var(--vp-c-text-2)"
GRID = "var(--vp-c-divider)"
ACCENT = "var(--vp-c-brand-1)"


def parse(lines):
    rows = []
    for line in lines:
        p = line.split()
        if p and p[0] == "W":
            k = int(p[1])
            cnt = int(p[2])
            state, a, b, c, d = (int(x) for x in p[3:8])
            rows.append(dict(k=k, cnt=cnt, state=state, a=a, b=b, c=c, d=d))
    rows.sort(key=lambda r: r["k"])
    if not rows or rows[0]["k"] != 0:
        sys.exit("waves.py: нет строк «W 0 …» из tb_waves.v")
    return rows


def edge_x(k):
    """x k-го положительного фронта (k = 1, 2, …)."""
    return LABEL_W + (k - 0.5) * CYC_W


def svg(rows_spec, n_cyc, title):
    """rows_spec: список (подпись, вид, значения, цвет); значения[k] — после k-го фронта."""
    width = LABEL_W + n_cyc * CYC_W + PAD
    height = PAD * 2 + ROW_H * (len(rows_spec) + 1)
    out = [
        f'<svg viewBox="0 0 {width} {height}" width="100%" style="max-width:{width}px" '
        f'role="img" aria-label="{title}" xmlns="http://www.w3.org/2000/svg" '
        f'font-family="var(--vp-font-family-mono)" font-size="13">'
    ]
    top = PAD
    # сетка по фронтам
    for k in range(1, n_cyc + 1):
        x = edge_x(k)
        out.append(f'<line x1="{x}" y1="{top}" x2="{x}" y2="{height - PAD}" '
                   f'stroke="{GRID}" stroke-dasharray="3 3"/>')
    # строка такта
    y_hi, y_lo = top + (ROW_H - SIG_H) / 2, top + (ROW_H + SIG_H) / 2
    out.append(f'<text x="4" y="{top + ROW_H / 2 + 4}" fill="{FG}">clk</text>')
    pts = [(LABEL_W, y_lo)]
    for k in range(1, n_cyc + 1):
        x = edge_x(k)
        pts += [(x, y_lo), (x, y_hi), (x + CYC_W / 2, y_hi), (x + CYC_W / 2, y_lo)]
    pts.append((LABEL_W + n_cyc * CYC_W, y_lo))
    out.append(f'<polyline fill="none" stroke="{FG}" stroke-width="1.5" points="'
               + " ".join(f"{x:g},{y:g}" for x, y in pts) + '"/>')
    for k in range(1, n_cyc + 1):
        out.append(f'<text x="{edge_x(k) + 3}" y="{top + 2}" fill="{MUTED}" font-size="10">{k}</text>')

    for i, (label, kind, vals, color) in enumerate(rows_spec, start=1):
        y0 = top + ROW_H * i
        y_hi, y_lo = y0 + (ROW_H - SIG_H) / 2, y0 + (ROW_H + SIG_H) / 2
        y_mid = y0 + ROW_H / 2
        out.append(f'<text x="4" y="{y_mid + 4}" fill="{color}">{escape(label)}</text>')
        # точки смены значения: начало, затем каждый фронт
        xs = [LABEL_W] + [edge_x(k) for k in range(1, n_cyc + 1)] + [LABEL_W + n_cyc * CYC_W]
        if kind == "bit":
            pts = []
            for k in range(n_cyc + 1):
                y = y_hi if vals[k] else y_lo
                if pts:
                    pts.append((xs[k], pts[-1][1]))
                pts.append((xs[k], y))
            pts.append((xs[-1], pts[-1][1]))
            out.append(f'<polyline fill="none" stroke="{color}" stroke-width="1.5" points="'
                       + " ".join(f"{x:g},{y:g}" for x, y in pts) + '"/>')
        else:  # шина: шестиугольники с числом, новый сегмент только при смене значения
            k = 0
            while k <= n_cyc:
                j = k
                while j + 1 <= n_cyc and vals[j + 1] == vals[k]:
                    j += 1
                xa, xb = xs[k], xs[j + 1]
                s = 4 if k > 0 else 0
                e = 4 if j < n_cyc else 0
                poly = [(xa, y_mid), (xa + s, y_hi), (xb - e, y_hi), (xb, y_mid),
                        (xb - e, y_lo), (xa + s, y_lo)]
                out.append(f'<polygon fill="none" stroke="{color}" stroke-width="1.5" points="'
                           + " ".join(f"{x:g},{y:g}" for x, y in poly) + '"/>')
                out.append(f'<text x="{(xa + xb) / 2:g}" y="{y_mid + 4}" fill="{color}" '
                           f'text-anchor="middle">{vals[k]}</text>')
                k = j + 1
    out.append("</svg>")
    return "\n".join(out) + "\n"


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    rows = parse(sys.stdin)
    folder = Path(sys.argv[1])
    n = len(rows) - 1                     # число фронтов
    cnt = [r["cnt"] for r in rows]
    # вход D счётчика = значение cnt после следующего фронта
    d_in = cnt[1:] + [None]
    n_cnt = n - 1                         # для D нужен следующий отсчёт
    wave_cnt = svg([
        ("вход D (cnt+1)", "bus", d_in[:n_cnt + 1], ACCENT),
        ("cnt (выход Q)", "bus", cnt[:n_cnt + 1], FG),
        ("state", "bit", [r["state"] for r in rows][:n_cnt + 1], FG),
    ], n_cnt, "Временная диаграмма счётчика blink с HALF = 4")
    n_as = 3
    wave_assign = svg([
        ("a  (a <= b)", "bit", [r["a"] for r in rows][:n_as + 1], FG),
        ("b  (b <= a)", "bit", [r["b"] for r in rows][:n_as + 1], FG),
        ("c  (c = d)", "bit", [r["c"] for r in rows][:n_as + 1], ACCENT),
        ("d  (d = c)", "bit", [r["d"] for r in rows][:n_as + 1], ACCENT),
    ], n_as, "Неблокирующее и блокирующее присваивание по тактам")
    (folder / "wave_cnt.md").write_text(wave_cnt, encoding="utf-8")
    (folder / "wave_assign.md").write_text(wave_assign, encoding="utf-8")


if __name__ == "__main__":
    main()
