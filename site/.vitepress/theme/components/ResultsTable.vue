<script setup lang="ts">
import { computed } from 'vue'
import { withBase } from 'vitepress'
import { data as cat } from '../catalog.data'
import StatusBar from './StatusBar.vue'
import { pct, reproLabel } from '../util'

const props = defineProps<{ vendor?: string; latestOnly?: boolean }>()
const rows = computed(() =>
  cat.vendors
    .filter((v) => !props.vendor || v.id === props.vendor)
    .flatMap((v) =>
      v.devices.flatMap((d) =>
        (props.latestOnly ? d.releases.slice(0, 1) : d.releases).map((r) => ({ v, d, r })),
      ),
    ),
)
</script>

<template>
  <p v-if="!rows.length" class="hww-muted">No release verified yet.</p>
  <table v-else class="hww-table">
    <thead>
      <tr>
        <th>Device</th>
        <th>Version</th>
        <th>Build</th>
        <th>Functions</th>
        <th class="num">Code proved</th>
        <th class="num">Mismatches</th>
        <th>Date</th>
      </tr>
    </thead>
    <tbody>
      <tr v-for="{ v, d, r } in rows" :key="d.target + r.version">
        <td>
          <a :href="withBase(`/${v.id}/${d.model}/`)">{{ d.name }}</a>
          <div class="hww-muted" style="font-size: 12px">{{ v.name }}</div>
        </td>
        <td><a :href="withBase(`/${v.id}/${d.model}/${r.version}/`)">{{ r.version }}</a></td>
        <td><span class="hww-pill" :class="reproLabel(r.reproducible).tone">{{ reproLabel(r.reproducible).text }}</span></td>
        <td style="min-width: 160px">
          <StatusBar :counts="r.counts" :verdicts="r.verdicts" :ct-verdicts="r.ct_verdicts" />
          <div class="hww-muted" style="font-size: 12px">{{ r.proved }} of {{ r.functions }} proved</div>
        </td>
        <td class="num">{{ pct(r.binary_coverage) }}</td>
        <td class="num">
          {{ r.mismatches }}
          <div v-if="r.verdicts.untriaged" style="font-size: 12px; color: var(--hww-warn)">{{ r.verdicts.untriaged }} untriaged</div>
          <div v-else-if="r.mismatches" class="hww-muted" style="font-size: 12px">all triaged</div>
        </td>
        <td class="hww-muted">{{ r.date }}</td>
      </tr>
    </tbody>
  </table>
</template>
