import { defineConfig, type HeadConfig } from 'vitepress'
import { catalog, SITE_URL, REPO } from './hww.mts'

const base = process.env.SITE_BASE || '/cverif-hww/'
const cat = catalog()
const SITE_TITLE = 'cverif-hww'
const SITE_DESC =
  'Open verification of hardware-wallet firmware: published images of Trezor, OneKey and others checked against their published source, function by function, with cverif.'

export default defineConfig({
  title: SITE_TITLE,
  description: SITE_DESC,
  lang: 'en-US',
  base,
  cleanUrls: true,
  lastUpdated: false,
  ignoreDeadLinks: [/^https?:/],
  sitemap: { hostname: SITE_URL + '/' },
  head: [
    ['meta', { name: 'theme-color', content: '#0f766e' }],
    ['meta', { property: 'og:site_name', content: SITE_TITLE }],
    ['meta', { name: 'twitter:card', content: 'summary' }],
    ['link', { rel: 'icon', href: base + 'favicon.svg', type: 'image/svg+xml' }],
  ],
  // Dynamic routes put their title and description in params.
  transformPageData(pageData) {
    const p = pageData.params as any
    if (p?.title) pageData.title = p.title
    if (p?.description) pageData.description = p.description
  },
  transformHead({ pageData }) {
    const route = pageData.relativePath.replace(/(^|\/)index\.md$/, '$1').replace(/\.md$/, '')
    const url = SITE_URL + '/' + route
    const title = pageData.title ? `${pageData.title} | ${SITE_TITLE}` : SITE_TITLE
    const desc = pageData.description || SITE_DESC
    const head: HeadConfig[] = [
      ['link', { rel: 'canonical', href: url }],
      ['meta', { property: 'og:title', content: title }],
      ['meta', { property: 'og:description', content: desc }],
      ['meta', { property: 'og:url', content: url }],
      ['meta', { property: 'og:type', content: 'article' }],
    ]
    const ld = (pageData.params as any)?.jsonld
    if (ld) head.push(['script', { type: 'application/ld+json' }, JSON.stringify(ld)])
    return head
  },
  themeConfig: {
    siteTitle: 'cverif-hww',
    logo: '/favicon.svg',
    nav: [
      { text: 'Results', link: '/results/' },
      { text: 'Vendors', link: '/vendors/' },
      { text: 'Methodology', link: '/docs/methodology/' },
      { text: 'About', link: '/docs/about/' },
      { text: 'cverif', link: 'https://github.com/KarpelesLab/cverif' },
    ],
    sidebar: {
      '/docs/': [
        {
          text: 'Documentation',
          items: [
            { text: 'About', link: '/docs/about/' },
            { text: 'Methodology', link: '/docs/methodology/' },
            { text: 'Constant time', link: '/docs/constant-time/' },
            { text: 'Findings format', link: '/docs/findings-format/' },
            { text: 'cverif issues', link: 'https://github.com/KarpelesLab/cverif/issues' },
            { text: 'Adding a target', link: '/docs/adding-a-target/' },
          ],
        },
      ],
      ...Object.fromEntries(
        cat.vendors.map((v) => [
          `/${v.id}/`,
          [
            {
              text: v.name,
              link: `/${v.id}/`,
              items: v.devices.map((d) => ({ text: d.name, link: `/${v.id}/${d.model}/` })),
            },
          ],
        ]),
      ),
    },
    socialLinks: [{ icon: 'github', link: REPO }],
    search: { provider: 'local' },
    outline: { level: [2, 3] },
    footer: {
      message: 'Results are produced by scripts anyone can re-run. MIT licensed.',
      copyright: 'Karpelès Lab Inc.',
    },
  },
})
