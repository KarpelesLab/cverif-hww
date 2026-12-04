<script setup lang="ts">
import { withBase } from 'vitepress'
import { data as cat } from '../catalog.data'

function released(v: any) {
  return v.devices.reduce((a: number, d: any) => a + d.releases.length, 0)
}
</script>

<template>
  <div class="hww-grid">
    <a v-for="v in cat.vendors" :key="v.id" class="hww-card" :href="withBase(`/${v.id}/`)">
      <h3>{{ v.name }}</h3>
      <p v-if="v.devices.length">{{ v.devices.map((d) => d.name).join(' · ') }}</p>
      <p>
        <strong>{{ released(v) }}</strong> release{{ released(v) === 1 ? '' : 's' }} verified
        <span v-if="!v.devices.length"> · research notes only</span>
      </p>
    </a>
  </div>
</template>
