<script setup>
import { ref, computed } from 'vue'
import { uart, fmtNum } from './calc.js'

const clk = ref(27_000_000)
const baud = ref(115200)
const BAUDS = [9600, 19200, 38400, 57600, 115200, 230400, 460800, 921600, 1000000]
const r = computed(() => {
  const c = Number(clk.value), b = Number(baud.value)
  if (!(c > 0) || !(b > 0)) return { ok: false, reason: 'Введите частоту и скорость.' }
  return uart(c, b)
})
const n = x => fmtNum(x)
const level = computed(() => {
  if (!r.value.ok) return ''
  const e = Math.abs(r.value.errorPct)
  return e <= 1 ? 'ok' : e <= 2 ? 'warn' : 'bad'
})
</script>

<template>
  <div class="calc">
    <div class="calc-row">
      <label><span>Такт <code>CLK_HZ</code>, Гц</span><input v-model.number="clk" type="number" min="1" step="1" data-t="clk"></label>
      <label><span>Скорость <code>BAUD</code></span>
        <input v-model.number="baud" type="number" min="1" step="1" list="bauds" data-t="baud">
        <datalist id="bauds"><option v-for="b in BAUDS" :key="b" :value="b" /></datalist>
      </label>
    </div>
    <div v-if="r.ok" class="calc-out">
      <table><tbody>
        <tr><td>Тактов на бит <code>CLK_HZ / BAUD</code></td><td data-r="bit">{{ n(r.bit) }}</td></tr>
        <tr><td><code>BIT_LAST</code></td><td data-r="bitLast"><b>{{ n(r.bitLast) }}</b></td></tr>
        <tr><td><code>HALF_LAST</code> (середина бита, приёмник)</td><td data-r="halfLast"><b>{{ n(r.halfLast) }}</b></td></tr>
        <tr><td>Бит таймера <code>div</code></td><td data-r="bits"><b>{{ r.bits }}</b></td></tr>
        <tr><td>Настоящая скорость</td><td data-r="real">{{ n(Math.round(r.realBaud)) }} бод</td></tr>
        <tr><td>Ошибка скорости</td><td data-r="err" :class="level">{{ (r.errorPct > 0 ? '+' : '') + r.errorPct.toFixed(2).replace('.', ',').replace('-', '−') }} %
          <span v-if="level === 'ok'">— хорошо</span>
          <span v-else-if="level === 'warn'">— на грани</span>
          <span v-else>— слишком много, байты будут ломаться</span></td></tr>
      </tbody></table>
      <p class="calc-note">Кадр 8N1 — 10 бит. Ошибки накапливаются к стоп-биту: суммарное расхождение двух сторон не должно превышать примерно половину бита на кадр. Обычно держат ошибку каждой стороны в пределах 1–2 %.</p>
    </div>
    <p v-else class="calc-err">{{ r.reason }}</p>
  </div>
</template>
