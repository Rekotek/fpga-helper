<script setup lang="ts">
// Встроенная интерактивная страница из public/ (распиновка, LUT-конструктор, симулятор вентилей).
// Высоту окна подгоняем под содержимое (тот же сайт, поэтому документ окна доступен),
// а тему окно берёт у сайта само.
import { onBeforeUnmount, onMounted, ref, computed } from 'vue'
import { withBase } from 'vitepress'

const props = defineProps<{ page: string; title: string }>()
const height = ref(1200)
const frame = ref<HTMLIFrameElement | null>(null)
const src = computed(() => withBase(props.page))
let ro: ResizeObserver | null = null

function measure() {
  const doc = frame.value?.contentDocument
  if (doc && doc.body) height.value = Math.ceil(doc.body.getBoundingClientRect().height + parseFloat(doc.defaultView?.getComputedStyle(doc.body).marginTop || "0") + parseFloat(doc.defaultView?.getComputedStyle(doc.body).marginBottom || "0")) + 4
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
  <div class="embed-frame">
    <iframe
      ref="frame"
      :src="src"
      :style="{ height: height + 'px' }"
      scrolling="no"
      :title="title"
      allow="clipboard-write"
      @load="onLoad"
    />
    <p class="embed-open">
      <a :href="src" target="_blank" rel="noopener">Открыть на весь экран ↗</a>
    </p>
  </div>
</template>

<style scoped>
.embed-frame iframe {
  width: 100%;
  border: 0;
  display: block;
  margin: 16px 0 4px;
}
.embed-open {
  margin: 0 0 8px;
  font-size: 14px;
}
</style>
