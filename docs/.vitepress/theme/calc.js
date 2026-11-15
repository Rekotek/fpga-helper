// Расчёты для калькуляторов справочника. Чистые функции без DOM:
// их проверяет test/calc.test.mjs (числа уроков, сравнение с Verilog и с pll_search.py).
// Целочисленное деление — как в Verilog (отбрасывание дробной части).

/** Целая часть деления, как `/` в Verilog для положительных integer. */
export const idiv = (a, b) => Math.trunc(a / b)

/** Сколько бит нужно, чтобы хранить числа 0..max (как $clog2(max + 1)); минимум 1. */
export function bitsFor(max) {
  max = Math.trunc(max)
  if (max < 1) return 1
  return Math.floor(Math.log2(max)) + 1
}

/**
 * Делитель: сколько тактов на событие.
 * Вариант 1 — частота события hz (тиков в секунду): N = CLK_HZ / HZ (целое деление), как в курсе.
 * Вариант 2 — длительность seconds: N = round(CLK_HZ × T).
 */
export function divider(clkHz, { hz, seconds }) {
  let n, expr
  if (hz) {
    n = idiv(clkHz, hz)
    expr = `CLK_HZ / ${hz} - 1`
  } else {
    n = Math.round(clkHz * seconds)
    expr = null
  }
  if (n < 1) return { ok: false, reason: 'Событие чаще, чем такт: так нельзя.' }
  const last = n - 1
  const realSeconds = n / clkHz
  const wantSeconds = hz ? 1 / hz : seconds
  return {
    ok: true,
    ticks: n,
    last,
    bits: bitsFor(last),
    realSeconds,
    realHz: clkHz / n,
    errorPct: (realSeconds / wantSeconds - 1) * 100,
    expr,
  }
}

/** UART: как в uart_tx.v / uart_rx.v курса. */
export function uart(clkHz, baud) {
  const bit = idiv(clkHz, baud)
  if (bit < 4) return { ok: false, reason: 'Слишком мало тактов на бит.' }
  const bitLast = bit - 1
  const halfLast = idiv(bit, 2) - 1
  const realBaud = clkHz / bit
  const errorPct = (realBaud / baud - 1) * 100
  return { ok: true, bit, bitLast, halfLast, bits: bitsFor(bitLast), realBaud, errorPct }
}

/** Допуски WS2812B V5 (даташит Worldsemi): T0H 220…380 нс, T1H 580…1000 нс, reset > 280 мкс. */
export const WS_V5 = { t0h: [220, 380], t1h: [580, 1000], resetMinUs: 280 }

/** WS2812: формулы ws2812_tx.v курса (CLK_HZ должна быть кратна 1 МГц). */
export function ws2812(clkHz) {
  const mhz = idiv(clkHz, 1_000_000)
  if (mhz < 1) return { ok: false, reason: 'CLK_HZ меньше 1 МГц: MHZ = 0, импульсов не будет.' }
  const t0h = idiv(mhz * 350, 1000)
  const t1h = idiv(mhz * 800, 1000)
  const bitLast = idiv(mhz * 1300, 1000) - 1
  const resLast = mhz * 300 - 1
  const ns = t => (t * 1e9) / clkHz
  const t0hNs = ns(t0h), t1hNs = ns(t1h), bitNs = ns(bitLast + 1), resUs = ns(resLast + 1) / 1000
  const checks = {
    t0h: t0hNs >= WS_V5.t0h[0] && t0hNs <= WS_V5.t0h[1],
    t1h: t1hNs >= WS_V5.t1h[0] && t1hNs <= WS_V5.t1h[1],
    reset: resUs > WS_V5.resetMinUs,
    multiple: clkHz % 1_000_000 === 0,
  }
  return {
    ok: true, mhz, t0h, t1h, bitLast, resLast,
    t0hNs, t1hNs, bitNs, resUs,
    divBits: bitsFor(Math.max(bitLast, resLast)),
    checks,
  }
}

/** Делители выхода rPLL (ODIV_SEL), как в pll_search.py урока 12. */
export const ODIVS = [2, 4, 8, 16, 32, 48, 64, 80, 96, 112, 128]
/** Пределы GW2AR-18 C8/I7, даташит DS226 (как в курсе): МГц. */
export const PLL_LIMITS = { pfdMin: 3, pfdMax: 500, vcoMin: 500, vcoMax: 1250, outMin: 3.90625, outMax: 625 }
/**
 * Платы для калькулятора PLL. 9K: GW1NR-9 C6/I5, даташит DS117-2.9.3E, «PLL Switching Characteristics»;
 * DEVICE "GW1NR-9C" — как в примерах apicula (pll/GW1N-9C-dyn.vh). Такт 27 МГц: 20K — вывод 4, 9K — вывод 52.
 */
export const PLL_BOARDS = {
  '20k': { name: 'Tang Nano 20K', chip: 'GW2AR-18 C8/I7', doc: 'DS226', device: 'GW2AR-18C', clkPin: 4, limits: PLL_LIMITS },
  '9k':  { name: 'Tang Nano 9K',  chip: 'GW1NR-9 C6/I5',  doc: 'DS117', device: 'GW1NR-9C',  clkPin: 52,
           limits: { pfdMin: 3, pfdMax: 400, vcoMin: 400, vcoMax: 1200, outMin: 3.125, outMax: 600 } },
}

/**
 * Перебор rPLL. fin, want — МГц. useSdiv — разрешить выход CLKOUTD (делитель SDIV 2…128, чётный).
 * Порядок перебора и выбор лучшего — как в pll_search.py: idiv↑, fbdiv↑, sdiv↑, первый допустимый ODIV;
 * лучший — строго меньшая |ошибка|. Возвращает лучший и до `top` других разных вариантов.
 * board — '20k' (по умолчанию) или '9k': у плат разные пределы PFD/VCO/CLKOUT.
 */
export function pllSearch(fin, want, { useSdiv = false, top = 5, board = '20k' } = {}) {
  const L = PLL_BOARDS[board].limits
  const all = []
  let best = null
  const sdivs = useSdiv ? [1, ...Array.from({ length: 64 }, (_, i) => 2 * (i + 1))] : [1]
  for (let idv = 1; idv <= 64; idv++) {
    const pfd = fin / idv
    if (pfd < L.pfdMin || pfd > L.pfdMax) continue
    for (let fb = 1; fb <= 64; fb++) {
      const clkout = (fin * fb) / idv
      if (!(clkout > L.outMin && clkout <= L.outMax)) continue
      const odivs = ODIVS.filter(o => clkout * o >= L.vcoMin && clkout * o <= L.vcoMax)
      if (!odivs.length) continue
      for (const sd of sdivs) {
        const f = clkout / sd
        const ppm = (f / want - 1) * 1e6
        const cand = {
          f, ppm, IDIV_SEL: idv - 1, FBDIV_SEL: fb - 1, ODIV_SEL: odivs[0], SDIV: sd,
          pfd, clkout, vco: clkout * odivs[0],
        }
        all.push(cand)
        if (best === null || Math.abs(ppm) < Math.abs(best.ppm)) best = cand
      }
    }
  }
  if (!best) return { ok: false, reason: 'Нет допустимых делителей.' }
  // Другие варианты: уникальные частоты, ближайшие к нужной.
  const seen = new Set()
  const others = all
    .slice()
    .sort((a, b) => Math.abs(a.ppm) - Math.abs(b.ppm) || a.IDIV_SEL - b.IDIV_SEL || a.FBDIV_SEL - b.FBDIV_SEL)
    .filter(c => {
      const k = `${c.f.toFixed(6)}|${c.SDIV > 1}`
      if (seen.has(k)) return false
      seen.add(k)
      return true
    })
    .slice(0, top)
  return { ok: true, best, others }
}

/** Текст модуля pll.v для найденных делителей (тот же вид, что в уроке 12). */
export function pllVerilog(c, fin = 27, board = '20k') {
  const B = PLL_BOARDS[board]
  const out = c.SDIV > 1 ? 'CLKOUTD' : 'CLKOUT'
  const sdiv = c.SDIV > 1 ? c.SDIV : 2
  const fmt = x => x.toFixed(6).replace(/\.?0+$/, '')
  const lines = [
    `// rPLL: ${fmt(fin)} МГц → ${fmt(c.f)} МГц (${out}). Подобрано калькулятором справочника.`,
    `// CLKOUT = ${fmt(fin)} × ${c.FBDIV_SEL + 1} / ${c.IDIV_SEL + 1} = ${fmt(c.clkout)} МГц; VCO = CLKOUT × ${c.ODIV_SEL} = ${fmt(c.vco)} МГц; PFD = ${fmt(c.pfd)} МГц.`,
    c.SDIV > 1 ? `// CLKOUTD = CLKOUT / ${c.SDIV} = ${fmt(c.f)} МГц.` : null,
    `module pll (`,
    `    input  wire clkin,          // ${fmt(fin)} МГц, вывод ${B.clkPin}${board === '20k' ? '' : ` (${B.name})`}`,
    `    output wire clkout,         // ${fmt(c.f)} МГц`,
    `    output wire lock            // 1 — частота захвачена`,
    `);`,
    `    rPLL #(`,
    `        .FCLKIN       ("${fmt(fin)}"),`,
    `        .IDIV_SEL     (${c.IDIV_SEL}),`,
    `        .FBDIV_SEL    (${c.FBDIV_SEL}),`,
    `        .ODIV_SEL     (${c.ODIV_SEL}),`,
    `        .DYN_SDIV_SEL (${sdiv}),`,
    `        .DEVICE       ("${B.device}")`,
    `    ) rpll0 (`,
    `        .CLKIN    (clkin),`,
    `        .CLKOUT   (${c.SDIV > 1 ? '' : 'clkout'}),`,
    `        .LOCK     (lock),`,
    `        .CLKOUTP  (),`,
    `        .CLKOUTD  (${c.SDIV > 1 ? 'clkout' : ''}),`,
    `        .CLKOUTD3 (),`,
    `        .RESET    (1'b0),`,
    `        .RESET_P  (1'b0),`,
    `        .CLKFB    (1'b0),`,
    `        .FBDSEL   (6'd0),`,
    `        .IDSEL    (6'd0),`,
    `        .ODSEL    (6'd0),`,
    `        .PSDA     (4'd0),`,
    `        .DUTYDA   (4'd0),`,
    `        .FDLY     (4'd0)`,
    `    );`,
    `endmodule`,
  ]
  return lines.filter(l => l !== null).join('\n')
}

/** Период для .sdc, нс, из частоты в МГц (3 знака, как в курсе: 37.037). */
export const sdcPeriod = mhz => (1000 / mhz).toFixed(3)

/**
 * Число в разных видах. text: "200", "0xC8", "8'hC8", "0b1100_1000", "-5". width — бит (или 0 = сколько нужно).
 */
export function parseNumber(text) {
  let s = String(text).trim().replace(/_/g, '').toLowerCase()
  if (!s) return null
  let neg = false
  if (s.startsWith('-')) { neg = true; s = s.slice(1) }
  let m, v
  if ((m = s.match(/^(\d+)?'([bodh])([0-9a-f]+)$/))) {
    const base = { b: 2, o: 8, d: 10, h: 16 }[m[2]]
    v = parseBig(m[3], base)
  } else if ((m = s.match(/^0x([0-9a-f]+)$/))) v = parseBig(m[1], 16)
  else if ((m = s.match(/^0b([01]+)$/))) v = parseBig(m[1], 2)
  else if (/^\d+$/.test(s)) v = BigInt(s)
  else return null
  if (v === null) return null
  return neg ? -v : v
}
function parseBig(digits, base) {
  const ok = { 2: /^[01]+$/, 8: /^[0-7]+$/, 10: /^\d+$/, 16: /^[0-9a-f]+$/ }[base]
  if (!ok.test(digits)) return null
  let v = 0n
  for (const ch of digits) v = v * BigInt(base) + BigInt(parseInt(ch, 16))
  return v
}

export function numberViews(v, width = 0) {
  // минимальная ширина: беззнаковое — битов в v; отрицательное — в дополнительном коде
  const need = v >= 0n ? Math.max(1, v.toString(2).length) : (-v - 1n).toString(2).length + 1
  const w = width > 0 ? width : need
  const mod = 1n << BigInt(w)
  const u = ((v % mod) + mod) % mod // беззнаковое значение в w битах
  const signed = u >= (mod >> 1n) ? u - mod : u
  const fits = v >= 0n ? v < mod : v >= -(mod >> 1n)
  const bin = u.toString(2).padStart(w, '0')
  const group = s => s.replace(/\B(?=(\d{4})+$)/g, '_')
  return {
    width: w, need, fits,
    unsigned: u.toString(),
    signed: signed.toString(),
    bin: group(bin),
    hex: u.toString(16).toUpperCase().padStart(Math.ceil(w / 4), '0'),
    vDec: `${w}'d${u.toString()}`,
    vHex: `${w}'h${u.toString(16).toUpperCase().padStart(Math.ceil(w / 4), '0')}`,
    vBin: `${w}'b${group(bin)}`,
  }
}

/**
 * Число для показа: разряды через неразрывный пробел, дробная часть через запятую.
 * Своя функция вместо toLocaleString: у Node (сборка страницы) и браузера разные
 * пробелы между разрядами, и Vue ругается на несовпадение при «оживлении» страницы.
 */
export function fmtNum(x, maxFrac = 0) {
  const neg = x < 0
  let s = Math.abs(x).toFixed(maxFrac)
  if (maxFrac > 0) s = s.replace(/\.?0+$/, '')
  let [i, f] = s.split('.')
  i = i.replace(/\B(?=(\d{3})+(?!\d))/g, ' ')
  return (neg ? '−' : '') + i + (f ? ',' + f : '')
}
