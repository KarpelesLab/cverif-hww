export function pct(n: number | null | undefined, digits = 1): string {
  return n == null ? 'n/a' : n.toFixed(digits) + '%'
}
export function num(n: number | null | undefined): string {
  return n == null ? 'n/a' : n.toLocaleString('en-US')
}
export function short(h: string | null | undefined, n = 12): string {
  return h ? (h.length > n + 2 ? h.slice(0, n) + '…' : h) : '?'
}
export function reproLabel(r: boolean | null | undefined): { text: string; tone: string } {
  if (r === true) return { text: 'reproducible', tone: 'good' }
  if (r === false) return { text: 'not reproducible', tone: 'bad' }
  return { text: 'not checked', tone: 'muted' }
}
export const STATUS_ORDER = ['proved', 'bounded', 'mismatch', 'ct-violation', 'inconclusive', 'unsupported']

// Segments of a status bar: mismatches split by their triage verdict, so that only real
// differences (and what's not looked at yet) stand out.
export const BAR_ORDER = ['proved', 'bounded', 'real-difference', 'timing-leak', 'untriaged', 'unspecified-behaviour',
  'cverif-false-alarm', 'declassified-by-design', 'spec-too-broad', 'inconclusive', 'unsupported']
export const BAR_LABEL: Record<string, string> = {
  proved: 'proved', bounded: 'bounded', 'real-difference': 'real difference', 'timing-leak': 'timing leak',
  untriaged: 'mismatch, untriaged', 'unspecified-behaviour': 'differs where C leaves it open',
  'cverif-false-alarm': 'mismatch, cverif false alarm', 'declassified-by-design': 'reveals by design',
  'spec-too-broad': 'mark too broad', inconclusive: 'inconclusive', unsupported: 'unsupported',
}
export function barCounts(counts: Record<string, number>, verdicts?: Record<string, number>): Record<string, number> {
  const out: Record<string, number> = {}
  for (const [k, n] of Object.entries(counts || {})) {
    if (k === 'mismatch' || k === 'ct-violation') continue
    out[k] = (out[k] || 0) + n
  }
  const mism = (counts?.mismatch || 0) + (counts?.['ct-violation'] || 0)
  let triaged = 0
  for (const [v, n] of Object.entries(verdicts || {})) {
    if (v === 'untriaged') continue
    out[v] = (out[v] || 0) + n
    triaged += n
  }
  if (mism - triaged > 0) out.untriaged = mism - triaged
  return out
}
export function mismatchTone(verdict: string | null | undefined): string {
  return verdict === 'real-difference' || verdict === 'timing-leak' ? 'bad'
    : verdict === 'cverif-false-alarm' || verdict === 'declassified-by-design' || verdict === 'spec-too-broad' ? 'muted'
    : 'warn'
}
export const STATUS_LABEL: Record<string, string> = {
  proved: 'proved',
  bounded: 'bounded',
  mismatch: 'mismatch',
  inconclusive: 'inconclusive',
  unsupported: 'unsupported',
}
export const VERDICT_LABEL: Record<string, string> = {
  'real-difference': 'real difference',
  'unspecified-behaviour': 'unspecified in C',
  'cverif-false-alarm': 'cverif false alarm',
  untriaged: 'untriaged',
  'timing-leak': 'timing leak',
  'declassified-by-design': 'reveals by design',
  'spec-too-broad': 'mark too broad',
}
export const VERDICT_TONE: Record<string, string> = {
  'real-difference': 'bad',
  'unspecified-behaviour': 'warn',
  'cverif-false-alarm': 'muted',
  untriaged: 'warn',
  'timing-leak': 'bad',
  'declassified-by-design': 'muted',
  'spec-too-broad': 'muted',
}
export const SEVERITY_TONE: Record<string, string> = {
  info: 'muted',
  low: 'info',
  medium: 'warn',
  high: 'bad',
  critical: 'bad',
}
export function href(base: string, p: string): string {
  return base.replace(/\/$/, '') + p
}

// Inline Markdown of finding summaries: `code`, **bold**, *em*, [text](url). Escapes HTML.
export function inlineMd(s: string): string {
  const esc = (t: string) => t.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
  const parts = s.split(/(`[^`]*`)/)
  return parts
    .map((p) => {
      if (p.startsWith('`') && p.endsWith('`') && p.length > 1) return '<code>' + esc(p.slice(1, -1)) + '</code>'
      return esc(p)
        .replace(/\*\*([^*]+)\*\*/g, '<strong>$1</strong>')
        .replace(/(^|[^*])\*([^*\s][^*]*)\*/g, '$1<em>$2</em>')
        .replace(/\[([^\]]+)\]\((https?:\/\/[^)\s]+)\)/g, '<a href="$2" rel="noopener">$1</a>')
    })
    .join('')
}
