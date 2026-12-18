# Foundation Passport (Passport Core, formerly "Batch 2", and Founder's Edition)

Repository: <https://github.com/Foundation-Devices/passport2> (GPL-3.0-or-later). Facts
below were checked against `main` at commit `f51b2ca4` (2026-11-26), tag `v2.4.0`
(lightweight, commit `143e2a17`), and the published files of release v2.4.0 (2026-12-01).
Research date: 2026-12-19.

Passport Prime, Foundation's newer device, is a different platform (KeyOS, a Rust
microkernel on a Microchip SAMA5D2, Cortex-A5; <https://github.com/Foundation-Devices/KeyOS>)
and out of scope.

**Verdict: feasible, partial value, like Coldcard's main firmware.** The image format is
trivial (a 2048-byte signature header in front of the build output, checked here against the
published build hash), and the vendor documents a Docker build that reproduces it. But the
wallet logic is MicroPython (about 39k lines of `.py`, frozen as bytecode), which cverif does
not verify. cverif covers the native code: the MicroPython VM, the C crypto (trezor-crypto),
LVGL, drivers and Foundation's C modules, and, since cverif 0.2.2 reads Rust, the Rust
library too (UR/QR codecs, firmware-header checks). The bootloader (C) is not published as
an image.

## 1. Devices, MCU, published images

| item | value | source |
|---|---|---|
| devices | Passport Core (color screen; sold 2022–2026 as "Passport", "Batch 2"; no longer sold since 2026-03, still supported) and Passport Founder's Edition (monochrome screen) | release notes; WalletScrutiny `passportb2`, `passport` |
| MCU | STM32H753, Cortex-M7 with double-precision FPU (`-mfpu=fpv5-d16 -mfloat-abi=hard`) | `ports/stm32/boards/Passport/mpconfigboard.mk` (`CMSIS_MCU = STM32H753xx`), `ports/stm32/Makefile` |
| secure element | Microchip ATECC608A (`se-atecc608a.c`) | source |
| firmware address | header at `0x08040000`, code at `0x08040800` (color); `0x08020000` / `0x08020800` (mono); end `0x081E0000` | `ports/stm32/boards/Passport/bootloader/constants.mk` |
| bootloader | `0x08000000`, 256 KiB (color) / 128 KiB (mono) minus 256 bytes of per-device secrets at the end | same; source in `ports/stm32/boards/Passport/bootloader/` (version 2.2), **no published image** |

Published per release (GitHub releases), v2.4.0:

- `v2.4.0-passport.bin` (color, 1678612 bytes) and `v2.4.0-founders-passport.bin` (mono,
  1656332 bytes): signed firmware;
- `.bin.sig` files (594 bytes): detached OpenPGP signatures (v2.4.0: RSA key fingerprint
  `5DBE7F18…B7FC8B64`, signed 2026-12-01; whose key this is was not established here);
- `v2.4.0-build-hash`, `-sha256`, `-md5` (and `founders-` variants): the hash of the unsigned
  build output, and of the signed file.

## 2. Release channel

- Download: `https://github.com/Foundation-Devices/passport2/releases/download/v<version>/<file>`;
  users install from microSD or through the Envoy app.
- Tags `v<version>` (lightweight) and `v<version>-beta-N` pre-releases; the release body
  gives sha256 and MD5 of each signed file and the "Build Hash" (sha256 of the unsigned
  build output).
- Signature: two secp256k1 signatures by Foundation keys inside the header ("signed by at
  least two members of the Passport team", `REPRODUCIBILITY.md`), checked by the bootloader.

Checked for v2.4.0 (color): the file's sha256 is `3ea0d1fa…a97a` as in the release body;
the file minus its first 2048 bytes hashes to `352969c6…ee88`, the published build hash.

## 3. Image format

`ports/stm32/boards/Passport/include/fwheader.h`, `tools/cosign/cosign.c`:

| offset | size | content |
|---|---|---|
| 0 | 2048 | `passport_firmware_header_t`: `fw_info_t` (magic `0x53534150` color / `0x50415353` mono, timestamp, date string, version string, `fwlength`), `fw_signature_t` (`pubkey1`, `signature1[64]`, `pubkey2`, `signature2[64]`), zero padding |
| 2048 | `fwlength` | the build output `ports/stm32/build-Passport/firmware-{COLOR,MONO}.bin`, linked at `BL_FW_BASE` |

- Comparison: strip 2048 bytes; the rest must equal the local build byte for byte (vendor
  procedure: `dd … ibs=2048 skip=1`). v2.4.0 color: date `Feb 09, 2026`, version `2.4.0`,
  `fwlength` 1676564 = file size − 2048.
- `t_extract` can also check `fwlength`, the magic against the edition, and (later) the two
  signatures.

## 4. Build

- Documented procedure (`REPRODUCIBILITY.md`): `just build-docker` (image from the
  repository's `Dockerfile`), `just build-firmware color` (or `mono`), `just verify-sha <build
  hash> color`.
- Environment (`Dockerfile`): `ubuntu:24.04` with `gcc-arm-none-eabi` **from Ubuntu's archive**
  (not pinned beyond the distribution release), Rust 1.77.1 by rustup (also in
  `extmod/foundation-rust/rust-toolchain.toml`), `cbindgen` 0.24.5 and `just` 1.23.0 with
  `--locked`. The image is not published by digest.
- Build: MicroPython's stm32 port with Foundation changes, board `Passport`, `-O2 -DNDEBUG`,
  `--gc-sections`, LVGL bindings (`MICROPY_PY_LVGL = 1`), frozen Python from
  `ports/stm32/boards/Passport/modules` via `manifest.py`; `extmod/foundation-rust` as a static
  library for `thumbv7em-none-eabihf` (release profile `lto = "fat"`, `opt-level = "z"`,
  `codegen-units = 1`).
- The bootloader has its own `just build-bootloader` recipe (`-Os`, Cortex-M7, version 2.2)
  but no published image and no published hash.
- Reproducibility: claimed and documented by the vendor with a published build hash per
  release. WalletScrutiny (<https://walletscrutiny.com/hardware/passportb2/>, page dated
  2026-10-30, version 2.3.11) shows verdict `sourceavailable` with no build result recorded
  in the page. Not rebuilt here.

## 5. Language split

- **Python** (out of scope): `ports/stm32/boards/Passport/modules/` (434 files, about 39k
  lines): UI flows, PSBT parsing and signing logic, multisig and miniscript, backups, settings.
- **Rust** (in scope with cverif ≥ 0.2.2): `extmod/foundation-rust` (about 2.4k lines of
  first-party code plus crates `foundation-ur`, `foundation-urtypes`, `foundation-firmware`,
  `bitcoin_hashes`, `minicbor`): UR/QR codecs, firmware-header parsing, secp256k1 glue. It is
  a small part of the image, but it parses untrusted input (QR codes from the camera).
- **C** (in scope): the MicroPython VM and stm32 port, ST HAL, `extmod/trezor-firmware`
  (vendored trezor-crypto: BIP-32/39, secp256k1, hashes), `extmod/foundation` (BIP-39 helpers,
  QR decoding with quirc, image conversion), the board code (about 5.7k lines: camera, display,
  ATECC608A, noise, power), LVGL (`lib/lv_bindings`).

The bootloader (`bootloader/` and `common/`, about 18k lines of C with micro-ecc) is the
better cverif target, but would have to be compared with a device dump or a vendor-published
image, neither of which exists.

## 6. Plan for `targets/foundation/passport-core.sh` (and `passport-founders`)

| step | what to do |
|---|---|
| `t_releases` | GitHub releases `v*` (not `-beta-*`) with `v*-passport.bin` |
| `t_fetch` | download the signed file and `v*-build-hash`; check sha256 against the release body and digests |
| `t_source` | clone the tag (MicroPython tree, vendored libraries, no submodules); record the commit |
| `t_build` | `just build-docker` and `just build-firmware color` unmodified; then the instrumented rebuild in the same image with `arm-none-eabi-gcc`/`ar` wrapped, recording `cargo build --message-format=json` and `cargo metadata` for the Rust library (`extmod/foundation-rust`, built with `lto = "fat"`) |
| `t_extract` | new `fwimage.py passport` parser: header fields, strip 2048 bytes, compare with the local `firmware-COLOR.bin` and the build hash; code at `0x08040800` (color) or `0x08020800` (mono); `cpu` = `cortex-m7` with FPv5 double precision |
| `t_verify`, `t_report` | C and Rust sources; report frozen-bytecode bytes separately |

Expected difficulties:

- The unpinned Ubuntu compiler: a rebuild of an old release on today's Ubuntu 24.04 archive
  may give a newer GCC than the vendor used; fall back to `--discover` with the bundle.
- Cortex-M7 with a double-precision FPU (`fpv5-d16`): no existing target uses it; check that
  cverif models the double-precision VFP instructions the MicroPython float code uses.
- Same MicroPython caveat as Coldcard; the coverage figure has to be read over C.
- The device is no longer sold; updates continue (2.4.0 in December 2026).

**Priority: medium-low.** After the Coldcard and Specter targets: same MicroPython situation
and an unpinned compiler; the bootloader, the valuable part, is not published. (Revised
2026-12-19: the Rust library is now in scope, which does not change the ranking, as it is
small next to the Python.)
