<script setup lang="ts">
import { computed } from 'vue'
import { BAR_LABEL, BAR_ORDER, barCounts } from '../util'

// counts: function statuses; verdicts: triage verdicts of the mismatches (and CT violations)
const props = defineProps<{ counts: Record<string, number>; verdicts?: Record<string, number>; ctVerdicts?: Record<string, number>; legend?: boolean }>()
const c = computed(() => {
  const v: Record<string, number> = { ...(props.verdicts || {}) }
  for (const [k, n] of Object.entries(props.ctVerdicts || {})) v[k] = (v[k] || 0) + n
  return barCounts(props.counts, v)
})
const total = computed(() => Object.values(c.value).reduce((a, b) => a + b, 0))
const segs = computed(() =>
  BAR_ORDER.filter((s) => c.value[s]).map((s) => ({ s, n: c.value[s], w: (100 * c.value[s]) / (total.value || 1), label: BAR_LABEL[s] || s })),
)
</script>

<template>
  <div>
    <div class="hww-bar" role="img" :aria-label="segs.map((x) => `${x.n} ${x.label}`).join(', ')">
      <span v-for="x in segs" :key="x.s" :class="x.s" :style="{ width: x.w + '%' }" :title="`${x.n} ${x.label}`" />
    </div>
    <div v-if="legend" class="hww-legend">
      <span v-for="x in segs" :key="x.s"><i :class="x.s" />{{ x.n }} {{ x.label }}</span>
    </div>
  </div>
</template>
