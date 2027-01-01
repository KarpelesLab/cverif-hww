# Keycard Shell (Keycard / Status)

Repository: <https://github.com/keycard-tech/keycard-shell> (MIT). Facts below were checked
against `master` at commit `5190082e` (2026-12-01), tag `v1.5.3` (lightweight, commit
`8b2d0562`), and the published files of release v1.5.3 (2026-11-12). Research date:
2026-12-19.

**Status (2026-12-21): results committed** for `keycard/shell` and `keycard/shell-btc` 1.5.3
(cverif 0.2.4, all mismatches and constant-time violations triaged: no real difference, no
timing leak); `keycard/shell-bootloader` committed 2026-12-29 (cverif 0.2.9); `keycard/shell` and
`keycard/shell-btc` updated 2026-12-31 (cverif 0.2.10; no real difference, no timing leak; false
alarms #279, now fixed, and #294). v1.5.3 reproduces, all three images; see
section 6.

**Verdict: high feasibility, the best new candidate.** The firmware is C only (STM32 HAL,
FreeRTOS, zcbor and the vendor's own code, including a trezor-crypto-style crypto
directory), for a Cortex-M33 with FPv5, built with CMake and a pinned Arm GNU toolchain.
The vendor's CI rebuilds every release and publishes the hash of the build; the signed
firmware on the release differs from the build only in a 64-byte signature at a fixed
offset (checked here). The bootloader binary is published too. The keys live on a separate
Keycard smart card (JavaCard, out of scope); the Shell's firmware handles QR codes, the
PSBT/Ethereum parsing and display, PIN entry and the card protocol, which is the part a
user has to trust for what is shown.

## 1. Device, MCU, published images

| item | value | source |
|---|---|---|
| device | Keycard Shell: keypad, display, camera, USB (can be disabled), Keycard smart card slot | `README.md` |
| MCU | STM32H573VI, Cortex-M33, FPv5-SP, hard-float ABI | `stm32/STM32H573VITX_FLASH.ld`; `CMakeLists.txt` (`-mcpu=cortex-m33 -mfpu=fpv5-sp-d16 -mfloat-abi=hard -mthumb --specs=nano.specs`) |
| flash layout | 2 banks of 1 MiB, 8 KiB pages; per bank 32 KiB bootloader (write-protected), 608 KiB firmware, 384 KiB data | `docs/FLASHMAP.md`, `tools/common.py` |
| firmware address | `0x08008000` (bootloader at `0x08000000`, 32 KiB) | `stm32/STM32H573VITX_FLASH.ld` (`ORIGIN = DEFINED(FW_SIGNATURE) ? 0x08008000 : 0x08000000`) |
| key storage | Keycard (JavaCard applet on a removable smart card) | out of scope |

Published per release (GitHub releases):

- `shellos-<date>-<version>.bin`: signed multi-coin firmware (v1.5.3: 274320 bytes);
- `shellos-<date>-<version>-btc-only.bin`: signed Bitcoin-only firmware (249888 bytes);
- `shellos-bootloader-<date>-<version>.bin`: bootloader built by CI (16104 bytes);
- `shellos-v<version>-sha256.txt`: hashes computed by the CI build.

## 2. Release channel

- Download: `https://github.com/keycard-tech/keycard-shell/releases/download/v<version>/<file>`.
  Tags `v<major>.<minor>.<patch>` (v1.5.3 is lightweight, not signed). Releases since 1.3.0
  are frequent (1.5.0 to 1.5.3 within three weeks).
- The release body links the GitHub Actions run that built it
  (`.github/workflows/build.yml`, run on `release: published`). That workflow builds the
  firmware from the tag with a random signing key, computes the firmware hash as the
  bootloader does (below), and uploads the bootloader binary and the hash file to the
  release. The signed firmware binaries are uploaded by hand (production key).
- No other signature over the files (no GPG); the trust anchor for the firmware is the
  production secp256k1 signature inside it, the trust anchor for the commit is the tag.

Checked for v1.5.3: the hash of both signed files, computed as below, equals the line in
`shellos-v1.5.3-sha256.txt` (`bb53a45e…6177` multi-coin, `96aa0a4e…cc32` Bitcoin-only), so
the hand-uploaded signed images are the CI build plus a signature. The hash file names the
Bitcoin-only image `shellos-btc-20261112-1.5.3.bin`, the release asset is called
`shellos-20261112-1.5.3-btc-only.bin`; `t_fetch` has to map the names.

## 3. Image format

From `tools/common.py`, `tools/firmware-hash.py` and the linker script:

| offset | size | content |
|---|---|---|
| 0 | 588 | Cortex-M33 vector table (147 entries) |
| 588 | 64 | `.fw_signature` (section `.header`): secp256k1 signature, compact form |
| 652 | — | code and data, as linked at `0x08008000 + 652` |

- The signed quantity is `sha256(fw[0:588] ‖ fw[652:])` over the image padded with `0xFF`
  to the 608 KiB firmware area (`FW_SIZE = 76 × 8192`). This is also the hash the bootloader
  checks and the one published.
- Comparison: set bytes 588–651 to zero on both sides; everything else must be equal to the
  local `build/shellos.bin` (`objcopy -O binary --gap-fill=255`). Nothing else differs.
- The bootloader binary has the same layout with `.fw_verification_key` (64 bytes, the
  public key) at the same place. CI fills it with **random** bytes
  (`tools/bootloader-perso.py`, "development only"), so the published bootloader is the
  production bootloader except for those 64 bytes; for cverif they are data. The production
  bootloader with its real key is not published separately.

## 4. Build

- Documented procedure (`README.md`, "Building the firmware"): check out the tag,
  `./tools/download-toolchain.sh` (Arm GNU Toolchain 15.2.rel1 from developer.arm.com; the
  script does not check a hash), `uv sync` (Python tools, locked in `uv.lock`), a
  `deployment/` directory with a test key, `cmake --preset release`, `cmake --build --preset
  release`, then `tools/firmware-hash.py -b build/shellos.bin`.
- No container: CI runs on `ubuntu-latest` with `cmake` and `ninja-build` from apt. The
  compiler is the pinned Arm toolchain, so the host matters little.
- Flags: `-O2 -DNDEBUG` (`CMAKE_C_FLAGS_RELEASE`), `-mcpu=cortex-m33 -mfpu=fpv5-sp-d16
  -mfloat-abi=hard`, newlib nano, `--gc-sections`. Two firmware links (`shellos.elf`,
  `shellos-btc.elf`) from the same sources with `BITCOIN_ONLY` guards, plus the bootloader
  (`shellos-bootloader.elf`) and a factory test application.
- Reproducibility: claimed and checked by the vendor's own CI on every release (above).
  WalletScrutiny (<https://walletscrutiny.com/hardware/keycard-shell/>, page dated
  2026-10-30, version 1.4.0) shows verdict `sourceavailable`, no build result. Rebuilt
  here for v1.5.3: reproduces (section 6).

## 5. Language split

C only, no submodules, no prebuilt libraries in the tree (`find -name '*.a'` finds none).
Rough line counts at `master` (C and headers): `app/` about 46k (crypto, Bitcoin/PSBT,
Ethereum/EIP-712, UR/CBOR, QR decoding, UI, Keycard protocol, storage), `stm32/` about 246k
(ST HAL and CMSIS, mostly headers), `freertos/` about 32k, `zcbor/`.

- `app/crypto/`: bignum, secp256k1/NIST P-256 ECDSA, BIP-32/39, SLIP-39, SHA-2/3, RIPEMD,
  AES/CCM, HKDF, PBKDF2 (trezor-crypto lineage), all compiled into the image.
- The bootloader links `app/crypto/secp256k1.c` and `app/mem.c` for the signature check.
- No Rust, no interpreter, no closed blobs. The smart card's applet (key generation and
  signing) is separate code on another chip.

## 6. Targets (written 2026-12-19)

`keycard/shell` (multi-coin firmware), `keycard/shell-btc` (Bitcoin-only firmware) and
`keycard/shell-bootloader`, shared steps in `targets/keycard/common.sh`, image parser
`lib/hww/keycard.py`. All three **reproduce for v1.5.3**:

- `t_fetch` downloads the image and `shellos-v<version>-sha256.txt` (both checked against the
  GitHub asset digests), recomputes the firmware hash (bootloader: plain sha256) and requires
  the line of the sha256 file; it follows the CI run the release body links
  (`actions/runs/<id>`), requires a successful `build.yml` run of the tag, and takes its
  head commit as the source commit (v1.5.3: `8b2d0562`, the tag's commit).
- `t_build`: no container engine on the build host, and the vendor uses none: the README/CI
  steps (`uv venv`, `uv sync` with network; then without network the throw-away
  `deployment/` keys from `openssl rand`, `cmake --preset=release`, `cmake --build
  --preset=release`) run in bubblewrap over the host's `/usr` (cmake 4.3, ninja), at the CI's
  checkout path `/home/runner/work/keycard-shell/keycard-shell`, with the Arm 15.2.rel1
  tarball pinned here by the sha256 Arm publishes and extracted where
  `tools/download-toolchain.sh` puts it, and uv 0.14.0 pinned. The build gives the published
  firmware hash for both firmwares, and the published bootloader with its 64 key bytes
  zeroed. The instrumented rebuild (a copy of the checkout at the same path, the toolchain
  directory holding the `gcc`/`ar` wrappers) is identical to it. The post-build
  `firmware-sign.py`/`bootloader-perso.py` rewrites section `.header` of the linked ELF in
  place, so the link is replayed (from the compiler log) for the bundle, and replaying the
  post-build objcopy on it is checked to give back the build's ELF; the relink with a map is
  then identical.
- `t_extract`: the published image, 64 bytes at offset 588 zeroed, is byte-identical to the
  build's (multi-coin 274320 bytes, Bitcoin-only 249888, bootloader 16104); the published
  bytes (signature or key included, as data) are transplanted into the link's ELF; the only
  published bytes in no section are a few bytes of 0xFF alignment fill (18, 14, 4).
- cverif runs with `cortex-m33` (the ELF gives the FPU); constant-time spec `trezor-crypto`
  (`app/crypto` is of that lineage).

Committed results (`results/keycard/`, cverif 0.2.4, 2026-12-21, one run per image, 64 jobs,
30-minute limit per function, 3-hour deadline):

| target | units | proved | bounded | inconclusive | unsupported | mismatch | ct-violation | code bytes proved |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `keycard/shell` (cverif 0.2.11, as 0.2.10) | 172 | 924 | 177 | 22 | 4 | 6 | 11 | 68.3% |
| `keycard/shell-btc` (cverif 0.2.11) | 167 | 834 | 160 | 19 | 5 | 6 | 11 | 67.9% |
| `keycard/shell-bootloader` (cverif 0.2.10) | 50 | 72 | 8 | 2 | 0 | 0 | 0 | 56.0% |

The bootloader's `verify_firmware` and `hal_ecdsa_verify` are proved; its one differing
initialised object is `FW_PUB`, the 64 random bytes the release CI writes as the firmware key
after the link (`fw-pub-random`).

Every mismatch and constant-time violation is triaged in the `findings.json` of each result;
none is a real difference and none is a timing leak:

- **Unspecified behaviour** (4): `value_encode_len` (zcbor) and `psbt_write_record`, only where
  the byte read in `*p++ = x` is part of `p` itself (unsequenced); `dialog_btc_amount` and
  `updater_usb_db_upgrade`, from `app/ui/i18n.h` declaring `i18n_strings` as an array of `const`
  pointers while `i18n.c` defines a pointer (incompatible declarations; GCC reads the pointer,
  and keeps it across a call since the header calls it `const`; with the header corrected,
  `dialog_btc_amount` is no longer a mismatch). KarpelesLab/cverif#231.
- **cverif false alarms**: FreeRTOS's `portasm.c` (`vRestoreContextOfFirstTask`,
  `SVC_Handler`), GNU as's NOP fill of `.align` in Thumb code (#229); `random_sampler_init`,
  `-ffast-math`'s reciprocal (#232); `HAL_DCMI_FrameEventCallback`, the handle placed behind an
  out-of-bounds element of a static array that is only indexed (#230); multi-coin
  `eip712_find_field`, the loop's first call inlined (#233).
- **Constant time**: the 11 violations are the same in both images. 9 come from the SHA-256 on
  the hash peripheral (`hal_sha256_*` in `stm32/Core/Src/stm32_crypto.c`, reached from the
  `hmac_sha256`/`pbkdf2_hmac_sha256` marks): cverif takes the HAL handle `hhash` as secret
  once a caller holds the key in a local (#228); with `--public hhash` none remains. The
  other 2 are PBKDF2's `first` flag (`pbkdf2_hmac_sha256_Update`, as on the Trezor images,
  #74). The spec is right as it is (the marks are trezor-crypto's entry points with the key
  and message secret); the code under them branches only on lengths.
- **cverif 0.2.9** (`keycard/shell` 2026-12-29 and `keycard/shell-btc` 2026-12-30, the same in both; run with `-fhosted` since no unit is built
  with `-ffreestanding` or `-fno-builtin` and nothing in the image records it; 8-hour deadline):
  `vRestoreContextOfFirstTask`, `SVC_Handler` and (multi-coin only) `eip712_find_field` are no longer reported,
  and `dialog_btc_amount` is `BOUNDED`. Four `ui_*` functions are new mismatches: GCC loads the
  second `LSTR` of an inlined `ui_info` after storing the first into `g_ui_cmd`, which C allows
  since `p[116]` cannot reach a field of an object that `p` would start outside of (false alarm,
  #279). 21 (22 in the Bitcoin-only image) `LSTR` users that 0.2.4 proved, mostly without exploring a path, are `BOUNDED`:
  those proofs rested on the incompatible declaration being taken as undefined.
- **cverif 0.2.10** (both images, 2026-12-31, `-fhosted` and `--compiler gcc-15.2.1`): #279 is
  fixed (`ui_keycard_init_ok` proved, `ui_read_duress_pin` `BOUNDED`); `ui_read_mnemonic_len` and
  `ui_backup_mnemonic` remain, now for GCC reusing `*i18n_strings` across a call
  (`i18n-const-cached`); the unsequenced `value_encode_len` and `psbt_write_record` are proved. New
  in the multi-coin image: `core_btc_usb_sign_psbt`, where the copy into `g_mem_heap` is taken to
  change `g_core` (false alarm, #294).
- **cverif 0.2.11** (both images and the bootloader, 2027-01-02; the bootloader as with 0.2.9 and 0.2.10): `keycard/shell` the same as 0.2.10; in the
  Bitcoin-only image `core_btc_usb_sign_psbt` is now reported too (`BOUNDED` with 0.2.10), the same
  #294 false alarm (fixed after 0.2.11).
- The one initialised object that differs is `FW_SIGNATURE`, the signature the vendor fills in
  after the link (data).
- Coverage: the vendor builds with `-O2 -fno-strict-aliasing -ffast-math` and without `-g`;
  `UNSUPPORTED` are FreeRTOS's naked `ulSetInterruptMask`/`PendSV_Handler` (non-constant asm
  operands) and GCC `.isra`/`.constprop` clones cverif could not match; `memzero`'s
  `__has_feature(memory_sanitizer)` is answered 0 by 0.2.4 and it is proved.

The plan as researched, for reference:

| step | what to do |
|---|---|
| `t_releases` | GitHub releases with tag `v*` and a `shellos-*-sha256.txt` asset (from v1.4.0; v1.3.0 has only the firmware; a Bitcoin-only image appears in v1.5.2 as `shellos-experimental-…-btc-only.bin` and in v1.5.3 as a regular asset) |
| `t_fetch` | download the signed image(s) and the hash file; record the GitHub asset digests; recompute the firmware hash and require it to match the hash file |
| `t_source` | clone the tag (no submodules); record the commit (tags are not signed) |
| `t_build` | the README/CI steps unmodified in a container (Ubuntu + cmake + ninja + the Arm 15.2.rel1 tarball, which we pin by sha256 ourselves), with a throw-away key in `deployment/`; then the instrumented rebuild with `arm-none-eabi-gcc`/`ar` wrapped (the toolchain file `cmake/arm-gcc.cmake` takes the compiler from the toolchain directory: point it at the wrappers) |
| `t_extract` | new `fwimage.py keycard-shell` parser: 588-byte vector table, 64-byte signature zeroed, padding to 608 KiB, hash check; code at `0x08008000`; `cpu` = `cortex-m33` with FPv5-SP (hard-float) |
| `t_verify`, `t_report` | as usual; three units (firmware, Bitcoin-only firmware, bootloader) |

Expected difficulties:

- Few. Cortex-M33 with FPv5 is the same configuration as the Trezor Safe 3 rev. B target.
- The ST HAL headers (CMSIS device headers) are large; the Trezor targets met the same
  ("cverif does not yet read CMSIS headers" in `trezor.md`), check the current state there.
- The bootloader's published image carries a random key; report the 64 bytes as data, not
  as a difference.
- No GPG signature on releases or tags: the commit rests on the tag and the vendor's CI log.

**Priority: high.** First among the new vendors: all C, published and reproduced in CI,
trivial format, modern core.
