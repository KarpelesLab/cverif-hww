import DefaultTheme from 'vitepress/theme'
import type { Theme } from 'vitepress'
import './style.css'
import HomeOverview from './components/HomeOverview.vue'
import ResultsTable from './components/ResultsTable.vue'
import VendorGrid from './components/VendorGrid.vue'
import VendorPage from './components/VendorPage.vue'
import DevicePage from './components/DevicePage.vue'
import ResultPage from './components/ResultPage.vue'

export default {
  extends: DefaultTheme,
  enhanceApp({ app }) {
    app.component('HomeOverview', HomeOverview)
    app.component('ResultsTable', ResultsTable)
    app.component('VendorGrid', VendorGrid)
    app.component('VendorPage', VendorPage)
    app.component('DevicePage', DevicePage)
    app.component('ResultPage', ResultPage)
  },
} satisfies Theme
