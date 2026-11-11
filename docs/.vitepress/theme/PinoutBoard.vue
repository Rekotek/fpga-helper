<script setup lang="ts">
// Интерактивная распиновка: страница /pinout.html во встроенном окне.
// Высоту окна подгоняем под содержимое (тот же сайт, поэтому документ окна доступен),
// а тему окно берёт у сайта само.
import { onBeforeUnmount, onMounted, ref } from 'vue'
import { withBase } from 'vitepress'

const height = ref(1200)
const frame = ref<HTMLIFrameElement | null>(null)
const src = withBase('/pinout.html')
let ro: ResizeObserver | null = null

function measure() {
  const doc = frame.value?.contentDocument
  if (doc) height.value = Math.ceil(doc.documentElement.scrollHeight) + 4
}

function onLoad() {
  const doc = frame.value?.contentDocument
  if (!doc) return
  measure()
  ro?.disconnect()
  ro = new ResizeObserver(measure)
  ro.observe(doc.body)
}

// Окно могло загрузиться раньше, чем страница ожила (прямой заход по ссылке):
// тогда событие load уже прошло, и меряем сразу.
onMounted(() => {
  const doc = frame.value?.contentDocument
  if (doc && doc.readyState === 'complete' && doc.body) onLoad()
})

onBeforeUnmount(() => ro?.disconnect())
</script>

<template>
  <div class="pinout-board">
    <iframe
      ref="frame"
      :src="src"
      :style="{ height: height + 'px' }"
      scrolling="no"
      title="Интерактивная распиновка Tang Nano 20K"
      allow="clipboard-write"
      @load="onLoad"
    />
    <p class="pinout-open">
      <a :href="src" target="_blank" rel="noopener">Открыть распиновку на весь экран ↗</a>
    </p>
  </div>
</template>

<style scoped>
.pinout-board iframe {
  width: 100%;
  border: 0;
  display: block;
  margin: 16px 0 4px;
}
.pinout-open {
  margin: 0 0 8px;
  font-size: 14px;
}
</style>
