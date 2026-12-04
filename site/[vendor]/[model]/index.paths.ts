import { catalog, pct, SITE_URL } from '../../.vitepress/hww.mts'

export default {
  watch: ['../../.data/catalog.json'],
  paths() {
    return catalog().vendors.flatMap((v) =>
      v.devices.map((d) => {
        const r = d.releases[0]
        return {
          params: {
            vendor: v.id,
            model: d.model,
            vendorName: v.name,
            d,
            title: `${d.name} firmware: verification results`,
            description: r
              ? `${d.name} (${d.desc.split(',').slice(1).join(',').trim()}): latest verified release ${r.version}, ${r.proved} of ${r.functions} functions proved against the source, ${pct(r.binary_coverage)} of code bytes, build ${r.reproducible ? 'reproducible' : r.reproducible === false ? 'not reproducible' : 'not checked'}.`
              : `${d.name}: ${d.desc}. No release verified yet.`,
            jsonld: { '@context': 'https://schema.org', '@type': 'WebPage', name: d.name, url: `${SITE_URL}/${v.id}/${d.model}/` },
          },
        }
      }),
    )
  },
}
