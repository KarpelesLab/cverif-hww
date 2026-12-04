import { catalog, result, pct, SITE_URL } from '../../../.vitepress/hww.mts'

export default {
  watch: ['../../../.data/results/**/*.json', '../../../.data/catalog.json'],
  paths() {
    const cat = catalog()
    return cat.vendors.flatMap((v) =>
      v.devices.flatMap((d) =>
        d.releases.map((r) => {
          const page = result(d.target, r.version)
          const repro = r.reproducible ? 'the build reproduces the published image' : r.reproducible === false ? 'the build does not reproduce the published image' : 'reproducibility not checked'
          return {
            params: {
              vendor: v.id,
              model: d.model,
              version: r.version,
              vendorName: v.name,
              page,
              release: r,
              kinds: cat.kinds,
              verdicts: cat.verdicts,
              title: `${d.name} ${r.version}: firmware verified against source`,
              description: `${d.name} firmware ${r.version}: ${repro}; ${r.proved} of ${r.functions} functions proved equal to the published source by cverif (${pct(r.binary_coverage)} of code bytes); ${r.mismatches} mismatch(es) reported, ${r.verdicts.untriaged || 0} untriaged.`,
              jsonld: {
                '@context': 'https://schema.org',
                '@type': 'Report',
                name: `${d.name} ${r.version} firmware verification`,
                datePublished: r.date,
                about: { '@type': 'Product', name: d.name, brand: { '@type': 'Brand', name: v.name } },
                url: `${SITE_URL}/${v.id}/${d.model}/${r.version}/`,
              },
            },
          }
        }),
      ),
    )
  },
}
