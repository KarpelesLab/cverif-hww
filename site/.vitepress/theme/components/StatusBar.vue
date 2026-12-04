<script setup lang="ts">
import { computed } from 'vue'
import { STATUS_ORDER } from '../util'

const props = defineProps<{ counts: Record<string, number>; legend?: boolean }>()
const total = computed(() => Object.values(props.counts || {}).reduce((a, b) => a + b, 0))
const segs = computed(() =>
  STATUS_ORDER.filter((s) => props.counts?.[s]).map((s) => ({ s, n: props.counts[s], w: (100 * props.counts[s]) / (total.value || 1) })),
)
</script>

<template>
  <div>
    <div class="hww-bar" role="img" :aria-label="segs.map((x) => `${x.n} ${x.s}`).join(', ')">
      <span v-for="x in segs" :key="x.s" :class="x.s" :style="{ width: x.w + '%' }" :title="`${x.n} ${x.s}`" />
    </div>
    <div v-if="legend" class="hww-legend">
      <span v-for="x in segs" :key="x.s"><i :class="x.s" :style="{ background: `var(--hww-${x.s})` }" />{{ x.n }} {{ x.s }}</span>
    </div>
  </div>
</template>
