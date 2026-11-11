import DefaultTheme from 'vitepress/theme'
import type { Theme } from 'vitepress'
import PinoutBoard from './PinoutBoard.vue'
import './custom.css'

export default {
  extends: DefaultTheme,
  enhanceApp({ app }) {
    app.component('PinoutBoard', PinoutBoard)
  },
} satisfies Theme
