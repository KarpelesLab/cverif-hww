# cverif-hww

Open, repeatable verification of the firmware that hardware-wallet vendors publish,
against the source code they publish, using [cverif](https://github.com/KarpelesLab/cverif).

A reproducible build shows that *a* build of the published source gives the published
bytes. It does not say what those bytes do: it trusts the compiler, the build
environment the vendor chose, and every binary blob in the tree. A miscompilation, or a
compromised toolchain, reproduces perfectly. cverif closes that gap from the other side.
It reads the C source and the machine code, both on their own terms, never running or
trusting a compiler, and **proves** function by function that the code in the published
image computes what the source says, for every input. So it checks two things at once:
that the image is the published code, and that the compiler didn't change what that code
means. For cryptographic code it also proves that the compiler kept it **constant time**:
the published code's timing doesn't depend on keys, nonces or PINs
([docs/constant-time.md](docs/constant-time.md)). Code the proofs don't reach shows up as
unverified bytes, and code that differs shows up with a concrete input that demonstrates
the difference.

**Results: https://karpeleslab.github.io/cverif-hww/** (one page per vendor, device and
release, built from [results/](results/) by [site/](site/)).

This repository holds the scripts that do this end to end for each wallet (download,
source checkout, vendor build, image extraction, cverif, report), the documentation of
how it is done, and the [results](results/).

## Status

| Vendor | Device | Firmware | Status |
|---|---|---|---|
| Trezor | Model One (`trezor/t1b1`) | legacy, C, Cortex-M3 | pipeline working |
| Trezor | Model T, Safe 3/5/7 | core: C + MicroPython + Rust | planned (C parts only) |
| OneKey | Pro, Classic 1S, Touch, Classic, Mini | Trezor forks | planned |
| Coldcard | Mk4, Q | MicroPython + C | planned |
| BitBox | BitBox02 | C + Rust | planned |
| Keystone | 3 Pro | C | planned |
| KeepKey | KeepKey | C | planned |

See [docs/vendors/](docs/vendors/) for what is known about each vendor's release
channel, image format and build, and [results/](results/) for the verification reports.

## How it works

For one published release of one device, `bin/hww run <target> <version>` runs these steps:

1. **fetch**: download the signed image from the vendor's official channel and record
   what the vendor's release metadata says about it (hash, fingerprint, source commit).
2. **source**: check out the source at the tag the vendor gives for that release, and
   check that the tag resolves to the commit the vendor's metadata names.
3. **build**: run the vendor's own reproducible-build procedure, unmodified. Then rebuild
   once more inside the same container with every compiler and archiver call recorded,
   check that this rebuild is identical, and export the **source bundle**: every file
   the compiler read for each translation unit that the final link pulled in (sources,
   headers, generated headers, toolchain headers), with its compile flags and the link map.
4. **extract**: strip the signed headers off the published image, check the header's
   hashes against the code, and compare the result with the rebuild.
5. **verify**: run cverif on the **published** code bytes at their load address, with the
   symbol table from the link map, against the source bundle. Translation units are
   grouped by compile flags and verified group by group, then the results are merged.
6. **report**: write `results/<target>/<version>/` with a summary, per-function
   results, and the manifest (sha256) of every source file verified.

The symbol table only says where functions start. cverif proves each function on its
own against the published bytes, so it does not have to trust the build. The
reproducible build is what makes the symbol table exact; where a vendor's build doesn't
reproduce, `cverif --discover` recovers functions from the stripped image instead.
The method, the trust model, and what a result does and does not establish are in
[docs/methodology.md](docs/methodology.md).

## Running it

Needs: Linux x86-64, Docker (running, user in the `docker` group), git, curl, jq,
python3, and a Rust toolchain with the `x86_64-unknown-linux-musl` target (to install the
pinned cverif release as a static binary).

```
bin/hww list                          # known targets
bin/hww releases trezor/t1b1          # published versions
bin/hww run trezor/t1b1 1.14.3        # every step
bin/hww run trezor/t1b1 1.14.3 verify report   # some steps
```

Everything downloaded or built goes to `work/` (ignored by git; override with
`HWW_WORK`). Vendor builds take from minutes to an hour the first time (their Docker
environments are large); cverif uses `HWW_JOBS` cores (default: all).

The cverif release is pinned in [tools/cverif.pin](tools/cverif.pin) and installed from
crates.io, so a given result can be reproduced exactly; each result names the release.

## Layout

```
bin/hww                 the driver
lib/common.sh           shell helpers (download, checkout, pinned cverif)
lib/container/          run inside vendor build containers: compiler-call logger, bundle exporter
lib/hww/                host-side Python (standard library only): image formats, verify, report
targets/<vendor>/       one script per device, plus the vendor's shared steps
docs/                   methodology, per-vendor notes, how to add a target
results/                published results, one directory per target and version, with findings.json
site/                   the results website (VitePress), deployed to GitHub Pages by .github/workflows/site.yml
```

To preview the site locally: `cd site && npm install && npm run dev`.

## License

MIT, see [LICENSE](LICENSE). Vendor sources and firmware are not redistributed here;
the scripts download them from their official locations.
