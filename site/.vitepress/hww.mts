// Build-time access to the data lib/hww/site_data.py prepares in site/.data.
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const here = path.dirname(fileURLToPath(import.meta.url))
export const DATA = path.resolve(here, '../.data')
export const REPO = 'https://github.com/KarpelesLab/cverif-hww'
export const SITE_URL = (process.env.SITE_URL || 'https://karpeleslab.github.io/cverif-hww').replace(/\/$/, '')

export interface Release {
  version: string
  date: string
  reproducible: boolean | null
  header_ok: boolean | null
  functions: number
  proved: number
  counts: Record<string, number>
  binary_coverage: number | null
  source_proved: number | null
  source_total: number | null
  mismatches: number
  verdicts: Record<string, number>
  findings: number
  by_severity: Record<string, number>
  cverif: string | null
  cverif_pin: string | null
  ct_counts: Record<string, number>
  ct_marked: number
  ct_verdicts: Record<string, number>
}
export interface Device {
  target: string
  vendor: string
  model: string
  name: string
  desc: string
  releases: Release[]
}
export interface Vendor {
  id: string
  name: string
  docs: string[]
  devices: Device[]
  findings: number
}
export interface Catalog {
  vendors: Vendor[]
  kinds: Record<string, string>
  verdicts: Record<string, string>
}

export function catalog(): Catalog {
  return JSON.parse(fs.readFileSync(path.join(DATA, 'catalog.json'), 'utf8'))
}

export function result(target: string, version: string): any {
  return JSON.parse(fs.readFileSync(path.join(DATA, 'results', target, version + '.json'), 'utf8'))
}

export function vendorFindings(vendor: string): any[] {
  const p = path.join(DATA, 'vendor-findings', vendor + '.json')
  return fs.existsSync(p) ? JSON.parse(fs.readFileSync(p, 'utf8')) : []
}

// The site routes of the repository's documents.
export const DOC_ROUTES: Record<string, string> = {
  'docs/methodology.md': '/docs/methodology/',
  'docs/findings.md': '/docs/findings-format/',
  'docs/cverif-issues.md': '/docs/cverif-issues/',
  'docs/adding-a-target.md': '/docs/adding-a-target/',
  'docs/constant-time.md': '/docs/constant-time/',
  'README.md': '/docs/about/',
}

// Rewrite the relative links of a repository Markdown file (at repoPath) for the site:
// documents that are pages become their route, everything else a link to GitHub.
export function siteMarkdown(text: string, repoPath: string, base = '/'): string {
  const dir = path.posix.dirname(repoPath)
  // Drop the document's own top-level title: the page renders its own.
  text = text.replace(/^# .*\n+/, '')
  return text.replace(/\]\((?!https?:|mailto:|#)([^)\s]+)\)/g, (_m, target: string) => {
    const [p, frag] = target.split('#')
    const resolved = path.posix.normalize(path.posix.join(dir, p))
    let url: string
    if (DOC_ROUTES[resolved]) url = DOC_ROUTES[resolved]
    else if (/^docs\/vendors\/([a-z0-9]+)(-[a-z0-9-]+)?\.md$/.test(resolved))
      url = '/' + resolved.replace(/^docs\/vendors\/([a-z0-9]+).*$/, '$1') + '/'
    else if (resolved === 'docs/vendors/README.md' || resolved === 'docs/vendors') url = '/vendors/'
    else if (/^results\/[a-z0-9]+\/[a-z0-9-]+\/[^/]+\/?$/.test(resolved)) url = '/' + resolved.replace(/^results\//, '').replace(/\/?$/, '/')
    else url = `${REPO}/${resolved.endsWith('/') || !path.posix.extname(resolved) ? 'tree' : 'blob'}/master/${resolved}`
    if (url.startsWith('/')) url = base.replace(/\/$/, '') + url
    return '](' + url + (frag ? '#' + frag : '') + ')'
  })
}

export function readDoc(rel: string): string {
  return fs.readFileSync(path.join(DATA, rel.replace(/^docs\//, 'docs/')), 'utf8')
}

export function pct(n: number | null | undefined): string {
  return n == null ? 'n/a' : n.toFixed(1) + '%'
}
