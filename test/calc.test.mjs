// Проверка калькуляторов: числа уроков, перебор PLL против pll_search.py, формулы против Verilog (Icarus).
// Запуск из корня репозитория: node test/calc.test.mjs
import { divider, uart, ws2812, pllSearch, pllVerilog, numberViews, parseNumber, bitsFor, idiv } from '../docs/.vitepress/theme/calc.js'
import { execSync } from 'node:child_process'
import { writeFileSync, mkdtempSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'

let fails = 0, passes = 0
const eq = (name, got, want) => {
  const ok = typeof want === 'number' && !Number.isInteger(want) ? Math.abs(got - want) < 1e-6 * Math.max(1, Math.abs(want)) : got === want
  if (ok) passes++
  else { fails++; console.log(`ОШИБКА ${name}: получили ${got}, ждали ${want}`) }
}

// ---------- 1. Числа из уроков ----------
let d = divider(27e6, { hz: 2 }); eq('blink LAST', d.last, 13_499_999); eq('blink бит', d.bits, 24)
d = divider(27e6, { hz: 1 }); eq('1 с LAST', d.last, 26_999_999); eq('1 с бит', d.bits, 25)
d = divider(27e6, { hz: 100 }); eq('10 мс LAST', d.last, 269_999); eq('10 мс бит', d.bits, 19)
d = divider(27e6, { hz: 1000 }); eq('1 мс LAST', d.last, 26_999); eq('1 мс бит', d.bits, 15)
d = divider(27e6, { seconds: 0.01 }); eq('10 мс через секунды', d.last, 269_999)
d = divider(27e6, { hz: 256 }); eq('STEP_HZ 256 (урок 10)', d.last, 105_467); eq('… бит', d.bits, 17)
let u = uart(27e6, 115200); eq('UART BIT_LAST', u.bitLast, 233); eq('UART HALF_LAST', u.halfLast, 116); eq('UART бит', u.bits, 8)
eq('UART реальная скорость', Math.round(u.realBaud), 115385)
let w = ws2812(27e6); eq('T0H', w.t0h, 9); eq('T1H', w.t1h, 21); eq('BIT_LAST', w.bitLast, 34); eq('RES_LAST', w.resLast, 8099); eq('div бит', w.divBits, 13)
eq('T0H нс', Math.round(w.t0hNs), 333); eq('T1H нс', Math.round(w.t1hNs), 778)
eq('WS2812 в допусках', w.checks.t0h && w.checks.t1h && w.checks.reset, true)
eq('WS2812 при 1 кГц', ws2812(1000).ok, false)
let p = pllSearch(27, 81).best; eq('PLL 81 IDIV', p.IDIV_SEL, 0); eq('PLL 81 FBDIV', p.FBDIV_SEL, 2); eq('PLL 81 ODIV', p.ODIV_SEL, 8); eq('PLL 81 VCO', p.vco, 648)
p = pllSearch(27, 371.25).best; eq('PLL HDMI IDIV', p.IDIV_SEL, 3); eq('PLL HDMI FBDIV', p.FBDIV_SEL, 54); eq('PLL HDMI ODIV', p.ODIV_SEL, 2); eq('PLL HDMI ppm', p.ppm, 0)
p = pllSearch(27, 3.072 * 9, { useSdiv: true }).best
eq('PLL 48 кГц IDIV', p.IDIV_SEL, 2); eq('FBDIV', p.FBDIV_SEL, 42); eq('ODIV', p.ODIV_SEL, 2); eq('SDIV', p.SDIV, 14); eq('f', Math.round(p.f * 1e6), 27642857)
eq('-1000 в 16 бит', numberViews(-1000n, 16).hex, 'FC18')
eq('200', numberViews(200n, 8).vHex, "8'hC8"); eq('200 бин', numberViews(200n, 8).bin, '1100_1000')
eq("2'd5 не влезает", numberViews(5n, 2).fits, false); eq("5 в 2 битах", numberViews(5n, 2).unsigned, '1')
eq('parse 8\'hC8', parseNumber("8'hC8"), 200n); eq('parse 0b1010', parseNumber('0b1010'), 10n); eq('parse -5', parseNumber('-5'), -5n)
eq('bitsFor 0', bitsFor(0), 1); eq('bitsFor 1', bitsFor(1), 1); eq('bitsFor 255', bitsFor(255), 8); eq('bitsFor 256', bitsFor(256), 9)

// ---------- 2. PLL против pll_search.py (H = 1…16) ----------
const py = execSync('python3 test/pll_search.py', { encoding: 'utf8' }).trim().split('\n')
for (let H = 1; H <= 16; H++) {
  const line = py[H - 1]
  const m = line.match(/IDIV_SEL=(\d+) FBDIV_SEL=(\d+) ODIV_SEL=(\d+) SDIV=(\d+)/)
  const r = pllSearch(27, 3.072 * H, { useSdiv: true }).best
  eq(`pll_search H=${H}`, `${r.IDIV_SEL}/${r.FBDIV_SEL}/${r.ODIV_SEL}/${r.SDIV}`, `${m[1]}/${m[2]}/${m[3]}/${m[4]}`)
}

// ---------- 3. Формулы против Verilog: случайные CLK_HZ и BAUD ----------
let seed = 12345
const rnd = (a, b) => { seed = (seed * 1103515245 + 12345) % 2147483648; return a + (seed % (b - a + 1)) }
const cases = []
for (let i = 0; i < 60; i++) {
  const clk = rnd(1, 200) * 1_000_000 + (i % 3 === 0 ? rnd(0, 999_999) : 0)
  const baud = [9600, 19200, 57600, 115200, 230400, 460800, 1_000_000][rnd(0, 6)]
  const hz = rnd(1, 50000)
  cases.push({ clk, baud, hz })
}
const dir = mkdtempSync(join(tmpdir(), 'calc-'))
let v = '`timescale 1ns/1ps\nmodule t;\n'
cases.forEach((c, i) => {
  v += `  localparam integer C${i} = ${c.clk}, B${i} = ${c.baud}, H${i} = ${c.hz};\n`
  v += `  localparam integer M${i} = C${i} / 1_000_000;\n`
  v += `  initial $display("%0d %0d %0d %0d %0d %0d %0d %0d %0d", C${i} / B${i} - 1, C${i} / B${i} / 2 - 1, C${i} / H${i} - 1, M${i} * 350 / 1000, M${i} * 800 / 1000, M${i} * 1300 / 1000 - 1, M${i} * 300 - 1, $clog2(C${i} / H${i} - 1 + 1), $clog2(C${i} / B${i} - 1 + 1));\n`
})
v += 'endmodule\n'
writeFileSync(join(dir, 't.v'), v)
const out = execSync(`iverilog -g2005 -o ${dir}/t.vvp ${dir}/t.v && vvp -n ${dir}/t.vvp`, { encoding: 'utf8' }).trim().split('\n')
cases.forEach((c, i) => {
  const [bl, hl, dl, t0, t1, bt, rs, dbits, ubits] = out[i].split(' ').map(Number)
  const U = uart(c.clk, c.baud), D = divider(c.clk, { hz: c.hz }), W = ws2812(c.clk)
  if (U.ok) { eq(`uart BIT_LAST #${i}`, U.bitLast, bl); eq(`uart HALF_LAST #${i}`, U.halfLast, hl); eq(`uart бит #${i}`, U.bits, Math.max(1, ubits)) }
  if (D.ok) { eq(`divider LAST #${i}`, D.last, dl); eq(`divider бит #${i}`, D.bits, Math.max(1, dbits)) }
  if (W.ok) { eq(`ws T0H #${i}`, W.t0h, t0); eq(`ws T1H #${i}`, W.t1h, t1); eq(`ws BIT_LAST #${i}`, W.bitLast, bt); eq(`ws RES_LAST #${i}`, W.resLast, rs) }
})

// ---------- 4. Все найденные конфигурации PLL в пределах ----------
for (let f = 4; f <= 625; f += 3.7) {
  const r = pllSearch(27, f, { useSdiv: false })
  if (!r.ok) continue
  const c = r.best
  const okLim = c.pfd >= 3 && c.pfd <= 500 && c.vco >= 500 && c.vco <= 1250 && c.clkout > 3.90625 && c.clkout <= 625
  eq(`пределы PLL ${f.toFixed(1)}`, okLim, true)
}
// ---------- 5. Tang Nano 9K: пределы GW1NR-9 C6/I5 (DS117), DEVICE и вывод такта ----------
for (let f = 3.2; f <= 600; f += 3.7) {
  const r = pllSearch(27, f, { useSdiv: false, board: '9k' })
  if (!r.ok) continue
  const c = r.best
  const okLim = c.pfd >= 3 && c.pfd <= 400 && c.vco >= 400 && c.vco <= 1200 && c.clkout > 3.125 && c.clkout <= 600
  eq(`пределы PLL 9K ${f.toFixed(1)}`, okLim, true)
}
p = pllSearch(27, 81, { board: '9k' }).best; eq('9K PLL 81', `${p.IDIV_SEL}/${p.FBDIV_SEL}/${p.ODIV_SEL}`, '0/2/8')
eq('9K PLL 625 нельзя', pllSearch(27, 625, { board: '9k' }).best.f <= 600, true)
eq('20K PLL выше 600 можно', pllSearch(27, 625).best.f > 600, true)
const v9 = pllVerilog(pllSearch(27, 81, { board: '9k' }).best, 27, '9k')
eq('9K DEVICE', v9.includes('.DEVICE       ("GW1NR-9C")'), true); eq('9K вывод 52', v9.includes('вывод 52 (Tang Nano 9K)'), true)
eq('20K без изменений', pllVerilog(pllSearch(27, 81).best).includes('// 27 МГц, вывод 4\n'), true)
writeFileSync(join(dir, 'pll_example.v'), pllVerilog(pllSearch(27, 81).best))

console.log(`Проверок: ${passes + fails}, ошибок: ${fails}`)
process.exit(fails ? 1 : 0)
