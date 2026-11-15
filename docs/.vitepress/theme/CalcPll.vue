<script setup>
import { ref, computed, watch } from 'vue'
import { pllSearch, pllVerilog, sdcPeriod, PLL_BOARDS, fmtNum } from './calc.js'

const board = ref('20k')
const fin = ref(27)
const want = ref(81)
const useSdiv = ref(false)
const pick = ref(0)
const r = computed(() => {
  const f = Number(fin.value), w = Number(want.value)
  if (!(f > 0) || !(w > 0)) return { ok: false, reason: 'Введите частоты.' }
  return pllSearch(f, w, { useSdiv: useSdiv.value, top: 6, board: board.value })
})
watch([fin, want, useSdiv, board], () => { pick.value = 0 })
const cur = computed(() => (r.value.ok ? r.value.others[pick.value] || r.value.best : null))
const fmt = (x, d = 6) => fmtNum(x, d)
const ppmText = p => (Math.abs(p) < 0.05 ? 'точно' : `${p > 0 ? '+' : '−'}${Math.abs(p).toFixed(1).replace('.', ',')} ppm`)
const code = computed(() => (cur.value ? pllVerilog(cur.value, Number(fin.value), board.value) : ''))
const B = computed(() => PLL_BOARDS[board.value])
const L = computed(() => B.value.limits)
const sdc = computed(() => (cur.value ? `create_clock -name clk     -period ${sdcPeriod(Number(fin.value))} [get_ports {clk}]\ncreate_clock -name clk_pll -period ${sdcPeriod(cur.value.f)} [get_nets {clk_pll}]` : ''))
</script>

<template>
  <div class="calc">
    <div class="calc-row">
      <label>Плата <select v-model="board" data-t="board"><option value="20k">Tang Nano 20K</option><option value="9k">Tang Nano 9K</option></select></label>
      <label><span>Вход <code>FCLKIN</code>, МГц</span><input v-model.number="fin" type="number" min="3" step="any" data-t="fin"></label>
      <label>Нужно, МГц <input v-model.number="want" type="number" min="0.01" step="any" data-t="want"></label>
      <label class="calc-check"><input v-model="useSdiv" type="checkbox" data-t="sdiv"> можно выход <code>CLKOUTD</code> (делитель SDIV 2…128) — для частот ниже {{ fmt(L.outMin, 1) }} МГц и точных «звуковых»</label>
    </div>
    <div v-if="r.ok" class="calc-out">
      <table><tbody>
        <tr><th>Получится, МГц</th><th>Ошибка</th><th>IDIV_SEL</th><th>FBDIV_SEL</th><th>ODIV_SEL</th><th>SDIV</th><th>VCO, МГц</th></tr>
        <tr v-for="(c, i) in r.others" :key="i" :class="{ sel: i === pick }" @click="pick = i" data-r="row">
          <td><b>{{ fmt(c.f) }}</b></td><td>{{ ppmText(c.ppm) }}</td><td>{{ c.IDIV_SEL }}</td><td>{{ c.FBDIV_SEL }}</td>
          <td>{{ c.ODIV_SEL }}</td><td>{{ c.SDIV > 1 ? c.SDIV : '—' }}</td><td>{{ fmt(c.vco, 3) }}</td>
        </tr>
      </tbody></table>
      <p class="calc-note">Щёлкните строку, чтобы взять другой вариант. Формулы: CLKOUT = FCLKIN × (FBDIV_SEL + 1) / (IDIV_SEL + 1), VCO = CLKOUT × ODIV_SEL<span v-if="useSdiv">, CLKOUTD = CLKOUT / SDIV</span>. Пределы {{ B.chip }} ({{ B.doc }}): PFD {{ L.pfdMin }}…{{ L.pfdMax }}, VCO {{ L.vcoMin }}…{{ L.vcoMax }}, CLKOUT {{ fmt(L.outMin, 5) }}…{{ L.outMax }} МГц.<span v-if="board === '9k'"> В <code>top.cst</code> 9K такт — вывод 52.</span></p>
      <p><b>pll.v</b> (для сборки; в симуляции нужна модель <code>pll_sim.v</code>):</p>
      <div class="language-verilog vp-adaptive-theme"><pre><code data-r="code">{{ code }}</code></pre></div>
      <p><b>top.sdc</b> (провод нового такта назван <code>clk_pll</code>):</p>
      <div class="language-tcl vp-adaptive-theme"><pre><code>{{ sdc }}</code></pre></div>
      <p class="calc-note">Не забудьте: модулям в новом домене передайте настоящую частоту (<code>.CLK_HZ(PLL_HZ)</code>), а пока <code>lock = 0</code>, держите домен в сбросе.</p>
    </div>
    <p v-else class="calc-err">{{ r.reason }}</p>
  </div>
</template>
