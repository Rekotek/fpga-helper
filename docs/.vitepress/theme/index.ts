import DefaultTheme from 'vitepress/theme'
import type { Theme } from 'vitepress'
import EmbedFrame from './EmbedFrame.vue'
import CalcDivider from './CalcDivider.vue'
import CalcUart from './CalcUart.vue'
import CalcWs2812 from './CalcWs2812.vue'
import CalcPll from './CalcPll.vue'
import CalcNumber from './CalcNumber.vue'
import './custom.css'

export default {
  extends: DefaultTheme,
  enhanceApp({ app }) {
    app.component('EmbedFrame', EmbedFrame)
    app.component('CalcDivider', CalcDivider)
    app.component('CalcUart', CalcUart)
    app.component('CalcWs2812', CalcWs2812)
    app.component('CalcPll', CalcPll)
    app.component('CalcNumber', CalcNumber)
  },
} satisfies Theme
