# Coldcard (Coinkite)

Repository: <https://github.com/Coldcard/firmware>. Facts below were checked against
`master` at commit `fab5f64a` (2026-11-17), the release tag `2026-09-30T2026-v5.6.3`
(commit `3e32e32a`), and the published files of that release. Research date: 2026-12-04;
targets written and run 2026-12-19, section 7.

**Verdict: feasible for the bootloader, partial value for the main firmware.** The
bootloader is plain C for a Cortex-M4, published byte for byte in the repository (with the
vendor's disassembly listing) and inside every factory DFU: a small, high-value target. The
main firmware reproduces with `make repro`, but most of the wallet logic is MicroPython
bytecode, which cverif cannot verify; cverif covers the C under it (the MicroPython VM,
libngu crypto, Coldcard's C modules).

**Status (2026-12-19): four targets written, all reproduce** (section 7): the bootloaders
byte for byte with Arm GCC 10.3-2021.10, which their published ELF's `.comment` points to;
the main firmware with the vendor's `make repro`.

## 1. Devices, MCUs, published images

| device | MCU | firmware line | notes |
|---|---|---|---|
| Mk4 | STM32L4S5 (Cortex-M4F) | "Mk" firmware 5.x (`-mk-`) | Coinkite no longer sells it; still supported |
| Mk5 | STM32L4S5, same firmware as Mk4 | same `-mk-` image (`hw_compat` = Mk4 \| Mk5) | `README.md`: "Firmware built for Mk5, supports the Mk4 without any functional differences" |
| Q | STM32L4S5 (Cortex-M4F) | "Q" firmware 1.x (`-q1-`, version suffix `Q`) | |
| Mk3 and older | STM32L4 (not checked further) | 4.x, branch `v4-legacy` | still gets fixes (4.2.0, 2026-07-31) |

MCU: `stm32/COLDCARD_MK4/mpconfigboard.mk` and `stm32/COLDCARD_Q1/mpconfigboard.mk`
(`CMSIS_MCU = STM32L4S5xx`); bootloader `stm32/mk4-bootloader/Makefile`
(`-mcpu=cortex-m4 -DSTM32L4S5xx`). Secure elements: SE1 = Microchip ATECC608, SE2 = Maxim
DS28C36B (`docs/security-model.md`); their firmware is the chip vendors' and not published.

Each release publishes, per hardware line:

- `<date>T<time>-v<version>-mk-coldcard.dfu`: the signed main firmware (one DfuSe element at
  `0x08020000`);
- `<date>T<time>-v<version>-mk-coldcard-factory.dfu`: the same plus the **bootloader** as a
  second element at `0x08000000` (114688 bytes);
- the same pair with `-q1-` for the Q. "Edge" releases (`6.6.2X`, `6.6.2QX`) have no factory
  file.

The bootloader binaries are also committed in the repository:
`stm32/mk4-bootloader/releases/<ver>/bootloader.{bin,dfu,lss}` (current 3.3.0) and
`stm32/q1-bootloader/releases/<ver>/` (current 1.1.0); `<ver>.txt` gives their sha256 and the
build time and commit (`3.3.0 time=20260305.091240 git=master@e35f60ed`). The Mk firmware
build uses `BOOTLOADER_VERSION = 3.3.0` (`stm32/MK-Makefile`) to make the factory DFU.

Checked: the bootloader element of `2026-09-30T2026-v5.6.3-mk-coldcard-factory.dfu` is
byte-identical to `stm32/mk4-bootloader/releases/3.3.0/bootloader.bin`
(sha256 `6bb9350a…43618`).

## 2. Release channel

- Download: `https://coldcard.com/downloads/<file name>` (linked from
  <https://coldcard.com/docs/upgrade>; `stm32/repro-build.sh` fetches from there too).
- Naming and versioning: the file name starts with the release timestamp, which is also the
  git tag: file `2026-09-30T2026-v5.6.3-mk-coldcard.dfu` ↔ tag `2026-09-30T2026-v5.6.3`. Mk and
  Q releases of the same day have different tags and commits (`2026-09-30T2025-v1.5.3Q` is
  `4e5ba883`). Tags are annotated (tagger Peter D. Gray) but not GPG-signed.
- Hashes: `releases/signatures.txt` in the repository is a PGP clear-signed list of sha256 for
  every DFU file (and the change logs). This is the authoritative metadata; it names no commit
  (the tag does). `t_releases` can read the file names from it.
- Signature: one secp256k1 signature inside the firmware header (below). Public keys:
  `stm32/keys/0N.pubkey.*`; key 0 is a public test key whose private half is in the repository
  (`stm32/keys/00.pem`), production releases use key 1.

Checked: both v5.6.3 Mk files downloaded match `signatures.txt`
(`b3a28430…c865b`, `5c05c0b8…6f2fb2`).

## 3. Image format

DFU container: standard DfuSe (prefix `DfuSe`, one target, elements with address and size,
16-byte suffix with CRC). `cli/signit.py split` takes out the elements.

The firmware element (`stm32/sigheader.h`, `cli/signit.py`):

| range (from `0x08020000`) | content |
|---|---|
| `0x0000`–`0x3F7F` | MicroPython ISR vectors (`firmware0.bin`, section at `0x08020000`, `stm32/COLDCARD_MK4/layout.ld`), padded with `0xFF` |
| `0x3F80`–`0x3FFF` | 128-byte header `coldcardFirmwareHeader_t` at `0x08023F80` |
| `0x4000`– | body (`firmware1.bin`, linked at `0x08024000`), padded with `0xFF` to a multiple of 512 |

Header (`<I8s8sIIII8s20s64s`): magic `0xCC001234`, timestamp (BCD-like, from the release
time), version string, `pubkey_num`, `firmware_length` (= element size), `install_flags`,
`hw_compat` (`0x28` = Mk4 \| Mk5 for the "mk" line), `best_ts`, reserved, `signature`.
The signature is over `sha256(sha256(image without its last 64 header bytes))`, i.e. the
whole image including the header except the signature itself.

To compare with a local build: `make repro` signs the local build with key 0, so
`pubkey_num` (header offset 20) and the signature differ; the vendor's `check-repro`
(`stm32/shared.mk`) masks the whole header region (`hexdump` lines `0x3F80`–`0x3FF0`).
For this pipeline: set `pubkey_num` and the signature to zero on both sides and require
everything else to be equal.

The header is written by `signit`, not by the linker: the ELF has sections in
`0x08020000`–`0x08023F7F` and from `0x08024000`, so the transplant will report
`0x08023F80`–`0x08023FFF` (and the `0xFF` padding) as published bytes no section covers;
these are accounted for by the header parser.

Checked on v5.6.3: magic, version `5.6.3`, `pubkey_num` 1, `firmware_length` 1110016 =
element size, `hw_compat` `0x28`.

The bootloader element is a raw image at `0x08000000` (`objcopy --pad-to --gap-fill 0xff`,
`stm32/mk4-bootloader/Makefile`); it carries no signature header (it is the root of
trust; how it is protected on the device was not reviewed here).

## 4. Build

- Documented procedure (`README.md`, `docs/notes-on-repro.md`): check out the tag, put the
  published DFU in `releases/` (or let the script download it), `cd stm32 && make -f
  MK-Makefile repro` (or `Q1-Makefile`). This builds a Docker image from
  `stm32/dockerfile.build`, runs `stm32/repro-build.sh` in it on a read-only copy of the tree,
  rebuilds, signs with key 0, and compares with the published file (`check-repro`), ending
  with "You have built a bit-for-bit identical copy".
- Environment: `alpine:3.16.0` plus `gcc-arm-none-eabi` and `newlib-arm-none-eabi` with
  **Alpine edge/testing** added as a repository, and Python packages from `requirements.txt`
  at build time. The toolchain is therefore not pinned by the Dockerfile. In practice
  (checked 2026-12-19) edge/testing no longer has these packages (`gcc-arm-none-eabi` is in
  edge/community, 16.2.0), so apk takes them from v3.16's own community repository, a frozen
  set: `gcc-arm-none-eabi-11.2.0-r2`, `newlib-arm-none-eabi-4.2.0.20211231-r1`,
  `binutils-arm-none-eabi-2.38-r0`, which is what the published 5.6.3 and 1.5.3Q were built
  with (they reproduce). Should edge/testing get the package again, the build would silently
  change compiler. `SOURCE_DATE_EPOCH` is taken from the DFU file name.
- Build system: MicroPython's stm32 port (`external/micropython`, Coldcard's fork) with board
  directories from `stm32/`, frozen Python from `shared/` via `FROZEN_MANIFEST`, libngu.
- Reproducibility: claimed and automated by the vendor. WalletScrutiny
  (<https://old.walletscrutiny.com/hardware/coldcardMk4>) reports Mk4 v5.4.1 (2025-02-20) and
  Edge v6.3.5X (2025-02-28) as reproducible. The current page
  (<https://walletscrutiny.com/hardware/coldcardMk4/>, dated 2026-10-30, version 5.6.3) shows
  verdict `sourceavailable` and no newer build result. Rebuilt here: section 7.
- Bootloader: **no documented reproducible build**. The release binary, its `.lss` listing
  (`arm-none-eabi-objdump -h -S`, with all symbols) and the commit it was built from are
  committed; the compiler version is not recorded. It can be inferred: the `.lss` section
  table gives `.comment` a size of 73 bytes for every release from 3.0.3 (2022) to 3.3.0
  and Q 1.0.0 to 1.1.0, which is exactly `GCC: (GNU Arm Embedded Toolchain 10.3-2021.10)
  10.3.1 20210824 (release)` (10-2020-q4-major gives 77), and the release build's `-Werror`
  rules out gcc 11 and later (`-Warray-parameter` on `ae_hmac32` in `ae.c`). With Arm's
  10.3-2021.10 the bootloaders come out byte-identical (section 7).

## 5. Language split

Main firmware:

- **Python** (`shared/*.py`, about 42k lines): the wallet logic (PSBT, address display, seed
  handling, UI, backups) is MicroPython, frozen into the image as bytecode (generated C arrays,
  so it is data in the image). cverif does not verify it. The source bundle's initialised-data
  comparison would show that these bytes are what the in-tree `mpy-cross` produced from the
  `.py` files, which says nothing about what they do.
- **C**: the MicroPython VM and runtime (`external/micropython`), libngu (`external/libngu`:
  bitcoin-core secp256k1, cifra for AES/SHA/HMAC, sipa's bech32, MicroPython bindings),
  Coldcard's modules (`external/c-modules`, `stm32/COLDCARD_MK4/*.c`, `stm32/*.c`), the ST
  HAL and newlib. All Thumb-2 for Cortex-M4F, all in cverif's scope.
- No Python is compiled to native code at freeze time (no `@micropython.native`/`viper`
  in `shared/`).

Bootloader (`stm32/mk4-bootloader/`, about 44k lines of C and headers with `micro-ecc` and
ST HAL files): C only. It does PIN handling, SE1/SE2 communication (`ae.c`, `se2.c`),
firmware signature checking, the firewall setup and the DFU path, i.e. the security core of
the device. This is the best cverif target at Coinkite.

## 6. Plan

Two targets: `coldcard/mk-bootloader` (and `q1-bootloader`) first, then `coldcard/mk`
(and `q1`) for the C part of the main firmware.

`coldcard/mk-bootloader`:

| step | what to do |
|---|---|
| `t_releases` | bootloader versions from `stm32/mk4-bootloader/releases/*.txt` (or: the factory DFUs listed in `signatures.txt`) |
| `t_fetch` | download a factory DFU from `coldcard.com/downloads`, check it against `signatures.txt` (PGP-verified), split out the bootloader element; record the matching `releases/<ver>/bootloader.bin` |
| `t_source` | check out the commit named in `<ver>.txt` (`e35f60ed` for 3.3.0), plus the tag of the release it came with |
| `t_build` | no vendor repro exists. Build `stm32/mk4-bootloader` with its Makefile (`make release`) in a container with an Arm GCC under the ccwrap wrappers, only to get the source bundle (flags, generated `version.o` inputs). Byte identity with the release is not expected; take the symbol table from the vendor's `bootloader.lss` instead of the local link map |
| `t_extract` | raw image at `0x08000000`, 112 KiB; `cpu` = `cortex-m4` with FPv4-SP, hard-float ABI (`-mfpu=fpv4-sp-d16 -mfloat-abi=hard` in the bootloader `Makefile`) |
| `t_verify` | cverif with the `.lss`-derived symbols; fall back to `--discover` where they are not enough |

`coldcard/mk` (main firmware):

| step | what to do |
|---|---|
| `t_releases` | parse `releases/signatures.txt` (PGP-checked) for `-mk-coldcard.dfu` names |
| `t_fetch` | download from `coldcard.com/downloads`, check the sha256 against `signatures.txt` |
| `t_source` | tag = file-name prefix; clone with submodules |
| `t_build` | `make -f MK-Makefile repro` unmodified; then the instrumented rebuild in the `coldcard-build` image: wrap `arm-none-eabi-gcc`/`ar`, run `repro-build.sh`'s `make setup; make DEBUG_BUILD=0 all`, export the bundle from `l-port/build-COLDCARD_MK4/firmware.elf` |
| `t_extract` | new `fwimage.py coldcard` parser: DfuSe elements, header checks (magic, length, `hw_compat`, sha256d and the secp256k1 signature against `stm32/keys/01.pubkey.pem`), `unsigned.bin` with `pubkey_num` and the signature zeroed, compared to the local `firmware-signed.bin` treated the same way; code at `0x08020000`; `cpu` = `cortex-m4` with FPv4 |

Expected difficulties:

- **Most of the firmware's behaviour is in Python bytecode.** cverif's result on the main
  image will cover the VM, crypto and drivers, and must say clearly that wallet logic is out
  of scope. The coverage figure should be reported over the C code, with the frozen bytecode
  listed as data.
- The Docker toolchain is unpinned (Alpine edge/testing); a repro of an older release may
  give a different compiler than the vendor used. If the build no longer reproduces, use
  `--discover` on the published image with the bundle (the MicroPython runtime is a case
  cverif's own documentation measures).
- The MicroPython build compiles some units with their own flags (for example the frozen
  content and `mpy-cross` host build); `mpy-cross` runs on the host and must not end up in
  the bundle.
- Bootloader: the exact compiler is unknown, so the build gives only the bundle; the symbol
  table comes from the vendor's `.lss`. That is a hypothesis like any symbol table (a wrong
  entry fails, it can't pass wrong code). The `.lss` should be checked against the published
  bytes first (its disassembly must match the image).
- The bootloader carries per-device secrets in a separate flash area (`stm32/mk4-bootloader`
  `secrets.h`, `BL_NVROM_*`), not in the image; nothing to strip, but initialised data
  referring to it will not be in the image.

**Priority: medium.** Bootloader first (small, C only, security core). Main firmware after
KeepKey and BitBox02, with the Python caveat in its report.

Context: Coinkite published an advisory (top of `README.md`) that releases from 2021 to
July 2026 produced seeds with poor entropy, fixed in 5.6.0 / 1.5.0Q / 4.2.0 / 6.6.0X. This is
the kind of defect that source verification does not catch by itself (the source was wrong),
but it shows where the security-relevant code lives; the advisory's technical background
should be read before choosing which functions to report on first.

## 7. Targets: `coldcard/mk4-bootloader`, `coldcard/q1-bootloader`, `coldcard/mk`, `coldcard/q1`

Written 2026-12-19 (`targets/coldcard/`, `lib/hww/coldcard.py`). They differ from the plan
above where the facts allowed more: the bootloaders reproduce, so they are verified like
every other target (the build's own map and ELF), not from the vendor's `.lss`.

No container engine is needed: builds run in a user namespace with bubblewrap (`bwrap`). The
build's paths are fixed inside it (`/build/firmware`, `/work/src`, `/tmp/checkout`), so the
bundle names no host path.

Common to all four (`t_fetch`):

- `releases/signatures.txt` is downloaded from `master` and its clear-signature checked with
  gpg against Coinkite's key, fetched from keys.openpgp.org and accepted only with primary
  fingerprint `4589779ADFC14F3327534EA8A3A31BAD5A2A5B10` (the key `stm32/shared.mk`'s
  `sign-release` uses, "Peter D. Gray").
- Every DFU is downloaded from `coldcard.com/downloads` and must have the sha256 the signed
  list gives; `coldcard.py dfu` splits it (DfuSe prefix and target sizes, suffix CRC).

### Bootloaders

| step | what the target does |
|---|---|
| `t_releases` | the tags `mk4-bootloader-<ver>` / `q-bootloader-<ver>` |
| `t_fetch` | `releases/<ver>.txt`, `releases/<ver>/bootloader.{bin,lss}` from `master`, the two files checked against the `.txt`; then the factory DFUs of the line (`-mk-`/`-mk4-` or `-q1-`, newest first) until one whose `0x08000000` element is that `bootloader.bin`: that element is the published image (3.3.0: `2026-09-30T2026-v5.6.3-mk-coldcard-factory.dfu`; Q 1.1.0: `2026-09-30T2025-v1.5.3Q-q1-coldcard-factory.dfu`) |
| `t_source` | the tag; its commit must start with the short commit the `.txt` gives (`git=master@e35f60ed`); MicroPython's `lib/stm32lib` and `lib/cmsis` for the ST headers |
| `t_build` | `stm32/<dir>/Makefile` with the `release` target's flags (`CFLAGS += -DRELEASE=1 -Werror`, then `all`), without its bookkeeping (`code-committed`, the commercial-font check, `capture`), the version string's `BUILD_TIME`, branch and commit from the `.txt`, the committed generated `assets/*screens.c` and `ae_config.h` used as committed (`make -o`); Arm GNU Toolchain 10.3-2021.10 (sha256-pinned tarball from developer.arm.com, section 4) |
| `t_extract` | the element is the image (no header, no signature: the root of trust); the version string must be in it; compared byte for byte with the build; transplant at `0x08000000` |

Results (cverif 0.2.3 test runs, not committed: results are pinned to an older cverif):

| target | version | build | cverif |
|---|---|---|---|
| `coldcard/mk4-bootloader` | 3.3.0 | byte-identical (also 3.2.1) | 300 proved, 44 bounded, 87 inconclusive, 26 unsupported, 2 mismatch; 63.2% of code bytes (1800 s deadline, loaded machine) |
| `coldcard/q1-bootloader` | 1.1.0 | byte-identical (also 1.0.4) | 384 proved, 40 bounded, 11 inconclusive, 23 unsupported, 2 mismatch; 82.2% of code bytes (1800 s deadline) |

With cverif 0.2.11 (2027-01-02) both bootloaders give the same results as with 0.2.10. With cverif 0.2.10 (2026-12-31), micro-ecc is read ([cverif#276](https://github.com/KarpelesLab/cverif/issues/276) fixed; 4 functions `UNSUPPORTED`, 20 with 0.2.9): [`coldcard/q1-bootloader` 1.1.0](../../results/coldcard/q1-bootloader/1.1.0/) 428 proved, 93.1% of code bytes; [`coldcard/mk4-bootloader` 3.3.0](../../results/coldcard/mk4-bootloader/3.3.0/) 421 proved, 88.5%; one mismatch in each, `uECC_decompress`, whose counterexample passes a curve no caller does (the firmware passes only the library's constant secp256k1/secp256r1 curves; a cverif false alarm, not reduced). The 0.2.9 results:

Committed with cverif 0.2.9: [`coldcard/q1-bootloader` 1.1.0](../../results/coldcard/q1-bootloader/1.1.0/), 413 proved, 33 bounded, 1 inconclusive, 20 unsupported, no mismatch; 87.8% of code bytes. The two false alarms below are gone (`flash_save_ae_serial` and `uECC_vli_modMult_fast` proved); micro-ecc's `REPEAT`-unrolled arithmetic (18 functions, `uECC_verify` among them) is not read ([cverif#276](https://github.com/KarpelesLab/cverif/issues/276)). [`coldcard/mk4-bootloader` 3.3.0](../../results/coldcard/mk4-bootloader/3.3.0/): 406 proved, 39 bounded, 1 inconclusive, 20 unsupported, no mismatch; 82.5% of code bytes; the same micro-ecc gap. Neither bootloader is checked for constant time yet (no `ct/` spec for the PIN and secure-element secrets).

Both mismatches, in both bootloaders, are cverif false alarms (not filed yet):

- `flash_save_ae_serial`: the flash-programming routine `flash_burn` is in `.ramfunc`
  (copied to SRAM at `0x2009e000`), so the linker reaches it through a long-branch veneer
  (`__flash_burn_veneer`: `ldr.w pc, [pc]` with `0x2009e001`). cverif does not follow the
  veneer to the RAM function ("binary calls __flash_burn_veneer where the source is
  executing `isb`").
- `uECC_vli_modMult_fast` (micro-ecc): after `bl uECC_vli_mult` the binary uses `r0` as the
  `product` pointer (`mov r1, r0`), relying on GCC's interprocedural register allocation
  (`-fipa-ra`: `uECC_vli_mult`, inline assembly, is known not to change `r0`); cverif takes
  `r0` as clobbered by the call.

The first runs also showed two bundle gaps, fixed in `export_bundle.py`: `sigheader.h` is a
symlink (`stm32/mk4-bootloader/sigheader.h -> ../sigheader.h`) that GCC lists under its
target's name (7 units were skipped), and `startup.S` uses symbols given as
`-Wa,--defsym,...` (now written into the preprocessed text as `.set`).

### Main firmware

| step | what the target does |
|---|---|
| `t_releases` | the `<ts>-v<ver>-<hw>-coldcard.dfu` names of the signed list (`mk`: from 5.5.0, the line was named `mk4` before; `q1`); edge releases (`6.6.2X`, `6.6.2QX`) are listed too |
| `t_fetch` | the DFU (sha256 from the signed list); one element at `0x08020000` |
| `t_source` | the tag is the file name up to the version (`2026-09-30T2026-v5.6.3`); `VERSION_STRING` of `stm32/<line>-Makefile` at the tag must be the version. No metadata names a commit |
| `t_build` | `make -f MK-Makefile repro` (`Q1-Makefile`) as its recipe runs: the environment is Alpine's 3.16.0 minirootfs (sha256-pinned; what `alpine:3.16.0` holds) with `stm32/dockerfile.build`'s `RUN` commands run in it (bubblewrap, mapped to root, with network; kept in `work/cache/coldcard-build-env/<dockerfile hash>/`, its packages in `env.json`); then `sh src/stm32/repro-build.sh <ver> <hw> <Makefile>` from `/work` with the checkout read-only at `/work/src` and the output at `/work/built`, as the invoking user, with network (the script clones the submodules and pip-installs `cli/`). The compiler, archiver and assembler calls are recorded on the way (ccwrap) and the bundle is exported from `/tmp/checkout` before the namespace ends. MicroPython links with `ld` itself: the linked units come from its `firmware.map` (`export_bundle.py --map --link-dir`); libngu's cifra is a partial link (`gcc -r` into `hack_lib_cifra.o`), whose inputs are taken by the input sections the map gives it |
| `t_extract` | `coldcard.py firmware`: magic, `firmware_length` = element size, `hw_compat` (`0x28` Mk4\|Mk5, `0x10` Q), version = the file name's, sha256d over the image without the signature, and the secp256k1 signature against `stm32/keys/<pubkey_num>.pubkey.pem` (key 1). `unsigned.bin` zeroes the header's timestamp (signit writes the time of signing), `pubkey_num` and signature, and must equal the build's `firmware-signed.bin` treated the same way (the vendor's `check-repro` masks the whole header). Transplant at `0x08020000`: not in a section are the `0xff` padding and the 128-byte header at `0x08023f80` (checked above); `.ARM.exidx` (8 bytes after `.text`) is not in the image (`objcopy -j .text -j .data`), so the transplanted ELF holds the image's bytes there |

What the image is made of (5.6.3, from the link map): 51% MicroPython frozen bytecode
(`frozen_content.c`, data to cverif: the wallet logic), 48% C (414884 bytes of code), 0.5%
assembly, 0.2% libgcc. The bundle has 282 units (Q 1.5.3Q: 283): MicroPython's VM and
runtime, its stm32 port, the ST HAL, libngu (secp256k1, cifra, bech32, base58, ...),
Coldcard's C modules and board files.

Committed results:

| target | version | cverif | mismatches |
|---|---|---|---|
| [`coldcard/mk`](../../results/coldcard/mk/5.6.3/) | 5.6.3 | 2625 proved, 174 bounded, 27 inconclusive, 12 unsupported; 86.7% of code bytes, 85.7% of statements and branches (cverif 0.2.11, as with 0.2.10) | none (0.2.9's two cverif false alarms are no longer reported: the stack slot shared across `nlr_push` is now `UNSUPPORTED`, the regex compiler's unsequenced `code[PC++] = *re`, KarpelesLab/cverif#269, `BOUNDED`) |
| [`coldcard/q1`](../../results/coldcard/q1/1.5.3Q/) | 1.5.3Q | 2639 proved, 175 bounded, 28 inconclusive, 12 unsupported; 87.4% of code bytes, 85.6% of statements and branches (cverif 0.2.11; 0.2.10 the same within one function) | none (0.2.9's one, the regex compiler's unsequenced `code[PC++] = *re`, KarpelesLab/cverif#269, is no longer reported); no initialised object differs |

Earlier results (cverif 0.2.3 test runs, not committed):

| target | version | build | cverif |
|---|---|---|---|
| `coldcard/mk` | 5.6.3 | `check-repro`: bit-for-bit identical (header masked); element identical with timestamp, `pubkey_num` and signature zeroed | 2469 proved, 205 bounded, 144 inconclusive, 30 unsupported, 6 mismatch; 83.0% of code bytes; 10084 initialised objects compared, 2 issues (5400 s deadline, loaded machine) |
| `coldcard/q1` | 1.5.3Q | the same | 2481 proved, 208 bounded, 145 inconclusive, 30 unsupported, 6 mismatch (the same six); 84.0% of code bytes; 2 initialised-data issues |

The image being the build's byte for byte, a mismatch here is cverif's reading of the source,
not a difference between the published code and its source. Not triaged in full yet:

- `__kernel_tanf`, `log1pf` (MicroPython's libm): 1-ULP differences in the returned float.
  The binary uses fused multiply-adds (`vfma`/`vfms`: 8 in `log1pf`, 18 in `__kernel_tanf`):
  GCC's default for GNU C, `-ffp-contract=fast`, contracts across statements, where cverif
  models contraction within one expression. Most likely a cverif false alarm.
- `Reset_Handler`: two assembly files define it, the CMSIS `startup_stm32l4s5xx.s` (weak) and
  MicroPython's `resethandler.s` (the one the map links); cverif compared the CMSIS one.
- `mp_stack_check`: "binary returns without calling nlr_jump": the binary's `bl
  mp_raise_recursion_depth` (`NORETURN`; it ends in `nlr_jump`) happens to be followed by the
  function's shared epilogue, which cverif follows as if the call returned. Most likely a
  false alarm. `socket_setsockopt`: the target of an
  indirect call; `mp_vfs_lookup_path`: a return value; `mp_sys_implementation_obj`: one byte
  of a qstr-valued item. To triage.
- Not read: `c-modules/aes256ctr/aes_256_ctr.s` (Coldcard's AES-CTR in assembly), whose
  first line is a `#` comment, which GNU as allows and cverif refuses.
