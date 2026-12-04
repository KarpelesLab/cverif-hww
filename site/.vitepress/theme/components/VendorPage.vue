<script setup lang="ts">
import { useData, withBase } from 'vitepress'
import ResultsTable from './ResultsTable.vue'
import FindingCard from './FindingCard.vue'

const { params } = useData()
const v = params.value!.v
const vf = params.value!.vfindings as any[]
</script>

<template>
  <div class="hww-breadcrumb"><a :href="withBase('/vendors/')">Vendors</a> /</div>
  <h1>{{ v.name }}</h1>
  <p class="hww-lead">
    {{ v.name }}'s published firmware, checked against its published source with cverif.
    <span v-if="!v.devices.length">No device has a verification target yet: below are our research notes on the release channel, image format and build.</span>
  </p>

  <template v-if="v.devices.length">
    <h2 id="devices">Devices</h2>
    <div class="hww-grid">
      <a v-for="d in v.devices" :key="d.model" class="hww-card" :href="withBase(`/${v.id}/${d.model}/`)">
        <h3>{{ d.name }}</h3>
        <p>{{ d.desc.split(',').slice(1).join(',').trim() }}</p>
        <p v-if="d.releases.length">Latest verified: <strong>{{ d.releases[0].version }}</strong></p>
        <p v-else>Not verified yet</p>
      </a>
    </div>
    <h2 id="results">Results</h2>
    <ResultsTable :vendor="v.id" />
  </template>

  <template v-if="vf.length">
    <h2 id="vendor-findings">Findings about {{ v.name }}</h2>
    <FindingCard v-for="f in vf" :key="f.id" :f="f" :repo-dir="'results/' + v.id" />
  </template>
</template>
