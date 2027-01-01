# OneKey (Trezor core forks): Pro

Repository: <https://github.com/OneKeyHQ/firmware-pro> (GPLv3, a fork of Trezor's
`trezor-firmware` "core"). Facts below were checked against tag `v4.21.0` (commit
`251a1b76`, the firmware) and tag `bootloader-v2.8.4` (commit `3542e8c4`, the bootloader),
the published release files and OneKey's app update channel. Research date: 2026-12-04.
Targets: [`onekey/pro`](../../targets/onekey/pro.sh) (firmware) and
[`onekey/pro-bootloader`](../../targets/onekey/pro-bootloader.sh).

The OneKey Touch shares the code base (an older branch); it is not covered here. The OneKey
Pro 2 (`pro2` in the app channel, `.okpkg` packages) is a different code base and format.

**Verdict.** The firmware **reproduces bit for bit** from the tagged source with the
vendor's CI recipe (signature and code hashes aside), the header's hashes cover the whole
image, and the image the OneKey app installs is the GitHub release asset. Most of the image
is not C: 61% of its bytes are MicroPython frozen bytecode, and there is a precompiled
fingerprint library without source. The C part (about 0.84 MB of code) is what cverif
verifies. The vendor's own `build-docker.sh` cannot build the Pro at all and pulls an
unpinned image from a personal Docker Hub account; the reproducible route is the CI
workflow's Nix environment, which is what the targets use.

## 1. Device, MCU, published images

| item | value | source |
|---|---|---|
| MCU | STM32H747 (Cortex-M7 core used; FPv5 double precision, `-mfloat-abi=hard`) | `core/SConscript.firmware` (`CPU_CCFLAGS`), `core/Makefile` (`PRODUCTION_MODEL = H`) |
| secure element | THD89 (two applications, `0x10` and `0x13`), firmware published encrypted | release assets `thd89_*.align.signed.enc.bin` |
| other | BLE chip (own image format, `FIRMWARE_IMAGE_MAGIC_BLE`), fingerprint sensor | `core/embed/trezorhal/image.h` |

Flash layout (`core/Makefile`, `core/embed/firmware/memory_H.ld`,
`core/embed/bootloader/memory.ld`):

| range | content | published? |
|---|---|---|
| `0x08000000`, 128 KiB | boardloader | no (built by CI, never released) |
| `0x08020000`, 256 KiB | bootloader: TC2B header, code, `.padding` (`0xDEADBEEF`) | yes, `bootloader-v*` releases |
| `0x08060000`–`0x081DFFFF` | firmware part 1: vendor header, TC2F header, `.flash` (all code), `.data` | yes |
| `0x90000000` (QSPI) | firmware part 2, `.flash2`: copied to SDRAM `0xD1C00000` at boot; data only (frozen bytecode, secp256k1-zkp tables) | yes (same file) |

## 2. Release channel

- **GitHub releases** of `OneKeyHQ/firmware-pro`: tag `v<version>` with asset
  `pro.<version>-Stable-<MMDD>-<commit7>.signed.bin`, the Bitcoin-only build under
  `v<version>-btc`, the bootloader under `bootloader-v<version>`
  (`pro.bootloader.<version>-Stable-<MMDD>-<commit7>.signed.bin`). GitHub gives a sha256
  digest per asset; `t_fetch` checks it. The commit is named only by the 7 hex digits in the
  asset name; `t_source` checks that the tag resolves to a commit starting with them.
  `<MMDD>` is the build date (`core/Makefile`: `date +%m%d`; for 4.21.0 it is 0626, the date
  of the `build-pro` CI run on that commit).
- **The OneKey app** reads `https://data.onekey.so/config.json`, key `pro`, `firmware-v8`:
  for 4.21.0 it serves `pro.4.21.0-...-251a1b7_thd89_app_..._thd89_appfp_....bin` from
  `web.onekey-asset.com`, which is the GitHub image followed by the two THD89 images (sha256
  `3691168e...`, identical to the GitHub asset of the same name). Its `fingerprint` field is
  empty. The bootloader entry (`bootloaderResource`) is byte-identical to the GitHub asset;
  it says `bootloaderVersion` 2.8.3 and `displayBootloaderVersion` 2.8.4 (the image header
  says 2.8.4). `t_fetch` records and checks the app's file against the GitHub image.
- Older releases (before v4.14) sometimes publish only a combined firmware+SE file, or an
  unsigned `.bin` next to the signed one; the targets match only the standalone signed asset
  and fail otherwise.

## 3. Image format

From the source (`core/embed/firmware/header.S`, `core/embed/trezorhal/image.{h,c}`,
`python/src/trezorlib/firmware.py`, `core/tools/headertool.py`), checked against the
published files. OneKey changed Trezor's magics and hash, so a Trezor core parser does not
apply as is; `fwimage.py onekey-core` reads it.

**Vendor header** (`OKTV`, 1536 bytes for the production one): Trezor's TRZV layout with a new
magic. 4.21.0's is byte-identical to `core/embed/vendorheader/vendorheader_onekey_signed.bin`
in the tree: 7 public keys, `vsig_m` = 4, vendor string `OneKey`, signed (sigmask `0x59`)
by the keys built into the bootloader.

**Firmware header** (`TC2F`, 1024 bytes):

| offset | field |
|---|---|
| 0x000 | magic `TC2F` (bootloader: `TC2B`) |
| 0x004 | hdrlen = 0x400 |
| 0x008 | expiry = 0 (the bootloader refuses anything else) |
| 0x00C | codelen: everything after the header, both flash parts (`_codelen` in the linker script) |
| 0x010 | Trezor version (firmware: 2.99.99.99; bootloader: its own version, 2.8.4) |
| 0x014 | fix version |
| 0x018 | OneKey version (4.21.0.0; 0 in the bootloader) |
| 0x01C | hash_block: 0 means 256 KiB chunks (512 KiB if the code is over 4 MiB) |
| 0x020 | 16 × 32-byte **BLAKE2s** chunk hashes; the chunk grid starts at the vendor header (the first chunk is shorter by the headers); unused slots zero |
| 0x220 | purpose (0 general, 1 Bitcoin-only) |
| 0x224 | minimum SE version (4.21.0: 1.1.7) |
| 0x228 | reserved (391 bytes, zero), then build_id (16 bytes, zero) |
| 0x3BF | sigmask, 64-byte Ed25519 CoSi signature over BLAKE2s(header with sigmask and signature zeroed) |

The firmware header is checked against the vendor header's keys (4 of 7; 4.21.0 is signed
with sigmask `0x6a`, keys 2, 4, 6, 7). The local build leaves the hashes and hash_block
zero; CI fills them with `headertool.py -h` and signs. `fwimage.py` checks every chunk hash
against the published code (all 16 match for firmware 4.21.0 and bootloader 2.8.4) and
compares the image with the build after zeroing the signature, the hashes and hash_block.
Signatures are not checked cryptographically.

The file is the objcopy of `.vendorheader .header .flash .data` padded with zeros to
`0x081E0000`, followed by `.flash2` (`SConscript.firmware`). Sections with contents in RAM
(`.sram1`, `.sram3`, `.exram`: LVGL buffers the source initialises) are not in the image;
the transplant leaves them as built.

## 4. Build environment, reproducibility, and the Docker image

**`build-docker.sh` does not build the Pro.** At v4.21.0 it supports only `-f touch|mini|classic`,
clones another repository (`OneKeyHQ/onekey-firmware`) inside the container instead of using
the checkout, and starts with `docker pull lyxyx/onekey-build`:

- `lyxyx/onekey-build` is on a **personal Docker Hub account**, referenced by its mutable
  `:latest` tag, **not pinned by digest** (Docker Hub: one tag, `latest`, digest
  `sha256:a800c8567f999ab7efb26462ed955a495cf15d471094ef864bd5857745d5aaa0`, pushed
  2023-06-13, tag immutability off, 1052 pulls).
- It **cannot be rebuilt from the repository**. Its lower layers match the repo's
  `Dockerfile` (Ubuntu 20.04 plus packages) up to `ENV USER=root`, but the Dockerfile's Nix
  install step is not there; the top layer (273 MB, created by `/bin/bash`) is a
  `docker commit` of an interactive session. That layer holds a Nix 2.16.1 single-user
  install (from an `./install.sh` of unknown origin, run through a local HTTP/SOCKS proxy),
  a nixpkgs-unstable channel, `libfaketime` 0.9.10 built from an unverified tarball and
  installed in `/usr/local`, and the session's own `/root/.bash_history`, which records all
  of this.
- Since the toolchain comes from `shell.nix` (pinned) at build time, the image mostly
  supplies Nix itself, but whoever controls that account can change what every
  `build-docker.sh` user runs.

**The release images come from CI.** `.github/workflows/build-pro.yml` (on push to `main`):
Nix 2.23.3 installed on `ubuntu-latest`, `nix-shell` with `ci/shell.nix` (nixpkgs, the Rust
nightly 2023-04-14 from rust-overlay, and the SDL nixpkgs pinned by tarball hash; Python
packages by `poetry.lock`; Rust crates by `Cargo.lock`), `poetry run make -C core
build_boardloader build_bootloader build_firmware` with `PRODUCTION=1`, then
`headertool.py -h -S 1:$SECRET_1 -S 2:$SECRET_2`. That CI signature (two keys, from GitHub
secrets) is not the release signature: the published image is signed 4 of 7, so it was
re-signed outside the workflow. The CI run for 251a1b7 (2026-06-26) still exists; its logs
and artifacts have expired.

**What the targets do**: a container of our own, `nixos/nix:2.23.3` pinned by digest, with
`ci/shell.nix` realised into it (`onekey-pro-env:<hash>`), the checkout mounted at CI's path
(`/home/runner/work/firmware-pro/firmware-pro`, `HOME=/home/runner`), then CI's make
commands unmodified. One impurity had to be supplied: `tools/version.sh` (which makes the
boardloader and bootloader version strings that go into `BUILD_ID` and the file name) runs
`/usr/bin/cpp`, the CI runner's preprocessor outside the Nix environment; the image links
the GCC 11 `cpp` of `shell.nix` there. Without it the version is silently empty
(`BUILD_ID="bootloader.-251a1b7"`), which changes the bootloader's bytes.

**Result: firmware 4.21.0 and bootloader 2.8.4 reproduce.** The published firmware image
with the signature, sigmask, code hashes, hash_block and hdrlen zeroed is byte-identical to
the local build (sha256 of both `29b836352cb7d3caccabb6a0345b52ad5e2952ae3557157df816ec9e037f42e8`;
the image as published is `a04ab7ff...`); the same holds for the bootloader, whose
`header.S` writes hdrlen 0x3f8 where `headertool.py` writes 0x400. The instrumented rebuild (compiler calls
logged) is identical too, and so is the relink with a map. Nothing in the build depends on
the date except the output file name.

**In the tree, not from source**: `core/embed/fp_sensor_wrapper/libFpalgorithm.a` (the
fingerprint algorithm, 4 objects, linked whole-archive: 44 KB of the image);
`core/embed/vendorheader/vendorheader_onekey_signed.bin` (data, signed);
`core/embed/firmware/bootloader.bin`, a stale Trezor-format bootloader (`TRZB`, version
2.0.3) that is linked as `.bootloader` but discarded by `--gc-sections` (the linker script
no longer places it and `bl_check.c`'s functions are not called): not in the image.

## 5. Language split

From the link map of 4.21.0 (`lib/hww/linkmap.py`; bytes of the image by origin):

| origin | bytes | share | note |
|---|---:|---:|---|
| MicroPython frozen bytecode (generated C arrays, `frozen_mpy.o`) | 2,355,803 | 61.4% | `.flash2`; the wallet logic, compiled from Python by `mpy-cross`: out of scope |
| C | 1,362,163 | 35.5% | 842,978 code, 513,852 read-only data, 1,609 initialised data |
| fingerprint library (`libFpalgorithm.a`, no source) | 44,008 | 1.1% | out of scope |
| Rust (`libtrezor_lib.a`) | 31,703 | 0.8% | 10,312 code; protobuf, MicroPython glue; out of scope |
| toolchain libraries (newlib nano, libm, libgcc) | 25,232 | 0.7% | no source in the tree |
| assembly (`startup.S`, `vectortable.s`, `util.s`, `gchelper_m3.s`, secp256k1's `field_10x26_arm.s`), headers | 5,056 | 0.1% | |
| linker fill, vendor header | 12,735 | 0.3% | |

Out of scope for cverif, and counted as unverified: the frozen bytecode, Rust, the
fingerprint library, the toolchain libraries, and everything that runs on the other chips
(THD89 SE images, published encrypted; BLE firmware, not published here).

## 6. Results

With the cverif in `tools/cverif.pin` (0.1.8). Triage of every mismatch
and constant-time violation is in each result's `findings.json`; vendor-wide findings in
[results/onekey/findings.json](../../results/onekey/findings.json).

**Bootloader 2.8.4** ([results](../../results/onekey/pro-bootloader/2.8.4/),
[findings](../../results/onekey/pro-bootloader/2.8.4/findings.json)): reproduces (fields of
the signing step zeroed, including `hdrlen`, which `headertool.py` rewrites from 0x3f8 to
0x400). With cverif 0.2.11 (2027-01-02): the same as 0.2.10. With cverif 0.2.10 (2026-12-31): 934 functions proved, 84.5% of code bytes (84.9% of
source statements and branches), the same 47 constant-time reports; 1 mismatch, `flash_write_words`
(below): `recv_msg_async_parse` (#278) is `BOUNDED`. With cverif 0.2.9 (2026-12-29): 933 functions proved, 84.8% of code bytes (85.3% of
source statements and branches); 2 mismatches, `flash_write_words` (below) and
`recv_msg_async_parse`, which `--explain` does not explain and the code does not support
(memzero then memcpy, in the source's order; [cverif#278](https://github.com/KarpelesLab/cverif/issues/278));
the new constant-time reports are `mini_snprintf` on its format literal (`ct-coarse-memory`).
With cverif 0.1.10 (one run over the 135 units, each with its own flags): 888
functions proved, 77.9% of code bytes (72.9% of source statements and branches); 748
initialised objects compared, none differs. With 0.1.8: 851 functions, 75.7% of code bytes,
3 mismatches; with 0.1.5: 714 functions, 70.3%, 29 mismatches, all cverif false alarms, and
9 of 135 units skipped. No unit is skipped now (0.1.8 skipped the HAL's `stm32h7xx_ll_fmc.c`,
with an `#if` inside a macro's arguments). The assembly (`startup.s`, `util.s`,
`vectortable.s`) is proved instruction for instruction; `header.S` is data only. Only
`process_msg_EmmcDirList` is `UNSUPPORTED` (a VLA bound in a cast; 28 functions with 0.1.8).
`mini_vsnprintf`, whose nested functions GCC keeps out of line, is a false mismatch when
verified alone ([cverif#125](https://github.com/KarpelesLab/cverif/issues/125)) and
`BOUNDED` in the full run.

1 mismatch, not a difference between the binary and the source: a source bug where C leaves
the value open. `flash_write_words` checks an uninitialised buffer against flash before it
copies the data into it. The check is meaningless, but writes to erased flash always pass
it, and a bad write still fails its read-back comparison. No security effect; unchanged on
OneKey's default branch. 0.1.8's two cverif false alarms (`interpolate_color`, a static
function GCC compiled for its callers' range; `check_file_contents`, an argument evaluation
order C leaves open) are gone.

Constant time, 45 violations (with 0.1.10 every violation of a function is listed): one small
**timing leak**: trezor-crypto's `bn_cmov` and
`bn_cnegate` open with `assert((int)(cond == 1) | (int)(cond == 0))`, meant to be
branch-free; the bootloader is built without `NDEBUG` and GCC compiles it into two branches
on the secret `cond`, which `point_multiply` passes from the scalar's digits once per window.
The secret scalar here is the ephemeral ECDH key of the MCU–SE session-key exchange
(`se_sync_session_key_ex`), a fresh key per session, and the difference is about a cycle per
call. Trezor fixed the assert upstream (`assert(cond <= 1)`, trezor-firmware `7829d7c7`,
2026-11-16); OneKey was pointed to that commit on 2026-12-06. Secret-indexed loads
(`pmult[digit]` in `point_multiply` on the stack, Gladman AES's tables built at boot in
`.bss` and used by `aes_encrypt_key128` and the rounds) are in DTCM (`0x2000xxxx`), which is
not cached on the Cortex-M7, so they should not show in timing (info).

The other violations:
- by design: rejection sampling, key-range checks, branches on SE frame lengths, padding and
  transfer status (visible on the bus), and the SE's MAC check with `memcmp` (a wrong MAC
  halts the device and the session key is fresh per session);
- spec too broad: the AES round count;
- cverif false alarms: `umull`/`umlal` on the Cortex-M7, and public data cverif takes as
  secret in callees (the SE's public key, curve constants, the I2C handle and its registers,
  [cverif#74](https://github.com/KarpelesLab/cverif/issues/74); every global once a secret
  is stored into one, `SystemCoreClock` in the SE driver's delay,
  [cverif#114](https://github.com/KarpelesLab/cverif/issues/114)).

**Firmware 4.21.0** ([results](../../results/onekey/pro/4.21.0/),
[findings](../../results/onekey/pro/4.21.0/findings.json)): reproduces (the published image
with signature, sigmask, code hashes, `hash_block` and `hdrlen` zeroed is byte-identical to
the build, sha256 `29b83635...`); the app's channel serves it with the THD89 SE firmware
appended. With cverif 0.2.11 (2027-01-01; one run, 16-hour deadline, finished in 7.9 hours with nothing cut, where 0.2.9 and 0.2.10 were cut at 16 hours, [cverif#267](https://github.com/KarpelesLab/cverif/issues/267)): 4308 functions proved, 79.7% of code bytes (77.6% of source statements and branches), 40325 initialised objects compared, none reported. 16 mismatches: the two `naked` handlers' canary store (below, unchanged), `HAL_JPEG_InfoReadyCallback` comparing unfilled fields on a `NULL` handle the HAL never passes (unspecified behaviour), and 13 cverif false alarms: the stack guard placed in a caller's object or changing across calls ([cverif#272](https://github.com/KarpelesLab/cverif/issues/272)), print callbacks set to a function of another type, calls to a read-only function merged on the source side (a regression, [cverif#305](https://github.com/KarpelesLab/cverif/issues/305)), a field GCC keeps across a callee that stores nothing ([cverif#306](https://github.com/KarpelesLab/cverif/issues/306)), a stack slot two locals share ([cverif#307](https://github.com/KarpelesLab/cverif/issues/307)), and a callee's pointer taken to equal an unescaped local ([cverif#308](https://github.com/KarpelesLab/cverif/issues/308)). The `mp_to_ptr` reports (#123) are gone. Constant time: 130 violations, now including the AES key expansion for 192- and 256-bit keys (key-byte table loads in cached flash, the same **low-severity** leak as the AES tables below, now reported by cverif); the two SE status-word branches are declassified by design. With cverif 0.1.10 (one run over the 529 units, each with its own flags, 3-hour
deadline): 4684 functions proved, 73.2% of code bytes (63.5% of source statements and
branches); 40321 initialised objects compared, one reported: MicroPython's frozen-module
table, in the segment copied from QSPI flash to SDRAM at boot, which cverif takes as outside
the image (a cverif limit, not a difference; the computed-goto table is checked only to point
into `mp_execute_bytecode`). With 0.1.8: 4549 functions, 71.6% of code bytes, 25 mismatches;
with 0.1.5: 4187 functions, 66.4%, 67 mismatches. No unit is skipped (0.1.8 skipped
`lv_label.c`, which starts with a UTF-8 byte-order mark, and `stm32h7xx_ll_fmc.c`).
`se04_get_version` is not verified: its block-scope static shares its name with those of
seven functions the link discards
([cverif#122](https://github.com/KarpelesLab/cverif/issues/122)).

18 mismatches: 14 cverif false alarms (12 in the LVGL bindings, where a `memcpy` call after
the buffer callback is left unmatched, a regression since cverif 0.1.9,
[cverif#123](https://github.com/KarpelesLab/cverif/issues/123); an argument placed over
another object; the frozen-module table in SDRAM read as unknown), 2 needing inputs that are
undefined behaviour (an output area overlapping the object it is computed from, stack-depth
arithmetic), and **2 real
differences, low severity**: `SVC_Handler` and `PendSV_Handler` are
`naked` (assembly only), yet with `-fstack-protector-all` GCC emits a canary store,
`str r3, [sp, #4]`, before their first instruction. With no frame, `[sp, #4]` is the
exception frame's stacked R1: the handler overwrites the interrupted code's R1 with
`__stack_chk_guard` (and `SVC_SET_PRIORITY` reads its priority from it). Neither runs in
4.21.0 in production: the firmware runs privileged, so no `svc` is executed, and PendSV is
pended only by the USB VCP's Ctrl-C hook, a debug-only interface. The handlers are unchanged
on the default branch (checked 2026-12-09). The 0.1.8 false alarms (`isnan` and `abs`
expected inline, `memset` calls paired wrong next to VLAs, a static function not fitted to
its callers' constant argument, `&p->member` wrapping round to `NULL`, the literal pool after
an assembly handler's last `bl`) are gone.

Constant time, 142 violations (137 with 0.1.8, 16 with 0.1.5; with 0.1.10 every violation of
a function is listed and callees are checked for the secrets their callers give them): the
same `bn_cmov`/`bn_cnegate` assert branch as in the bootloader (built without `NDEBUG`):
**low-severity timing leak**, reached here with the ephemeral ECDH keys of the SE session and
of the SCP11 channel to the Lite card (signing is done in the SE). `pmult[digit]` loads are
in DTCM (info). Not reported by cverif but found by inspection (0.1.10 still lists only the
round-count branch of the long AES functions): Gladman AES's tables (20 KB) are in internal
flash in the firmware (unlike the bootloader, where they are in DTCM), and the firmware
enables the 16 KB D-cache (`trezorhal/flash.c:122`), so the SE channel's AES under the session
key indexes cached flash with key and state bytes: **low-severity timing leak**, the class
found in Trezor One, KeepKey and the Trezor Safe 5/7. The rest: key-validity checks, SE frame
lengths, status words and padding, the PIN's length (shown on screen anyway), the SE's MAC
check with `memcmp` (a wrong MAC halts the device and the session key is fresh per boot), the
RNG's continuous test and rejection sampling, and libsecp256k1's public-key code (by design);
the AES round count (spec too broad); `umull` on the Cortex-M7 (no published timing; taken as
fixed-latency), the assembly field multiply, and public data cverif takes as secret in
callees (pointers and whole pointees,
[cverif#74](https://github.com/KarpelesLab/cverif/issues/74); every global once a secret is
stored into one, `SystemCoreClock` in the SE driver's delay,
[cverif#114](https://github.com/KarpelesLab/cverif/issues/114); a `NULL` passed in a register,
[cverif#112](https://github.com/KarpelesLab/cverif/issues/112)), including the whole display
path of the wipe-code screen reached from `se_verifyPin_ex` (cverif false alarms).

## 7. Open questions

- Where and how are releases signed? The CI signs with two keys from GitHub secrets; the
  release carries a 4-of-7 signature. The process between the CI artifact and the release
  asset is not public.
- The CI's build environment depends on the runner's `/usr/bin/cpp`; a build on a machine
  without one produces different bootloader bytes without failing.
- `libFpalgorithm.a` has no source in the repository: what is it built from, and with what?
- The app channel's `bootloaderVersion` (2.8.3) disagrees with the image (2.8.4); harmless
  if it is only a minimum, but undocumented.
- Signatures are not verified cryptographically here (the vendor header's against the
  bootloader's keys, the firmware header's against the vendor header's 4-of-7 keys).
