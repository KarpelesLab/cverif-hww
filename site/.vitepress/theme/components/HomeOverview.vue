<script setup lang="ts">
import { computed } from 'vue'
import { withBase } from 'vitepress'
import { data as cat } from '../catalog.data'
import ResultsTable from './ResultsTable.vue'
import VendorGrid from './VendorGrid.vue'
import { num } from '../util'

const totals = computed(() => {
  let releases = 0, proved = 0, functions = 0, mismatches = 0, untriaged = 0, repro = 0
  for (const v of cat.vendors)
    for (const d of v.devices)
      for (const r of d.releases) {
        releases++
        proved += r.proved
        functions += r.functions
        mismatches += r.mismatches
        untriaged += r.verdicts.untriaged || 0
        if (r.reproducible) repro++
      }
  return { releases, proved, functions, mismatches, untriaged, repro }
})
</script>

<template>
  <div class="vp-doc" style="max-width: 1152px; margin: 0 auto; padding: 0 24px 48px">
    <div class="hww-stats">
      <div class="hww-stat"><div class="v">{{ totals.releases }}</div><div class="l">firmware releases verified</div></div>
      <div class="hww-stat"><div class="v">{{ totals.repro }}</div><div class="l">rebuilt byte for byte from source</div></div>
      <div class="hww-stat"><div class="v">{{ num(totals.proved) }}</div><div class="l">functions proved equal to their source</div></div>
      <div class="hww-stat"><div class="v">{{ totals.untriaged }}</div><div class="l">mismatches still to triage (of {{ totals.mismatches }})</div></div>
    </div>

    <h2>Latest results</h2>
    <ResultsTable latest-only />
    <p><a :href="withBase('/results/')">All results →</a></p>

    <h2>What a result tells you</h2>
    <div class="hww-grid">
      <div class="hww-card">
        <h3>The image is the vendor's</h3>
        <p>Downloaded from the official channel; the signed header's hashes are checked against the code, and the source is the commit the vendor names.</p>
      </div>
      <div class="hww-card">
        <h3>The build reproduces it</h3>
        <p>The vendor's own reproducible build is run unmodified, and its output is compared with the published image, signatures aside.</p>
      </div>
      <div class="hww-card">
        <h3>The code does what the source says</h3>
        <p>cverif proves, for every input, that each function in the <em>published</em> bytes computes what its C source computes, without trusting the compiler.</p>
      </div>
      <div class="hww-card">
        <h3>What isn't covered is visible</h3>
        <p>Rust, bytecode, toolchain libraries and anything not proved count as unverified bytes. Every mismatch cverif reports is triaged in public.</p>
      </div>
    </div>

    <h2>Vendors</h2>
    <VendorGrid />
  </div>
</template>
