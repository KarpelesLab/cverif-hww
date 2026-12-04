<script setup lang="ts">
import { useData, withBase } from 'vitepress'
import StatusBar from './StatusBar.vue'
import { pct, reproLabel } from '../util'

const { params } = useData()
const p = params.value!
const d = p.d
</script>

<template>
  <div class="hww-breadcrumb">
    <a :href="withBase('/vendors/')">Vendors</a> / <a :href="withBase(`/${p.vendor}/`)">{{ p.vendorName }}</a> /
  </div>
  <h1>{{ d.name }}</h1>
  <p class="hww-lead">{{ d.desc }}</p>
  <p class="hww-muted">
    Target <code>{{ d.target }}</code> ·
    <a :href="`https://github.com/KarpelesLab/cverif-hww/blob/master/targets/${d.target}.sh`" rel="noopener">target script</a>
  </p>

  <h2 id="releases">Verified releases</h2>
  <p v-if="!d.releases.length" class="hww-muted">No release of this device has been verified yet.</p>
  <table v-else class="hww-table">
    <thead>
      <tr><th>Version</th><th>Build</th><th>Functions</th><th class="num">Code proved</th><th class="num">Source proved</th><th class="num">Mismatches</th><th>cverif</th><th>Date</th></tr>
    </thead>
    <tbody>
      <tr v-for="r in d.releases" :key="r.version">
        <td><a :href="withBase(`/${p.vendor}/${d.model}/${r.version}/`)"><strong>{{ r.version }}</strong></a></td>
        <td><span class="hww-pill" :class="reproLabel(r.reproducible).tone">{{ reproLabel(r.reproducible).text }}</span></td>
        <td style="min-width: 160px"><StatusBar :counts="r.counts" :verdicts="r.verdicts" :ct-verdicts="r.ct_verdicts" /><div class="hww-muted" style="font-size: 12px">{{ r.proved }} of {{ r.functions }} proved</div></td>
        <td class="num">{{ pct(r.binary_coverage) }}</td>
        <td class="num">{{ r.source_total ? pct((100 * (r.source_proved || 0)) / r.source_total) : 'n/a' }}</td>
        <td class="num">{{ r.mismatches }}<div v-if="r.verdicts.untriaged" style="font-size: 12px; color: var(--hww-warn)">{{ r.verdicts.untriaged }} untriaged</div></td>
        <td class="hww-muted">{{ r.cverif }}<span v-if="r.cverif !== r.cverif_pin" class="hww-pill warn" :title="`verified with cverif ${r.cverif}; the current pin is ${r.cverif_pin}: to be re-run`">older</span></td>
        <td class="hww-muted">{{ r.date }}</td>
      </tr>
    </tbody>
  </table>
</template>
