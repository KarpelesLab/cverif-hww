import fs from 'node:fs'
import path from 'node:path'
import { DATA, siteMarkdown } from '../../.vitepress/hww.mts'

const DOCS: [string, string, string, string][] = [
  // route, repository path, heading, description
  ['about', 'README.md', 'About cverif-hww', 'What cverif-hww is, how a result is produced, and how to run it yourself.'],
  ['methodology', 'docs/methodology.md', 'Methodology', 'How published hardware-wallet firmware is verified against its source: the chain of evidence, source bundles, flag groups, and what a result does and does not say.'],
  ['constant-time', 'docs/constant-time.md', 'Constant time', 'How cverif-hww checks that the published machine code of wallet cryptography runs in constant time with respect to its secrets: the specs, the marks, the verdicts.'],
  ['findings-format', 'docs/findings.md', 'Findings format', 'The machine-readable format of cverif-hww findings (findings.json): kinds, severities, mismatch verdicts.'],
  ['cverif-issues', 'docs/cverif-issues.md', 'cverif issues found on real firmware', 'Limits of cverif met while verifying vendor firmware, which results they affect, and the workarounds used.'],
  ['adding-a-target', 'docs/adding-a-target.md', 'Adding a target', 'How to add a hardware-wallet device to cverif-hww: the steps a target script implements.'],
]

export default {
  watch: ['../../.data/docs/*.md', '../../../README.md'],
  paths() {
    return DOCS.map(([doc, repoPath, heading, description]) => {
      const file = repoPath === 'README.md' ? path.resolve(DATA, '../../README.md') : path.join(DATA, repoPath)
      return {
        params: { doc, heading, title: heading, description },
        content: siteMarkdown(fs.readFileSync(file, 'utf8'), repoPath),
      }
    })
  },
}
