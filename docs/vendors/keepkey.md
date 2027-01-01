# KeepKey

Repository: <https://github.com/keepkey/keepkey-firmware> (LGPLv3). Facts below were checked
against the repository at tag `v7.16.0` (commit `4f94a63b`, 2026-10-15, the head of `master`
when this was written), the tags `v7.14.2` and `v7.14.3`, and the published release files.
Research date: 2026-12-04; targets written and run (to extract) 2026-12-05, section 6.

**Verdict: the most feasible of the four, and close to the Trezor One pipeline.** The firmware
is C only, for a Cortex-M3, built in a Docker image pinned by digest, and the vendor publishes
the source commit and the expected payload hash with each recent release. The main extra work
is a 256-byte header parser and getting `libopencm3`, which is prebuilt inside the build
image, into the source bundle.

## 1. Device, MCU, published images

| item | value | source |
|---|---|---|
| device | KeepKey (one model) | |
| MCU | STM32F205, 1 MiB flash (Cortex-M3, no FPU) | `include/keepkey/board/memory.h` (flash map, `FLASH_TOTAL_SIZE` 1 MiB); `cmake/caches/device.cmake` (`-mcpu=cortex-m3 -msoft-float`) |
| secure element | none | |

Flash layout (`include/keepkey/board/memory.h`):

| range | content | published? |
|---|---|---|
| `0x08000000`–`0x08003FFF` | bootstrap (`tools/bootstrap/`) | no (factory only) |
| `0x08004000`–`0x0800FFFF` | storage | — |
| `0x08020000`–`0x0805FFFF` | bootloader (`tools/bootloader/`) | only inside `blupdater.bin` (below) |
| `0x08060000`–`0x080FFFFF` | firmware: 256-byte metadata header, code from `0x08060100` | yes, every release |

Published images:

- **Firmware**: `firmware.keepkey.bin` on each GitHub release (multi-coin). From v7.14.3
  there is also a Bitcoin-only build, `firmware.keepkey.bitcoin-only.bin` (v7.14.3 is a
  Bitcoin-only release; multi-coin devices stay on v7.14.2, per its release notes).
- **Bootloader**: never published on its own. It is shipped as the payload of
  `blupdater.bin`, a firmware-format image (`tools/blupdater/`) that writes the bootloader
  it carries. The last one is bootloader 2.1.4, attached to release `v7.3.2`
  (tags `v7.3.2` and `bl_v2.1.4` are the same commit `0591b1ce`, 2022-04-19). Its sha256
  `6bb7cfd2…78e620` is the one the KeepKey Vault manifest lists for `bl_v2.1.4`
  (`keepkey/keepkey-vault`, `firmware/releases.json`). `CMakeLists.txt` at `v7.16.0` already
  says bootloader 2.1.5, which has not been released.
- Older releases (5.x–6.x) also carried `binaries.tar.bz2` + `.sig`, and variant images
  (`firmware.salt.bin`, `variant.fox.bin`); not relevant now.

## 2. Release channel

- Download: GitHub releases, `https://github.com/keepkey/keepkey-firmware/releases/download/<tag>/<file>`.
  KeepKey's docs (<https://docs.keepkey.com/docs/firmware>) point there for "installable
  firmware". The desktop apps carry their own copies: `keepkey/keepkey-vault`
  `firmware/releases.json` / `manifest.json` still list v7.10.0 as latest and mirror the
  binaries in that repository, so the GitHub release is the authoritative channel to fetch.
- Versioning: tags `vX.Y.Z` (signed annotated tags since at least v7.14.2; tagger
  "highlander"). `t_releases` can list releases through the GitHub API and keep those with a
  `firmware.keepkey*.bin` asset. Tags without a release exist (`v7.16.0` as of this writing),
  and so do releases without firmware (`v7.1.5`, `v6.2.0-hotfix.0`, `emulator-dylib-latest`).
- Metadata, from v7.14.0 on (bodies read for v7.14.1 to v7.14.3; v7.14.0 only for its commit):
  - the release body states `Source commit: <40 hex>` and the tag, the exact build command,
    and `Expected hash:` of the payload (`tail -c +257 file | sha256`);
  - from v7.14.1, an attached `HASHES.txt` with the full-file sha256, the payload sha256 and
    the commit;
  - v7.14.0 names its source commit `810f0d3f` (which the tag resolves to) and, separately,
    the merge commit on `master`; the pipeline should check the tag against the first;
  - GitHub's own asset digests (`sha256:` in the API).
  Releases up to v7.10.0 have only the binary and a short body, so the commit can only
  come from the tag.
- Signatures: three secp256k1 ECDSA signatures inside the image (3-of-5 keys, slots given in
  the header; public keys in `include/keepkey/board/pubkeys.h`). No detached signature or PGP.

Checked: v7.14.3 `firmware.keepkey.bitcoin-only.bin` is 362396 bytes, sha256
`74b6b2d0…5ecbec`, both as in `HASHES.txt`; the release names commit `f58ba5d4…`, which is
what tag `v7.14.3` resolves to.

## 3. Image format

From `include/keepkey/board/memory.h` (comment and `app_meta_td`), `tools/firmware/header.s`
and `lib/board/signatures.c`:

| offset | size | field | in a local build | in the release |
|---|---|---|---|---|
| `0x00` | 4 | magic `KPKY` | same | same |
| `0x04` | 4 | `codelen` = file size − 256 (linker symbol `_codelen`) | same | same |
| `0x08` | 3 | signature key indices (1..5) | `0 0 0` | e.g. `1 2 3` |
| `0x0B` | 1 | `sig_flag` (preserve storage) | `1` | `1` |
| `0x0C` | 4 | `meta_flags` | `0` | `0` |
| `0x10` | 48 | reserved | zero | zero |
| `0x40` | 3×64 | signatures (r‖s) | zero | signatures |
| `0x100` | `codelen` | code: vector table at `0x08060100` | | |

- The image is loaded at `0x08060000` (`FLASH_META_START`); the header is part of the ELF
  (section `.header` from `header.s`), so the transplant covers it like Trezor One's.
- What is signed (`signatures_ok()`): `sha256(code[0:codelen])`, each of the three signatures
  checked with `ecdsa_verify_digest` against `pubkey[index-1]`. The header itself is not
  signed.
- To get the local build from the release: zero bytes `0x08`–`0x0A` and `0x40`–`0xFF`.
  The vendor's own check skips the whole header (`tail -c +257`), which is the same thing
  plus the unsigned header fields.
- Header checks (`fwimage.py keepkey`): magic, `codelen == len − 256`, indices distinct in
  1..5, and the three ECDSA signatures (secp256k1, over `sha256(code)`, the digest taken as is,
  as trezor-crypto's `ecdsa_verify_digest`) against the keys in the tag's `pubkeys.h`.
  `unsigned.bin` zeroes the indices and signatures; `code.bin` is the payload, at `0x08060100`.
  (`memory.h`'s comment on `FLASH_APP_START` says `0x0806_0200`; it is `0x08060100`.)

Checked on v7.14.3: magic `KPKY`, `codelen` `0x0005869c` = 362396 − 256, indices 1/2/3,
`sig_flag` 1; the vector table at file offset `0x100` has reset handler `0x0806049f`.

## 4. Build

- Documented procedure (`README.md`, and each recent release body):
  `git checkout <tag> && git submodule update --init --recursive &&
  ./scripts/build/docker/device/release.sh` (add `-DKK_BITCOIN_ONLY=ON` for the
  Bitcoin-only image), then `tail -c +257 bin/firmware.keepkey.bin | sha256sum`.
- Environment: `release.sh` runs `kktech/firmware@sha256:7438e539…7fa2` (pinned by digest at
  v7.14.2 and later; v7.10.0 and earlier used the mutable tag `kktech/firmware:v15`). The
  image (`Dockerfile`) has GNU Arm `10-2020-q4-major`, protoc 3.5.1, nanopb 0.3.9.8, and
  **`libopencm3` prebuilt at image build time** (branch `docker-v9` of `keepkey/libopencm3`).
- Build system: CMake with `cmake/caches/device.cmake`; flags `-mthumb -mcpu=cortex-m3
  -msoft-float -ffunction-sections -fdata-sections -fno-common -fstack-protector-all -Os
  -std=gnu99`, linked with `--gc-sections` against `libopencm3_stm32f2`, newlib (`-lc -lm`).
  The build embeds the git commit (`GIT_SHA1`), so it must be built from the tag checkout.
- Reproducibility:
  - claimed by the vendor (release bodies give an expected payload hash; `docs/Release.md`
    has the maintainers build on several machines and compare);
  - known exceptions: v6.2.2 and v6.3.0 did not reproduce (issue #212, cited in
    `README.md`); releases before v6.1.0 have no header slot in the local build;
  - WalletScrutiny (<https://old.walletscrutiny.com/hardware/keepKey>): "reproducible" for
    7.1.7 (2021-07-31, after maintainer instructions to drop one token JSON file) and for
    7.10.0 (2025-02-28). The current page (<https://walletscrutiny.com/hardware/keepKey>,
    dated 2026-10-30, version 7.14.3) shows verdict `sourceavailable` with no new build
    result, so 7.14.x has no independent reproduction on record there. Not rebuilt here.

## 5. Language split

All firmware code is C, plus a little assembly:

- `lib/` (board, firmware, transport, variant, rand): KeepKey's own C. C++ in the tree is only
  tests, fuzzers and the emulator.
- `deps/crypto/trezor-firmware` (KeepKey's fork of trezor-firmware, submodule; only its
  `crypto/` is used): trezor-crypto, largely shared with Trezor One.
- generated nanopb `.pb.c` from `deps/device-protocol`.
- `deps/qrenc/QR-Code-generator`.
- `deps/sca-hardening/SecAESSTM32`: ANSSI's masked AES, `aes.c` plus `affine_aes.S`
  (hand-written assembly).
- `libopencm3` (C, outside the tree, in the build image).
- newlib/libgcc from the toolchain.

So in principle the whole image is a cverif target. The best parts are the same as Trezor
One's: trezor-crypto, the protobuf handling and the signing flows. Results on trezor-crypto
functions can be compared with Trezor One's directly.

The bootloader (`tools/bootloader/`, plus `lib/board`, trezor-crypto, libopencm3) is also
C only and a good second target, but its image is published only as the payload of
`blupdater.bin` (see the plan).

## 6. Targets: `keepkey/keepkey` and `keepkey/keepkey-btconly`

`targets/keepkey/common.sh` holds the steps; `keepkey.sh` (multi-coin, `firmware.keepkey.bin`)
and `keepkey-btconly.sh` (`firmware.keepkey.bitcoin-only.bin`, from v7.14.3) set the asset and
the extra cmake option. Run on 2026-12-05: `keepkey/keepkey 7.14.2` and
`keepkey/keepkey-btconly 7.14.3`, steps fetch, source, build, extract. **Both reproduce.**

| step | what it does |
|---|---|
| `t_releases` | GitHub releases API: the releases with the target's asset |
| `t_fetch` | the asset (checked against GitHub's digest) and `HASHES.txt`; `Source commit:` and `Expected hash:` from the release body; fails unless the file's full and payload (`tail -c +257`) sha256 agree with `HASHES.txt` and the body, and the two name the same commit |
| `t_source` | shallow clone of the tag, which must resolve to that commit; `git submodule update --init --recursive` as the vendor says (it pulls the whole trezor-firmware fork with micropython and its submodules, ~1.5 GB, though only `crypto/` is built); submodule commits in `source.json` |
| `t_build` | multi-coin: `scripts/build/docker/device/release.sh` unmodified; Bitcoin-only: the release notes' command (release.sh's `docker run` with `-DKK_BITCOIN_ONLY=ON`). The payload must equal the published one (`official.json`). The container release.sh leaves (no `--rm`) is removed. Then the instrumented rebuild (below) |
| `t_extract` | `fwimage.py keepkey`, with the keys from the tag's `pubkeys.h`; transplant at `0x08060000` (the header is the ELF's `.header` section) |

The instrumented rebuild runs in the same pinned image, at the same paths (`/root/keepkey-firmware`,
read-only, and `/root/build`), with wrappers for `arm-none-eabi-{gcc,g++,cc,c++,ar}` first on
`PATH` before `cmake` runs, so that cmake records the wrapper as the compiler (no compile
database is needed), and `make -j`. Before that it rebuilds the image's prebuilt **libopencm3**
(`/root/libopencm3`: `make clean && make`, as the Dockerfile did) with the wrappers on. The
rebuilt `libopencm3_stm32f2.a` has the same members, byte for byte, as the image's (the
archive file differs: ar timestamps), and the firmware linked from it is identical, so
libopencm3's 21 linked units come with their sources. The image's libopencm3 is a clean
checkout of `keepkey/libopencm3` branch `docker-v9` at `bcfdcc09` (the branch's current head).
`.s` files are assembled with `-x assembler-with-cpp` (cmake's `CMAKE_ASM_FLAGS`; `isr.s` has
`#ifdef`s), so the target adds their preprocessed text to the bundle as `export_bundle.py` does
for `.S`.

Two fixes outside the target came with it: `export_bundle.py` now maps the members of archives
made with `ar q` (CMake's `ar qc`; before, every CMake archive member was "without source"), and
`linkmap.py` finds an archive member's object outside the archive's directory (CMake keeps the
archives in `build/lib`, the objects under each target's `CMakeFiles/`).

Results of the run:

| | 7.14.2 multi-coin | 7.14.3 Bitcoin-only |
|---|---|---|
| published sha256 | `caa53bd4…19d68df` | `74b6b2d0…5ecbec` |
| payload sha256 (= vendor build) | `45fe90c1…f533e9fa` | `4cf84bfe…87488f64` |
| codelen | 593876 | 362140 |
| key indices; signatures | 1, 2, 3; all three verify | 1, 2, 3; all three verify |
| `unsigned.bin` = vendor build, transplant | identical, 0 bytes differ, nothing uncovered | identical, 0 bytes differ, nothing uncovered |
| units in the bundle | 166: 145 from the KeepKey tree (14 of them generated `.pb.c`, 5 assembly), 21 libopencm3 | 129 |
| functions (distinct FUNC addresses in flash, newlib/libgcc included) | 1348 | 1085 |
| image by origin (`composition.txt`) | C 92.5 %, toolchain libraries 6.3 %, assembly 1.1 % | C 88.8 %, toolchain 9.2 %, assembly 1.9 % |

Every linked input from the build tree has its source in the bundle; only newlib, libnosys and
libgcc members have none (toolchain libraries, as for the other targets).

Notes for the verify step and the findings:

- **Prebuilt code**: libopencm3 is built inside the vendor's image, not from the release's
  source tree (see above: rebuilt and identical). The `.pb.c` files are generated by the
  image's nanopb 0.3.9.8 generator; the generated sources are in the bundle. The trezor-firmware
  submodule also vendors libopencm3 and secp256k1-zkp, which are not built.
- `-fstack-protector-all` with a plain global `__stack_chk_guard` (`lib/board/keepkey_board.c`,
  set from `random32()` in `keepkey_main.c`): expect a cverif issue fixed in 0.1.5 (false `MISMATCH` on
  every function with a canary), as on Trezor One. The firmware's linker script also defines
  `__stack_chk_guard = _ram_end - 8`, which overrides the C variable's address: the canary
  lives at `0x2001f7f8`, the same address as `_stack`, the initial process stack pointer
  (the stack grows down from there, so the word is just above the stack, not in it).
- `include/keepkey/board/winusb_defs.h` uses `u"..."` literals: expect a cverif issue fixed in 0.1.4 on `winusb.c`.
- `affine_aes.S` (SecAESSTM32, ANSSI's masked AES) and `memcmp_cst.S` (`lib/board`) are
  hand-written assembly.
- `CT_SPECS`: `trezor-crypto`. KeepKey's storage is its own (`lib/firmware/storage.c`), so
  `trezor-storage` doesn't apply, and secp256k1-zkp isn't linked.

Not done: verify and report (days of CPU, to be scheduled); releases before v7.14.0 (no source
commit in the metadata, mutable `kktech/firmware:v15` image); the bootloader (only inside
`blupdater.bin`, see section 4 and below).

Bootloader as a separate target, still to do: build `blupdater.elf` and `bootloader.elf` at
`v7.3.2`, check the release's `blupdater.bin` (a `KPKY` image) against the build, locate the
payload (`payload.bin` = `objcopy -O binary bootloader.elf`) inside it, and verify the payload
at `0x08020000` against the bootloader's bundle. Building a 2022 tag with the `v15` image may
or may not still reproduce; not tried.

**Priority: high.** First of the four to implement (done up to extract).

### Verification

With cverif 0.2.11 (2027-01-02) the same as with 0.2.10 (2026-12-31, `-fhosted`, `--compiler gcc-10.2.1`): 931 functions proved, 84.0% of
the code bytes, 78.2% of source statements and branches; 3 mismatches (13 with 0.2.9):
`parseType` (a store reaching the linker-placed guard, #272), `strrchr` and `memcheck`, as
before; the same 55 constant-time violations. With cverif 0.2.9 (2026-12-29, same run shape): 933 functions proved, 83.7% of the code
bytes, 77.7% of source statements and branches; 13 mismatches, all cverif false alarms or the
`memcheck` case below; 4 are new, `parseType` and three `confirm`/`review` wrappers, each a
store or callee cverif lets reach the linker-placed `__stack_chk_guard`
([cverif#272](https://github.com/KarpelesLab/cverif/issues/272), as on the Trezor One).
Constant time: 55 violations; the multipliers explore paths again, so the Cortex-M3 `umull`
reports are back (low, as below). The 0.1.10 run:

`keepkey/keepkey 7.14.2` (cverif 0.1.10, 2026-12-08, one run over all units with
`--compile-commands`): 959 functions proved, 80.4% of the code bytes (70.4% of source
statements and branches; with 0.1.8: 946, 78.5%, 72.0%). All 1230 initialised-data objects
match; `coins.c`, skipped by 0.1.8, is read (its parenthesised string initializers,
[cverif#102](https://github.com/KarpelesLab/cverif/issues/102), fixed). 5 mismatches, none a
difference between the published firmware and its source
(`results/keepkey/keepkey/7.14.2/findings.json`):

- 4 cverif false alarms, filed: `qrcodegen_makeNumeric`, `qrcodegen_makeAlphanumeric`,
  `solana_inspectTx` and `pb_dec_fixed_length_bytes` `memset` a buffer given by pointer, and
  cverif lets the fill reach `__stack_chk_guard` (0x2001f7f8, just above the main stack), so
  the binary's canary check calls `__stack_chk_fail`. The stack-protector assumption 0.1.8
  applied no longer covers a library fill
  ([cverif#110](https://github.com/KarpelesLab/cverif/issues/110), reproduced in five lines).
- 1 the source leaves open: `memcheck` compares the address of a local, which the compiler
  places.

The five false alarms of 0.1.8 are gone, their issues fixed in 0.1.9: `memcmp_s` (#75),
`webusb_control_vendor_request` (#77) and `cosmos_validate_unsigned_decimal` (#79) are proved,
`pin_request` (#76) and `dsConfirm` (#84) bounded; `usb_standard_get_descriptor`, which needed
an aliasing store, is bounded.

Constant time (77 violations; 78 with 0.1.8). cverif 0.1.10 lists every violation of a claim
(not only the first) and checks callees in other units, so each function's list was classified.
The build defines `NDEBUG` (no assert branch in `bn_cmov` or `bn_cnegate`, unlike the Trezor
core builds).

- Low-severity timing dependence: the Cortex-M3's variable-time `UMULL`/`UMLAL` on secret
  limbs, as on Trezor One. In ECDSA this is `bn_fast_mod`, `bn_multiply_reduce_step` and
  `bn_multiply_long` on the Jacobian coordinates. In Ed25519 it is `curve25519_mul`/`square` on
  `R = rB`, and `mul256_modm`/`barrett_reduce256_modm` (also through `expand256_modm`) on the
  secret scalar and nonce. A second one: AES table lookups in flash behind the ART data cache,
  in `aes_encrypt`/`aes_decrypt` and the key schedule. cverif still lists only AES's
  round-count branch: in a long function its list stops after the first violations without
  saying so ([cverif#111](https://github.com/KarpelesLab/cverif/issues/111)); with the round
  count public it reports the first table load, and the disassembly has the other 223.
- Secret-selected loads from SRAM, where no difference is expected (no cache in front of
  SRAM). These are `point_multiply`'s `pmult[digit]`, and `bn_inverse_fast`'s pointer choice
  among its locals (`BN_INVERSE_FAST_TERNARY`), which upstream documents as not constant in
  memory access.
- Declassified: the `k = 0` special case, the RFC 6979 rejection of an out-of-range candidate,
  and fresh randomness: `generate_k_random`'s rejection loop and, new with 0.1.10, `random32`'s
  `while (new == last)` (`lib/rand/rng.c:79`, also via `reset_rng`). `last` is the previous
  output, which went into the blinding factor or the random Z; the loop is the RNG's
  repeated-output test, and its time reveals only whether a fresh 32-bit sample equals it
  (probability 2^-32), a sample that is then discarded. AES's round count is a spec too broad.
- 37 cverif false alarms, all
  [cverif#74](https://github.com/KarpelesLab/cverif/issues/74) (still open in 0.1.10): a
  callee checked for its callers' secrets takes a pointer into secret memory, and the whole
  object behind it, as secret (`memzero`'s `explicit_bzero` pointer, SHA-2's bit count and the
  `usedspace` derived from it, Keccak's position and block size, `curve->a`, `bn_mod`, the
  affine point helpers that build `pmult` from the public point). ed25519-donna's
  `U32TO8_LE`/`U8TO32_LE` are now checked as callees
  ([cverif#78](https://github.com/KarpelesLab/cverif/issues/78), fixed): `contract256_modm` is
  proved constant time.

With cverif 0.2.11 (2027-01-02), `keepkey/keepkey-btconly 7.14.3`: 750 functions proved, 75.4% of
the code bytes, 70.5% of source statements and branches; 1 mismatch (the same with 0.2.10; 11 with 0.2.9), `strrchr`, as
before; 9 functions `not_sure` on `__has_builtin(__builtin_add_overflow)`, which cverif leaves open
whatever the compiler; the same 58 constant-time violations.
With cverif 0.2.9 (2026-12-29), `keepkey/keepkey-btconly 7.14.3`: 750 functions proved,
75.1% of the code bytes, 70.1% of source statements and branches; 11 mismatches, all cverif
false alarms: 3 new from the linker-placed `__stack_chk_guard`
([cverif#272](https://github.com/KarpelesLab/cverif/issues/272)) and `generateOTP`, GCC's
`strlen(s) == 0` folded into `s[0] == 0`
([#265](https://github.com/KarpelesLab/cverif/issues/265), fixed after 0.2.9). Constant time:
58 violations; the Cortex-M3 `umull` reports are back (low). The 0.1.10 run:

`keepkey/keepkey-btconly 7.14.3` (cverif 0.1.10, 2026-12-08, one run over all units with
`--compile-commands`): 737 functions proved, 73.3% of the code bytes (67.7% of source
statements and branches; with 0.1.8: 727, 72.8%, 67.8%; with 0.1.5: 713, 69.9%, 60.9%). All
999 initialised-data objects match. 3 mismatches, none a difference between the published
firmware and its source (`results/keepkey/keepkey-btconly/7.14.3/findings.json`): the
`__stack_chk_guard` false alarm of 7.14.2 on `qrcodegen_makeNumeric`,
`qrcodegen_makeAlphanumeric` and `pb_dec_fixed_length_bytes`
([cverif#110](https://github.com/KarpelesLab/cverif/issues/110)).

The six mismatches of 0.1.8 are gone, their issues fixed in 0.1.9: `memcmp_s` (#75),
`webusb_control_vendor_request` (#77) and `address_to_script_pubkey` (a counterexample reading
past the end of `addr_raw`, #81) are proved; `pin_request` (#76), `bip32_node_to_string` (two
literals compared with `strcmp`, folded in the source, #80) and `usb_standard_get_descriptor`
(the libopencm3 strict-aliasing case) are bounded. Unsupported functions went from 9 to 2.
Its trezor-crypto is newer (`cdc05beb`; 7.14.2: `03d8a55a`): `point_multiply` and
`ecdsa_get_public_key33`/`65` check the scalar's range first.

Constant time (80 violations; 81 with 0.1.8), classified as in 7.14.2: 25 low-severity
Cortex-M3 `UMULL`/`UMLAL` dependences (ECDSA and Ed25519, including `ed25519_publickey*`,
`curve25519_scalarmult_basepoint` and, new, `expand256_modm`), and the AES flash tables (low,
behind the round-count branch, which is all cverif lists:
[cverif#111](https://github.com/KarpelesLab/cverif/issues/111)); 7 secret-selected SRAM loads
(`pmult[digit]`, `bn_inverse_fast`); 9 declassified (key range and `k = 0`, RFC 6979
rejection, fresh randomness, and, new with 0.1.10, `random32`'s repeated-output test, also via
`reset_rng`); 4 spec too broad (AES round count); 35 cverif false alarms
([cverif#74](https://github.com/KarpelesLab/cverif/issues/74), still open). The
`U32TO8_LE`/`U8TO32_LE` false alarms are gone
([cverif#78](https://github.com/KarpelesLab/cverif/issues/78), fixed): `contract256_modm` and
`expand_raw256_modm` are proved constant time.
