<script setup lang="ts">
import { computed, ref } from 'vue'
import { mismatchTone, STATUS_ORDER, VERDICT_LABEL, VERDICT_TONE } from '../util'

// rows: [address, size, name, status, detail, finding, verdict, constant-time claim]
const props = defineProps<{ rows: any[][] }>()
const q = ref('')
const status = ref('')
const ctOnly = ref(false)
const limit = ref(100)
const counts = computed(() => {
  const c: Record<string, number> = {}
  for (const r of props.rows) c[r[3]] = (c[r[3]] || 0) + 1
  return c
})
const filtered = computed(() => {
  const s = q.value.trim().toLowerCase()
  const order = (st: string) => { const i = STATUS_ORDER.indexOf(st); return i < 0 ? 9 : i }
  return props.rows
    .filter((r) => (!ctOnly.value || r[7]) && (!status.value || r[3] === status.value) && (!s || r[2].toLowerCase().includes(s) || (r[4] || '').toLowerCase().includes(s)))
    .sort((a, b) => ((a[3] === 'mismatch' ? 0 : 1) - (b[3] === 'mismatch' ? 0 : 1)) || (order(a[3]) - order(b[3])) || (b[1] - a[1]))
})
</script>

<template>
  <div class="hww-filters">
    <input v-model="q" type="search" placeholder="Search a function or a detail…" aria-label="Search functions" />
    <select v-model="status" aria-label="Filter by status">
      <option value="">all statuses ({{ rows.length }})</option>
      <option v-for="s in STATUS_ORDER.filter((s) => counts[s])" :key="s" :value="s">{{ s }} ({{ counts[s] }})</option>
    </select>
    <label v-if="rows.some((r) => r[7])" style="font-size: 14px"><input v-model="ctOnly" type="checkbox" style="min-width: 0" /> checked for constant time</label>
  </div>
  <table class="hww-table">
    <thead><tr><th>Function</th><th>Status</th><th class="num">Bytes</th><th>Detail</th></tr></thead>
    <tbody>
      <tr v-for="r in filtered.slice(0, limit)" :key="r[0] + r[2]">
        <td><code>{{ r[2] }}</code><div class="hww-muted hww-mono" style="font-size: 11px">{{ r[0] }}</div></td>
        <td>
          <span class="hww-pill" :class="r[3] === 'proved' ? 'good' : r[3] === 'mismatch' || r[3] === 'ct-violation' ? mismatchTone(r[6]) : 'muted'">{{ r[3] }}</span>
          <div v-if="r[7]" style="margin-top: 4px">
            <span class="hww-pill" :class="r[7] === 'proved' ? 'good' : r[7] === 'violation' ? 'bad' : 'muted'"
              :title="'constant-time claim: ' + r[7]">{{ r[7] === 'proved' ? 'constant time' : 'CT ' + r[7] }}</span>
          </div>
          <div v-if="r[6]" style="margin-top: 4px">
            <a :href="r[5] ? '#finding-' + r[5] : undefined" class="hww-pill" :class="VERDICT_TONE[r[6]]">{{ VERDICT_LABEL[r[6]] }}</a>
          </div>
        </td>
        <td class="num">{{ r[1] }}</td>
        <td style="font-size: 12.5px; word-break: break-word">{{ r[4] }}</td>
      </tr>
    </tbody>
  </table>
  <p v-if="filtered.length > limit">
    Showing {{ limit }} of {{ filtered.length }}.
    <button class="hww-pill info" style="cursor: pointer" @click="limit += 200">Show more</button>
  </p>
</template>
