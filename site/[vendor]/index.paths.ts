import fs from 'node:fs'
import path from 'node:path'
import { catalog, vendorFindings, DATA, SITE_URL, siteMarkdown } from '../.vitepress/hww.mts'

export default {
  watch: ['../.data/catalog.json', '../.data/docs/vendors/*.md'],
  paths() {
    return catalog().vendors.map((v) => {
      const docs = v.docs
        .map((d) => siteMarkdown(fs.readFileSync(path.join(DATA, 'docs/vendors', d), 'utf8'), 'docs/vendors/' + d)
          .replace(/^(#+) /gm, '#$1 '))
        .join('\n\n')
      const n = v.devices.reduce((a, d) => a + d.releases.length, 0)
      return {
        params: {
          vendor: v.id,
          title: `${v.name} firmware verification`,
          description: `${v.name} hardware-wallet firmware checked against its published source with cverif: ${v.devices.length} device image(s), ${n} release(s) verified. Release channel, image format, reproducibility and findings.`,
          v,
          vfindings: vendorFindings(v.id),
          jsonld: { '@context': 'https://schema.org', '@type': 'WebPage', name: `${v.name} firmware verification`, url: `${SITE_URL}/${v.id}/` },
        },
        content: docs ? '## About ' + v.name + "'s firmware\n\n" + docs : '',
      }
    })
  },
}
