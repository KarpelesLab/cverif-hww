<script setup lang="ts">
import { withBase } from 'vitepress'
import { inlineMd, SEVERITY_TONE, VERDICT_LABEL, VERDICT_TONE } from '../util'

defineProps<{ f: any; count?: number; repoDir?: string; kinds?: Record<string, string> }>()
const REPO = 'https://github.com/KarpelesLab/cverif-hww/blob/master/'
function ref(repoDir: string | undefined, r: string) {
  return /^https?:/.test(r) ? r : REPO + (repoDir ? repoDir + '/' : '') + r
}
</script>

<template>
  <article class="hww-finding" :id="'finding-' + f.id">
    <header>
      <span class="hww-pill" :class="SEVERITY_TONE[f.severity]">{{ f.severity }}</span>
      <span v-if="f.verdict" class="hww-pill" :class="VERDICT_TONE[f.verdict]">{{ VERDICT_LABEL[f.verdict] || f.verdict }}</span>
      <strong>{{ f.title }}</strong>
    </header>
    <div class="body" v-html="inlineMd(f.summary)" />
    <div class="meta">
      <span :title="kinds?.[f.kind]">{{ f.kind }}</span>
      <span v-if="f.confidence"> · confidence {{ f.confidence }}</span>
      <span v-if="count != null"> · covers {{ count }} mismatch{{ count === 1 ? '' : 'es' }}</span>
      <span v-if="f.cverif_issue"> · <a :href="'https://github.com/KarpelesLab/cverif/issues/' + f.cverif_issue" rel="noopener">cverif#{{ f.cverif_issue }}</a></span>
      <span v-for="r in f.references || []" :key="r"> · <a :href="ref(repoDir, r)" rel="noopener">{{ r.replace(/^https?:\/\//, '').slice(0, 60) }}</a></span>
      <span> · <code>{{ f.id }}</code></span>
    </div>
  </article>
</template>
