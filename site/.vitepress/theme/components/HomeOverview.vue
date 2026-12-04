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
        <h3>The compiler didn't change its meaning</h3>
        <p>A reproducible build proves nothing about the compiler: a buggy or compromised toolchain reproduces perfectly. cverif reads the C source and the <em>published</em> machine code each on its own terms, and proves for every input that each function computes what its source says. It never runs or trusts a compiler.</p>
      </div>
      <div class="hww-card">
        <h3>Secrets don't leak through timing</h3>
        <p>Compilers are free to turn careful branch-free code into a branch. For signing, key derivation, PIN handling and comparisons, cverif proves on the published bytes that timing doesn't depend on keys, nonces or PINs.</p>
      </div>
      <div class="hww-card">
        <h3>Differences come with proof</h3>
        <p>Where the machine code doesn't match its source, cverif gives a concrete input that shows the difference. Every one is triaged in public: real difference, behaviour C leaves open, or a tool limitation.</p>
      </div>
      <div class="hww-card">
        <h3>What isn't covered is visible</h3>
        <p>Rust, bytecode, toolchain libraries and anything not proved count as unverified bytes. Coverage is reported per release, never assumed.</p>
      </div>
    </div>

    <h2>Why not just reproducible builds?</h2>
    <p>
      A reproducible build answers <em>"was this image built from this source?"</em> It trusts everything between the two:
      the compiler, its optimisations, the linker, the build environment and any binary blob in the tree.
      A compiler bug that miscompiles a bounds check, a toolchain that inserts a backdoor
      (<a href="https://dl.acm.org/doi/10.1145/358198.358210" rel="noopener">Thompson's "trusting trust"</a>),
      or an optimisation that makes constant-time code branch on a key
      (<a href="https://dl.acm.org/doi/10.1145/3708821.3733909" rel="noopener">"Breaking Bad: How Compilers Break Constant-Time Implementations"</a>)
      all reproduce byte for byte.
      Checking the machine code against the source, function by function, is what catches them.
      We do both: the reproducible build pins down exactly what was built, and cverif proves what it does.
    </p>

    <h2>Vendors</h2>
    <VendorGrid />
  </div>
</template>
