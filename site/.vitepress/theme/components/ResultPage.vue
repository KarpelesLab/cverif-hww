<script setup lang="ts">
import { computed } from 'vue'
import { useData, withBase } from 'vitepress'
import StatusBar from './StatusBar.vue'
import FindingCard from './FindingCard.vue'
import FunctionTable from './FunctionTable.vue'
import { num, pct, reproLabel, short, VERDICT_LABEL, VERDICT_TONE } from '../util'

const { params } = useData()
const p = params.value!
const page = p.page
const r = p.release
const s = page.summary
const img = s.image || {}
const pub = s.published || {}
const src = s.source || {}
const b = s.build || {}
const v = s.verify || {}
const REPO = 'https://github.com/KarpelesLab/cverif-hww'
const resDir = `${REPO}/tree/master/results/${page.path}`
const resFile = (f: string) => `${REPO}/blob/master/results/${page.path}/${f}`

const SEV = ['critical', 'high', 'medium', 'low', 'info']
const findings = computed(() =>
  [...page.findings].sort((a: any, b: any) => SEV.indexOf(a.severity) - SEV.indexOf(b.severity) || (a.kind === 'mismatch-triage' ? 1 : 0) - (b.kind === 'mismatch-triage' ? 1 : 0)),
)
const covered = computed(() => {
  const c: Record<string, number> = {}
  for (const m of page.triage.mismatches) if (m.finding) c[m.finding] = (c[m.finding] || 0) + 1
  return c
})
const untriaged = computed(() => page.triage.mismatches.filter((m: any) => !m.finding))
const gaps = (s.transplant?.uncovered || []) as any[]
const comp = s.composition
const ct = v.constant_time
const ctTri = computed(() => Object.fromEntries((page.triage.ct_violations || []).map((m: any) => [m.name, m])))
const CLAIM_TONE: Record<string, string> = { proved: 'good', violation: 'bad', bounded: 'muted', inconclusive: 'warn', unsupported: 'muted' }
const ctMarked = computed(() => new Set((ct?.marked || []).map((m: any) => m.name)))

type Step = { step: string; tone: string; html: string }
const chain = computed<Step[]>(() => {
  const out: Step[] = []
  out.push({ step: 'Published image', tone: 'good', html: `<a href="${pub.url}" rel="noopener">${pub.file || pub.url}</a>, sha256 <code>${pub.sha256}</code>` })
  if (img.fingerprint_matches_vendor != null)
    out.push({ step: 'Fingerprint', tone: img.fingerprint_matches_vendor ? 'good' : 'bad', html: `the header's fingerprint <code>${short(img.fingerprint, 16)}</code> ${img.fingerprint_matches_vendor ? 'equals' : '<strong>differs from</strong>'} the vendor's release metadata` })
  if (s.header_hashes_ok != null)
    out.push({ step: 'Header', tone: s.header_hashes_ok ? 'good' : 'bad', html: `the signed header's code hashes ${s.header_hashes_ok ? 'match the code' : '<strong>do not match</strong> the code'}` })
  out.push({ step: 'Source', tone: pub.source_commit && pub.source_commit !== src.commit ? 'bad' : 'good', html: `<a href="${src.repo}" rel="noopener">${(src.repo || '').replace(/^https:\/\/github.com\//, '').replace(/\.git$/, '')}</a>, tag <code>${src.tag}</code>, commit <code>${short(src.commit, 12)}</code>${pub.source_commit === src.commit ? ', the commit the vendor names for this release' : ''}` })
  if (img.rebuild_identical != null)
    out.push({ step: 'Reproducible build', tone: img.rebuild_identical ? 'good' : 'bad', html: img.rebuild_identical ? `the vendor's own build reproduces the published image byte for byte, signatures aside` : `the vendor's build <strong>does not reproduce</strong> the published image` })
  out.push({ step: 'Source bundle', tone: 'good', html: `${b.translation_units} C/assembly units linked into the image; ${b.inputs_without_source} linked inputs have no C source (Rust, toolchain libraries); toolchain: ${(b.toolchains || []).join('; ')}` })
  out.push({ step: 'Extraction', tone: 'good', html: `code at <code>0x${(img.code_addr ?? 0).toString(16)}</code>, ${num(img.code_len)} bytes; every published byte is accounted for${gaps.length ? ` except ${num(gaps.reduce((a: number, g: any) => a + g.size, 0))} bytes of erased flash` : ''}` })
  out.push({ step: 'Verification', tone: v.function_counts?.proved ? 'good' : '', html: `cverif ${s.cverif?.version || '?'} on the published bytes: ${num(v.function_counts?.proved || 0)} of ${num(v.functions)} functions proved, ${v.groups} flag group(s)` })
  return out
})
const verdictLine = computed(() =>
  Object.entries(page.triage.verdicts as Record<string, number>).map(([k, n]) => `${n} ${VERDICT_LABEL[k] || k}`).join(', '),
)
</script>

<template>
  <div class="hww-breadcrumb">
    <a :href="withBase('/vendors/')">Vendors</a> / <a :href="withBase(`/${p.vendor}/`)">{{ p.vendorName }}</a> /
    <a :href="withBase(`/${p.vendor}/${p.model}/`)">{{ page.name }}</a> /
  </div>
  <h1>{{ page.name }} {{ r.version }}</h1>
  <p class="hww-lead">
    The published firmware image, checked against its published source.
    <span class="hww-pill" :class="reproLabel(r.reproducible).tone">{{ reproLabel(r.reproducible).text }}</span>
  </p>
  <div v-if="s.cverif?.version !== page.cverif_pin" class="warning custom-block">
    <p>Verified with cverif {{ s.cverif?.version || '?' }}; this repository now uses cverif {{ page.cverif_pin }}, which may prove more and report fewer false alarms. This result is due to be re-run.</p>
  </div>

  <div class="hww-stats">
    <div class="hww-stat"><div class="v">{{ num(r.proved) }}<span class="hww-muted" style="font-size: 16px"> / {{ num(r.functions) }}</span></div><div class="l">functions proved equal to the source</div></div>
    <div class="hww-stat"><div class="v">{{ pct(r.binary_coverage) }}</div><div class="l">of code bytes proved ({{ num(v.binary_proved_bytes) }} of {{ num(v.binary_counted_bytes) }})</div></div>
    <div class="hww-stat" v-if="r.source_total"><div class="v">{{ pct((100 * (r.source_proved || 0)) / r.source_total) }}</div><div class="l">of source statements and branches proved</div></div>
    <div class="hww-stat"><div class="v">{{ r.mismatches }}</div><div class="l">mismatches reported<template v-if="r.mismatches">: {{ verdictLine }}</template></div></div>
  </div>
  <StatusBar :counts="r.counts" :verdicts="page.triage.verdicts" :ct-verdicts="page.triage.ct_verdicts" legend />

  <template v-if="ct">
    <h2 id="constant-time">Constant time</h2>
    <p>
      {{ ct.marked.length }} functions are marked constant time by the specs
      <a v-for="(x, i) in ct.specs" :key="x" :href="`https://github.com/KarpelesLab/cverif-hww/blob/master/ct/${x}.ct`" rel="noopener">{{ x }}<span v-if="i < ct.specs.length - 1">, </span></a>;
      cverif checks that the published machine code's timing doesn't depend on their secrets, nor that of the helpers they pass secrets to
      (<a :href="withBase('/docs/constant-time/')">how</a>).
      <span v-if="ct.absent.length" class="hww-muted">{{ ct.absent.length }} spec entries are not in this image.</span>
    </p>
    <StatusBar :counts="Object.fromEntries(Object.entries(ct.counts).map(([k, n]) => [k === 'violation' ? 'ct-violation' : k, n]))" :ct-verdicts="page.triage.ct_verdicts" legend />
    <table class="hww-table" style="margin-top: 12px">
      <thead><tr><th>Function</th><th>Claim</th><th>Detail</th></tr></thead>
      <tbody>
        <tr v-for="f in [...ct.functions].sort((a: any, b: any) => (a.claim === 'violation' ? 0 : 1) - (b.claim === 'violation' ? 0 : 1) || a.name.localeCompare(b.name))" :key="f.address + f.name">
          <td><code>{{ f.name }}</code><div class="hww-muted" style="font-size: 12px">{{ ctMarked.has(f.name) ? 'marked' : f.checked_for ? 'given secrets by ' + f.checked_for.join(', ') : 'helper' }}</div></td>
          <td>
            <span class="hww-pill" :class="CLAIM_TONE[f.claim] || 'muted'">{{ f.claim }}</span>
            <div v-if="ctTri[f.name]?.finding" style="margin-top: 4px"><a :href="'#finding-' + ctTri[f.name].finding" class="hww-pill" :class="VERDICT_TONE[ctTri[f.name].verdict]">{{ VERDICT_LABEL[ctTri[f.name].verdict] }}</a></div>
            <div v-else-if="f.claim === 'violation'" style="margin-top: 4px"><span class="hww-pill warn">untriaged</span></div>
          </td>
          <td style="font-size: 12.5px; word-break: break-word">
            <template v-if="f.violation">{{ f.violation.reason }}<span v-if="f.violation.file"> ({{ f.violation.file.replace(/^.*?trezor-firmware\//, '') }}:{{ f.violation.line }})</span><div class="hww-muted">{{ f.violation.witness }}</div></template>
            <template v-else>{{ f.note }}</template>
          </td>
        </tr>
      </tbody>
    </table>
    <p v-for="d in ct.dropped" :key="d.name" class="hww-muted">Mark dropped for <code>{{ d.name }}</code>: {{ d.error }}</p>
  </template>

  <h2 id="evidence">Chain of evidence</h2>
  <ol class="hww-chain">
    <li v-for="c in chain" :key="c.step" :class="c.tone"><div class="step">{{ c.step }}</div><div v-html="c.html" /></li>
  </ol>

  <h2 id="findings">Findings</h2>
  <p v-if="!findings.length" class="hww-muted">No findings recorded for this release yet.</p>
  <FindingCard v-for="f in findings" :key="f.id" :f="f" :count="covered[f.id]" :repo-dir="'results/' + page.path" :kinds="p.kinds" />
  <template v-if="untriaged.length">
    <h3 id="untriaged">Untriaged mismatches ({{ untriaged.length }})</h3>
    <p class="hww-muted">Reported by cverif, not looked at yet: each may be a real difference, behaviour C leaves open, or a cverif false alarm.</p>
    <ul>
      <li v-for="m in untriaged.slice(0, 50)" :key="m.name"><code>{{ m.name }}</code>: {{ m.detail }}</li>
    </ul>
    <p v-if="untriaged.length > 50" class="hww-muted">… and {{ untriaged.length - 50 }} more in the function table below.</p>
  </template>
  <p v-if="page.findings_md"><a :href="resFile('findings.md')" rel="noopener">Full analysis (findings.md)</a></p>

  <template v-if="comp">
    <h2 id="composition">What the image is made of</h2>
    <p class="hww-muted">Bytes by origin, from the link map. cverif verifies C and assembly; the rest counts as unverified.</p>
    <table class="hww-table">
      <thead><tr><th>Origin</th><th class="num">Bytes</th><th class="num">Share</th></tr></thead>
      <tbody>
        <tr v-for="[o, kinds] in Object.entries(comp.by_origin).sort((a: any, b: any) => (Object.values(b[1]) as number[]).reduce((x, y) => x + y, 0) - (Object.values(a[1]) as number[]).reduce((x, y) => x + y, 0))" :key="o">
          <td>{{ o }}</td>
          <td class="num">{{ num((Object.values(kinds as any) as number[]).reduce((x, y) => x + y, 0)) }}</td>
          <td class="num">{{ pct((100 * (Object.values(kinds as any) as number[]).reduce((x, y) => x + y, 0)) / comp.total_bytes) }}</td>
        </tr>
      </tbody>
    </table>
  </template>

  <h2 id="functions">Functions</h2>
  <p class="hww-muted">Every function of the image cverif compared with its source. <em>Bounded</em>: no difference within the explored paths, not a proof. <em>Unsupported</em>/<em>inconclusive</em>: a construct cverif doesn't model yet.</p>
  <FunctionTable :rows="page.functions" />

  <h2 id="files">Raw results</h2>
  <ul>
    <li><a :href="resDir" rel="noopener">Result directory on GitHub</a></li>
    <li><a :href="resFile('summary.json')" rel="noopener">summary.json</a>, <a :href="resFile('findings.json')" rel="noopener">findings.json</a>, <a :href="resFile('functions.tsv')" rel="noopener">functions.tsv</a></li>
    <li><a :href="resFile('sources.tsv')" rel="noopener">sources.tsv</a>: sha256 of every source file the proofs were made against</li>
    <li>Re-run: <code>bin/hww run {{ page.target }} {{ r.version }}</code></li>
  </ul>
</template>
