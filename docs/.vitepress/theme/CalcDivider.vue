<script setup>
import { ref, computed } from 'vue'
import { divider, fmtNum } from './calc.js'

const clk = ref(27_000_000)
const mode = ref('hz')          // 'hz' — N раз в секунду, 'time' — длительность
const hz = ref(2)
const amount = ref(10)
const unit = ref('ms')
const UNITS = { s: 1, ms: 1e-3, us: 1e-6, ns: 1e-9 }

const r = computed(() => {
  const c = Number(clk.value)
  if (!(c > 0)) return { ok: false, reason: 'Введите частоту такта.' }
  if (mode.value === 'hz') {
    const h = Number(hz.value)
    if (!(h > 0) || !Number.isInteger(h)) return { ok: false, reason: 'Частота события — целое число Гц больше нуля.' }
    return divider(c, { hz: h })
  }
  const t = Number(amount.value) * UNITS[unit.value]
  if (!(t > 0)) return { ok: false, reason: 'Введите длительность.' }
  return divider(c, { seconds: t })
})
const p6 = x => String(+x.toPrecision(6)).replace('.', ',')
const fmtTime = s => s >= 1 ? `${p6(s)} с` : s >= 1e-3 ? `${p6(s * 1e3)} мс` : s >= 1e-6 ? `${p6(s * 1e6)} мкс` : `${p6(s * 1e9)} нс`
const n = x => fmtNum(x)
const code = computed(() => {
  if (!r.value.ok) return ''
  const R = r.value, w = R.bits
  const last = R.expr ? `${R.expr};   // ${n(R.last)}` : `${R.last};   // ${fmtTime(R.realSeconds)}`
  return `localparam integer LAST = ${last}\nreg  [${w - 1}:0] cnt = ${w}'d0;\nwire        tick = (cnt == LAST);\n\nalways @(posedge clk) begin\n    if (tick) cnt <= ${w}'d0;\n    else      cnt <= cnt + 1'b1;\nend`
})
</script>

<template>
  <div class="calc">
    <div class="calc-row">
      <label><span>Такт <code>CLK_HZ</code>, Гц</span><input v-model.number="clk" type="number" min="1" step="1" data-t="clk"></label>
      <label>Задать
        <select v-model="mode" data-t="mode">
          <option value="hz">сколько раз в секунду</option>
          <option value="time">длительность</option>
        </select>
      </label>
      <label v-if="mode === 'hz'">Событий в секунду, Гц <input v-model.number="hz" type="number" min="1" step="1" data-t="hz"></label>
      <template v-else>
        <label>Длительность <input v-model.number="amount" type="number" min="0" step="any" data-t="amount"></label>
        <label>Единицы
          <select v-model="unit" data-t="unit"><option value="s">с</option><option value="ms">мс</option><option value="us">мкс</option><option value="ns">нс</option></select>
        </label>
      </template>
    </div>
    <div v-if="r.ok" class="calc-out">
      <table><tbody>
        <tr><td>Тактов на событие</td><td data-r="ticks">{{ n(r.ticks) }}</td></tr>
        <tr><td><code>LAST</code> (счёт с нуля)</td><td data-r="last"><b>{{ n(r.last) }}</b></td></tr>
        <tr><td>Бит счётчика</td><td data-r="bits"><b>{{ r.bits }}</b> (2<sup>{{ r.bits }}</sup> = {{ n(2 ** r.bits) }} &gt; {{ n(r.last) }})</td></tr>
        <tr><td>Получится на самом деле</td><td data-r="real">{{ fmtTime(r.realSeconds) }} · {{ String(+r.realHz.toPrecision(7)).replace('.', ',') }} Гц</td></tr>
        <tr><td>Отличие от заданного</td><td data-r="err" :class="{ warn: Math.abs(r.errorPct) > 1 }">{{ r.errorPct === 0 ? 'точно' : (r.errorPct > 0 ? '+' : '') + r.errorPct.toFixed(4).replace('.', ',').replace('-', '−') + ' %' }}</td></tr>
      </tbody></table>
      <div class="language-verilog vp-adaptive-theme"><pre><code>{{ code }}</code></pre></div>
    </div>
    <p v-else class="calc-err">{{ r.reason }}</p>
  </div>
</template>
