<script setup>
import { ref, computed } from 'vue'
import { ws2812, WS_V5, fmtNum } from './calc.js'

const clk = ref(27_000_000)
const r = computed(() => {
  const c = Number(clk.value)
  if (!(c > 0)) return { ok: false, reason: 'Введите частоту такта.' }
  return ws2812(c)
})
const n = x => fmtNum(x)
const mark = ok => (ok ? '✓' : '✗')
</script>

<template>
  <div class="calc">
    <div class="calc-row">
      <label><span>Такт <code>CLK_HZ</code>, Гц</span><input v-model.number="clk" type="number" min="1" step="1000000" data-t="clk"></label>
    </div>
    <div v-if="r.ok" class="calc-out">
      <p v-if="!r.checks.multiple" class="calc-err">CLK_HZ не кратна 1 МГц: <code>MHZ = {{ r.mhz }}</code> округлено вниз, длительности будут неточными.</p>
      <table><tbody>
        <tr><th>Параметр</th><th>Тактов</th><th>Время</th><th>Допуск V5</th></tr>
        <tr><td><code>T0H</code> — «0»</td><td data-r="t0h">{{ r.t0h }}</td><td>{{ r.t0hNs.toFixed(0) }} нс</td>
          <td :class="r.checks.t0h ? 'ok' : 'bad'" data-r="c0">{{ mark(r.checks.t0h) }} {{ WS_V5.t0h[0] }}…{{ WS_V5.t0h[1] }} нс</td></tr>
        <tr><td><code>T1H</code> — «1»</td><td data-r="t1h">{{ r.t1h }}</td><td>{{ r.t1hNs.toFixed(0) }} нс</td>
          <td :class="r.checks.t1h ? 'ok' : 'bad'" data-r="c1">{{ mark(r.checks.t1h) }} {{ WS_V5.t1h[0] }}…{{ WS_V5.t1h[1] }} нс</td></tr>
        <tr><td><code>BIT_LAST</code> — бит</td><td data-r="bitLast">{{ r.bitLast }}</td><td>{{ r.bitNs.toFixed(0) }} нс</td><td></td></tr>
        <tr><td><code>RES_LAST</code> — пауза</td><td data-r="resLast">{{ n(r.resLast) }}</td><td>{{ r.resUs.toFixed(1).replace('.', ',') }} мкс</td>
          <td :class="r.checks.reset ? 'ok' : 'bad'" data-r="cr">{{ mark(r.checks.reset) }} &gt; {{ WS_V5.resetMinUs }} мкс</td></tr>
      </tbody></table>
      <p>Таймеру <code>div</code> нужно <b data-r="divBits">{{ r.divBits }}</b> бит (до {{ n(Math.max(r.bitLast, r.resLast)) }}).</p>
    </div>
    <p v-else class="calc-err">{{ r.reason }}</p>
  </div>
</template>
