import { catalog } from '../hww.mts'

export default {
  watch: ['../../.data/catalog.json'],
  load() {
    return catalog()
  },
}
