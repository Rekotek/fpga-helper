<script setup>
import { ref, computed } from 'vue'
import { parseNumber, numberViews } from './calc.js'

const text = ref('200')
const width = ref(8)
const r = computed(() => {
  const v = parseNumber(text.value)
  if (v === null) return { ok: false, reason: 'Не понимаю число. Примеры: 200, -1000, 0xC8, 0b1010, 8\'hC8.' }
  const w = Number(width.value)
  if (!(w >= 0 && w <= 64 && Number.isInteger(w))) return { ok: false, reason: 'Ширина — от 1 до 64 бит (0 — сколько нужно).' }
  return { ok: true, ...numberViews(v, w) }
})
</script>

<template>
  <div class="calc">
    <div class="calc-row">
      <label>Число <input v-model="text" type="text" spellcheck="false" data-t="num"></label>
      <label>Ширина, бит (0 — сколько нужно) <input v-model.number="width" type="number" min="0" max="64" step="1" data-t="width"></label>
    </div>
    <div v-if="r.ok" class="calc-out">
      <p v-if="!r.fits" class="calc-err" data-r="nofit">Не помещается в {{ r.width }} бит: нужно {{ r.need }}. Verilog молча обрежет старшие биты, останется {{ r.unsigned }}.</p>
      <table><tbody>
        <tr><td>Двоичное</td><td data-r="bin"><code>{{ r.bin }}</code></td></tr>
        <tr><td>Шестнадцатеричное</td><td data-r="hex"><code>{{ r.hex }}</code></td></tr>
        <tr><td>Без знака</td><td data-r="u">{{ r.unsigned }}</td></tr>
        <tr><td>Со знаком (дополнительный код)</td><td data-r="s">{{ r.signed }}</td></tr>
        <tr><td>Бит нужно</td><td data-r="need">{{ r.need }}</td></tr>
        <tr><td>В Verilog</td><td data-r="v"><code>{{ r.vDec }}</code> · <code>{{ r.vHex }}</code> · <code>{{ r.vBin }}</code></td></tr>
      </tbody></table>
    </div>
    <p v-else class="calc-err">{{ r.reason }}</p>
  </div>
</template>
