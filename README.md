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

| Vendor | Target | Firmware | Status |
|---|---|---|---|
| Trezor | `trezor/t1b1` Model One | legacy, C, Cortex-M3 | reproduces (1.14.3); cverif 0.1.10: 971 functions proved, 71.6% of code bytes (71.3% of source statements); 2 mismatches, both cverif false alarms (a `memset` taken to overwrite the stack guard, filed; 0.1.8's 7 gone); constant time: low-severity timing dependence of the Cortex-M3's variable-time multiplies (`umull`/`umlal`/`smull`) on secret limbs in trezor-crypto's bignum, Ed25519/curve25519 and libsecp256k1, and AES table lookups in flash behind the enabled ART data cache (low) |
| Trezor | `trezor/t3t1boot` Safe 5 bootloader | C + Rust UI | reproduces (2.1.16); cverif 0.1.10: 606 functions proved, 50.2% of code bytes (78.4% of source statements); no mismatch (19 with 0.1.5, all but one cverif false alarms); no constant-time violation |
| Trezor | `trezor/t3t1` Safe 5 | core: C + MicroPython + Rust (C verified) | reproduces (2.13.1); cverif 0.1.10 (one run per part): 2140 functions proved, 76.8% of source statements (65.9% of code bytes); 7 mismatches (8 with 0.1.8, 29 with 0.1.5), 6 cverif false alarms and 1 needing undefined behaviour; constant time: the `bn_cmov`/`bn_cnegate` assert branch (low; every NIST P-256 signature's nonce and key, and now reported in the kernel's Optiga PIN stretching; fixed upstream after 2.13.1), the kernel hash-to-curve's `bn_legendre` early return (low) and AES key-expansion S-box lookups (low); `init_linker_sections`' self-defeating canary (latent, low) |
| Trezor | `trezor/t2t1` Model T | core: C + MicroPython + Rust (C verified), Cortex-M4 | reproduces (2.13.1); cverif 0.1.8 (3 h per flag group): 2003 functions proved, 77.5% of source statements (43.0% of code bytes); 6 mismatches (28 with 0.1.5), 5 cverif false alarms and 1 needing undefined behaviour; constant time: the `bn_cmov`/`bn_cnegate` assert branch on NIST P-256 nonces and keys (low, fixed upstream after 2.13.1); single-cycle multiplies on the Cortex-M4; the flash data cache is off, so AES table lookups are uniform, and `pmult` is in uncached SRAM (info); `init_linker_sections`' self-defeating canary (latent, low) |
| Trezor | `trezor/t2b1` Safe 3 rev. A | core: C + MicroPython + Rust (C verified), Cortex-M4 | reproduces (2.13.1); cverif 0.1.8 (3 h per flag group): 1912 functions proved, 77.5% of source statements (46.7% of code bytes); 9 mismatches (25 with 0.1.5), 8 cverif false alarms and 1 needing undefined behaviour; constant time: the `bn_cmov`/`bn_cnegate` assert branch (low; P-256 nonces and keys, kernel Optiga PIN stretching; fixed upstream after 2.13.1); single-cycle multiplies on the Cortex-M4; flash data cache off, AES lookups uniform; `init_linker_sections`' self-defeating canary (latent, low) |
| Trezor | `trezor/t3b1` Safe 3 rev. B | core: C + MicroPython + Rust (C verified), Cortex-M33 | reproduces (2.13.1); cverif 0.1.10 (one run per part): 1910 functions proved, 77.3% of source statements (71.9% of code bytes); 8 mismatches (8 with 0.1.8, 27 with 0.1.5), 7 cverif false alarms and 1 needing undefined behaviour; constant time: the `bn_cmov`/`bn_cnegate` assert branch (low; NIST P-256 nonces and keys, and now reported in the kernel's Optiga PIN stretching; fixed upstream after 2.13.1), the kernel hash-to-curve's `bn_legendre` early return (low) and AES key expansion through the ICACHE (low); `init_linker_sections`' self-defeating canary (latent, low) |
| Trezor | `trezor/t2t1boot`, `trezor/t2b1boot`, `trezor/t3b1boot` bootloaders | C + Rust UI | reproduce (2.1.16, 2.1.18, 2.1.18); cverif 0.1.10: 545, 506, 557 functions proved (49.3%, 54.6%, 54.6% of code bytes; 83.4%, 80.4%, 76.1% of source statements); no mismatch (with 0.1.5: 18, 11, 11, all cverif false alarms); no constant-time violation |
| Trezor | `trezor/t3w1boot` Safe 7 bootloader | C + Rust UI, `TRZQ` header | reproduces (2.1.16); cverif 0.1.10: 933 functions proved, 49.5% of code bytes (80.2% of source statements); 1 mismatch, a cverif false alarm (`-fsingle-precision-constant` ignored, [cverif#126](https://github.com/KarpelesLab/cverif/issues/126)); 0.1.8's `fb_queue_take` (undefined behaviour) is proved; no constant-time violation |
| Trezor | `trezor/t3w1` Safe 7 | core: secmon + kernel + coreapp (C verified), Cortex-M33 | reproduces (2.13.1; embedded secmon 1.0.16 too); cverif 0.1.10 (one run per part): 2846 functions proved, 77.5% of source statements (49.6% of code bytes); 8 mismatches (13 with 0.1.8, 67 with 0.1.5): 6 cverif false alarms, 1 needing undefined behaviour, 1 real difference of low severity (`init_linker_sections` clears the stack guard its own canary is checked against; latent, in every core kernel); the secmon's Tropic01 PIN code, unread with 0.1.8, is verified; constant time: the `bn_cmov`/`bn_cnegate` assert branch (P-256 nonces and keys; secmon: Optiga PIN stretching), the secmon hash-to-curve's `bn_legendre` early return, AES-GCM's GHASH branching on the hash key H (Tropic01 channel, Host Protocol) and AES key expansion (all low) |
| OneKey | `onekey/pro-bootloader` Pro bootloader | C | reproduces (2.8.4); cverif 0.1.10 (one run): 888 functions proved, 77.9% of code bytes (72.9% of source statements; no unit skipped); 1 mismatch (3 with 0.1.8, 29 with 0.1.5): a source bug where C leaves the value open (`flash_write_words` checks an uninitialised buffer against flash before filling it; no effect on security); 0.1.8's 2 false alarms gone; constant time: one low-severity timing leak (trezor-crypto's `bn_cmov`/`bn_cnegate` asserts compiled into branches on the secret condition, built without `NDEBUG`; reached with the MCU–SE session's ephemeral ECDH key) |
| OneKey | `onekey/pro` Pro | Trezor core fork, Cortex-M7 | reproduces (4.21.0); cverif 0.1.10 (one run, 3 h deadline): 4684 functions proved, 73.2% of code bytes; 18 mismatches (25 with 0.1.8): 14 cverif false alarms, 2 needing undefined behaviour, 2 real differences of low severity (the naked `SVC_Handler`/`PendSV_Handler` get a stack-canary store that overwrites the interrupted context's stacked R1; not reached in production builds); constant time: the `bn_cmov`/`bn_cnegate` assert branch (low), reached with the ephemeral SE-session and SCP11 keys, and AES table lookups in flash behind the D-cache in the SE channel (low, by inspection) |
| OneKey | `onekey/classic1s` Classic 1S | Trezor legacy fork, Cortex-M4 (GD32F470) | reproduces (3.21.0); cverif 0.1.10: 1870 functions proved, 85.8% of code bytes (62.1% of source statements; `config.c` skipped by cverif, filed); 1 mismatch, a cverif false alarm (0.1.8's 5 gone); constant time: no leak established (single-cycle multiplies on the Cortex-M4; secret-indexed table lookups, `pmult` in SRAM and AES key-schedule tables in flash: info; SE frame lengths and the RNG's repeated-output test declassified) |
| KeepKey | `keepkey/keepkey` KeepKey | C, Cortex-M3 (Trezor One-derived) | reproduces (7.14.2); cverif 0.1.10: 959 functions proved, 80.4% of code bytes (70.4% of source statements); 5 mismatches, 4 cverif false alarms (a `memset` taken to overwrite the stack guard, filed) and 1 needing unspecified behaviour (0.1.8's 5 false alarms gone); constant time: low-severity Cortex-M3 `umull` dependence on secret limbs (ECDSA as Trezor One, and Ed25519), and AES table lookups in flash behind the ART data cache (low) |
| KeepKey | `keepkey/keepkey-btconly` KeepKey Bitcoin-only | C, Cortex-M3 | reproduces (7.14.3); cverif 0.1.10: 737 functions proved, 73.3% of code bytes (67.7% of source statements); 3 mismatches, all cverif false alarms (a `memset` taken to overwrite the stack guard, filed; 0.1.8's 6 mismatches gone); constant time: the same low-severity Cortex-M3 `umull` dependence (ECDSA and Ed25519), and AES table lookups in flash behind the ART data cache (low) |
| Coldcard, BitBox, Keystone | | | documented in docs/vendors/, no target yet |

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

Everything downloaded or built goes to `work/` (ignored by git). Vendor builds take from
minutes to an hour the first time (their Docker environments are large, tens of GB of
images in all). The build step of Trezor core and OneKey needs the network (Rust crates,
submodules, Nix).

| variable | meaning | default |
|---|---|---|
| `HWW_WORK` | where downloads, checkouts, builds and runs go | `work/` |
| `HWW_JOBS` | cverif's parallel jobs (and build jobs) | all cores |
| `HWW_TIMEOUT` | deadline of each cverif flag group, seconds; functions unfinished at it are `BOUNDED`; 0: none | 1800 |
| `HWW_WORK_LIMIT` | cverif's effort budget per function (`--work-limit`); lower: faster, more `BOUNDED` | cverif's (500000) |
| `HWW_TIME_LIMIT` | cverif's per-function wall-clock safety net (`--time-limit`); wide, so that the deterministic work limit decides even on a loaded machine | 1800 |
| `HWW_CACHE` | cverif `--cache` directory: an interrupted or extended run keeps what finished | none |
| `HWW_VERIFY_ARGS` | extra `lib/hww/verify.py` options, e.g. `--keep` to merge again the groups already run with the same command (after a change to the merge) | none |
| `HWW_CT_SPECS` | constant-time specs to apply instead of the target's `CT_SPECS` (empty: none) | the target's |
| `CVERIF` | a cverif binary to use instead of the pinned release | the pin |

cverif is the slow part: about 100 s of CPU per function on average at the default work
limit with cverif 0.1.3 (0.1.4 and 0.1.5 are faster: the T3T1 bootloader took 45 minutes at 64 jobs with 0.1.3, 18 with 0.1.4, 13 with 0.1.5, 17 with 0.1.8, which tries more), so a whole firmware is hours to days of CPU.
Use many cores, a cache, and a deadline that fits; the flag groups of a run go one after
the other. To finish a run whose groups hit the deadline, run `verify report` again with
the same `HWW_CACHE` and a longer `HWW_TIMEOUT`.

The cverif release is pinned in [tools/cverif.pin](tools/cverif.pin) and installed from
crates.io (`bin/hww setup`), so a given result can be reproduced exactly. Each result
records the cverif that verified it; `bin/hww stale` lists the results verified with a
release other than the pin, which are due to be re-run.

### Queue

What is to be run (each `bin/hww run <target> <version>`, every step, then triage the
mismatches and constant-time violations in the result's `findings.json`, see
[docs/findings.md](docs/findings.md), and `python3 -I lib/hww/findings.py check results`).
Every target above was verified with cverif 0.1.8 between 2026-12-07 23:55 and 2026-12-08
07:07 (three runs at a time, 64 jobs each, started only while the machine's load and free
memory allowed; 3 hours per flag group, `HWW_TIMEOUT=10800`, every function tried, the rest
`BOUNDED`), and every mismatch and constant-time violation is triaged in the result's
`findings.json`. With 0.1.5 (2026-12-06) the same targets had 2 to 20 times as many mismatches (487 in all, against 99 now),
nearly all cverif false alarms since fixed. To extend a result, run it again with the same
`HWW_CACHE` and a longer `HWW_TIMEOUT`.

Known cverif problems that still cost coverage or give false alarms are filed as
[cverif issues](https://github.com/KarpelesLab/cverif/issues) (#16 on; #16 to #68 are fixed in
0.1.8, later ones are fixed upstream or open); a result's `findings.json` names the issue
behind each false alarm (`cverif_issue`).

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
