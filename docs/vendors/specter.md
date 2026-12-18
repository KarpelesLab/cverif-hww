# Specter DIY and Specter Shield (Specter Solutions / cryptoadvance)

Repositories: <https://github.com/cryptoadvance/specter-diy> (MIT) with submodules
<https://github.com/cryptoadvance/specter-bootloader> and
<https://github.com/diybitcoinhardware/f469-disco> (MicroPython fork and C modules). Facts
below were checked against specter-diy `master` at commit `ddef2c3` (2026-12-06), tag
`v1.10.5` (annotated, commit `b2d87e55`; submodules `bootloader` at `b9719232`, `f469-disco`
at `9dd8515a`), and the published files of release v1.10.5 (2026-09-06). Research date:
2026-12-19.

**Verdict: feasible; the bootloader is a good small C target, the main firmware is like
Coldcard's (MicroPython).** The release publishes the main firmware in a simple section
container and a full flash image that also holds the bootloader (C only, secp256k1, about
50k lines with libraries). The build runs in a Docker image with a pinned toolchain
(GCC 9-2020-q2, checked by MD5) and hash-pinned Python packages, and the release notes give
the exact steps and signatures to reproduce the signed file. The wallet logic is Python
(`src/` and the embit library), frozen as bytecode; cverif covers the MicroPython VM and the
C modules (secp256k1, display, QR, smart card).

## 1. Devices, MCU, published images

| item | value | source |
|---|---|---|
| devices | Specter DIY (STM32F469I-DISCO board, built by the user); Specter Shield and Shield Lite (add-on boards for the same Discovery board) | `README.md`, `docs/shield.md`, `docs/shield-lite.md` |
| MCU | STM32F469NI, Cortex-M4F | `Makefile` (`BOARD ?= STM32F469DISC`); bootloader `platforms/stm32f469disco/*/Makefile` (`-mcpu=cortex-m4 -mthumb -mfpu=fpv4-sp-d16 -mfloat-abi=hard`, `-Os`) |
| flash map | start-up code `0x08000000` (16 KiB), key storage `0x08004000`, MicroPython FS `0x08008000`, main firmware `0x08020000` (1664 KiB), bootloader copies `0x081C0000` and `0x081E0000` (128 KiB each) | `specter-bootloader/doc/bootloader-spec.md` |
| secure element | none on the DIY board; optional smart card (JavaCard applet) with the Shield | `docs/security-model.md`; applet out of scope |

One firmware for all three: the Shield boards are hardware add-ons for the same Discovery
board.

Published per release (GitHub releases), v1.10.5:

- `specter_upgrade_v1.10.5.bin`: signed upgrade file (sections, below);
- `specter_upgrade_unsigned_v1.10.5.bin`: the same without the `sign` section;
- `initial_firmware_v1.10.5.bin`: full flash image from `0x08000000` (1966048 bytes), for an
  empty board, with start-up code, bootloader and main firmware;
- `sha256.signed.txt`: sha256 of the three, GPG clear-signed by the release signer
  (fingerprint in the release body).

## 2. Release channel

- Download: `https://github.com/cryptoadvance/specter-diy/releases/download/v<version>/<file>`.
  Tags `v<version>`, annotated. Release cadence is slow (v1.8.3 in 2022, v1.9.0 in 2024,
  v1.10.3 and v1.10.5 in 2026).
- Release body: the upgrade message to sign (`1.10.5-1fychyf…`), the two signatures
  (k9ert, Mike Tolkachev) to paste into the reproducible build, and the source commit.
- v1.10.3 rotated the bootloader signing keys (bootloader 1.0.2); v1.10.5 contains no
  `boot` section ("the secure bootloader is unchanged since v1.10.3").
- `docs/reproducible-build.md`: release builds embed no git metadata since v1.10.5
  (`SPECTER_REPRODUCIBLE_BUILD=1`); v1.10.3's hash depends on the git metadata of the
  vendor's clone.

Checked for v1.10.5: the three files match the GitHub digests and `sha256.signed.txt`
(signature not verified here); the `main` payload of the upgrade file is byte-identical to
`initial_firmware` from offset `0x20000`.

## 3. Image format

Upgrade file (`specter-bootloader/doc/bootloader-spec.md`, `core/bl_section.h`): a sequence
of sections, each a 256-byte header (`magic "SECT"`, `struct_rev`, `name[16]`, `pl_ver`,
`pl_size`, `pl_crc`, `attr_list[216]` with base address, entry point, platform, algorithm,
`struct_crc`) followed by the payload.

| v1.10.5 signed file | offset | content |
|---|---|---|
| `main` header | 0 | version 101000599 (1.10.5 stable), payload 1384680 bytes, platform `stm32f469disco` |
| `main` payload | 256 | raw firmware for `0x08020000`, starting with the vector table (SP `0x2004FFF8`, reset `0x0805239D`) |
| `sign` header + payload | 1384936 | 160 bytes: `secp256k1-sha256` signatures with public-key fingerprints |

- Comparison for the main firmware: take the `main` payload; it must equal the local
  `bin/specter-diy.bin` (or the `main` payload of the locally built unsigned upgrade file).
  The unsigned file published alongside is the vendor's own build output.
- `initial_firmware_*.bin`: raw flash image; start-up code at offset 0 (16 KiB, C), main
  firmware at `0x20000`, bootloader copy 1 at `0x1C0000` (128 KiB, last bytes an integrity
  check record). The bootloader is **linked to run from RAM at address 0**
  (`platforms/stm32f469disco/bootloader/bootloader.ld`: sections `>RAM_CODE AT>FLASH_BL1`,
  `RAM_CODE ORIGIN = 0x00000000`); its vector table holds addresses like `0x00010461`. So the
  extracted bootloader is analysed at base `0x0`, not at its flash address.
- Embedded version tags `<version:tag10>…</version:tag10>` in the images (bootloader
  `0100000299` = 1.0.2).

## 4. Build

- Documented procedure (`docs/reproducible-build.md`, release body): copy the production
  bootloader keys (`cp bootloader/keys/production/pubkeys.c bootloader/keys/selfsigned/`),
  `docker build -t diy .`, `docker run … diy` which runs `./build_firmware.sh` (main firmware
  `make disco USE_DBOOT=1`, bootloader `make stm32f469disco READ_PROTECTION=1
  WRITE_PROTECTION=1`, assembly of the upgrade and initial images), paste the two release
  signatures, compare `release/sha256.txt` with the release.
- Environment (`Dockerfile`): `python:3.9.15` by digest, Arm GNU Toolchain
  `gcc-arm-none-eabi-9-2020-q2-update` (MD5-checked), Python packages from
  `bootloader/tools/requirements.txt` with `--require-hashes`. Well pinned.
- Build system: MicroPython's stm32 port (`f469-disco/micropython`, the vendor's fork) with
  `USER_C_MODULES=f469-disco/usermods` and `FROZEN_MANIFEST=manifests/disco.py`.
- Reproducibility: claimed with a vendor procedure that ends in byte-identical signed files.
  WalletScrutiny (<https://walletscrutiny.com/hardware/specterdiy/>, page dated 2026-10-30,
  version 1.10.5; also `specter.shield`) shows verdict `sourceavailable` with no build result.
  Not rebuilt here.

## 5. Language split

Main firmware:

- **Python** (out of scope): `src/` (about 11.6k lines: GUI, wallets, PSBT handling, key
  storage logic, QR and USB hosts) plus the `embit` library (`f469-disco/libs/common/embit`),
  frozen as bytecode.
- **C** (in scope): the MicroPython VM and stm32 port, ST HAL, and the user modules
  (`f469-disco/usermods`): `secp256k1` (secp256k1-embedded, libsecp256k1), `uebmit`
  (C helpers for embit), `uhashlib`, `udisplay_f469` (LVGL and the board BSP), `qrcode`,
  `scard` (smart-card T=1 protocol for the Shield), `sdram`.

Bootloader and start-up code (`specter-bootloader`): C only, about 53k lines of `.c` in
`core/`, `lib/` (secp256k1, fatfs, crc32, bech32, crypto) and `platforms/stm32f469disco/`.
It checks the multi-signature (`sign` section, threshold of the keys in `pubkeys.c`),
writes the main firmware and bootloader copies, and sets read/write protection: the device's
root of trust.

## 6. Plan

Two targets: `specter/bootloader` first, then `specter/diy` for the C part of the main
firmware.

`specter/bootloader`:

| step | what to do |
|---|---|
| `t_releases` | releases whose upgrade file has a `boot` section or whose `initial_firmware` has a new bootloader version tag (v1.10.3 for 1.0.2) |
| `t_fetch` | download `initial_firmware_*.bin` and `sha256.signed.txt`, check the GPG signature (key fingerprint from the release body) and the hash |
| `t_source` | clone the specter-diy tag with submodules; the bootloader is the `bootloader` submodule commit |
| `t_build` | `build_firmware.sh bootloader` in the vendor's image, production keys copied first; then the instrumented rebuild of `platforms/stm32f469disco/{startup,bootloader}` |
| `t_extract` | new `fwimage.py specter` parser: start-up code at `0x08000000` (16 KiB), bootloader at `0x081C0000` analysed at base `0x0`; compare each with the local `startup.hex`/`bootloader.hex` |
| `t_verify` | two units (start-up, bootloader); `cpu` = `cortex-m4`, FPv4-SP hard-float |

`specter/diy`:

| step | what to do |
|---|---|
| `t_releases` | GitHub releases `v*` with `specter_upgrade_v*.bin` (v1.10.5 and later reproduce without the vendor's git metadata) |
| `t_fetch` | download the upgrade file(s) and `sha256.signed.txt`; check |
| `t_build` | `build_firmware.sh main` (or `all`) unmodified, then the instrumented rebuild of the MicroPython port with `arm-none-eabi-gcc`/`ar` wrapped; `mpy-cross` is a host tool and must stay out of the bundle |
| `t_extract` | parse sections, check CRCs, take `main` at `0x08020000`; compare with the local build |
| `t_verify`, `t_report` | as usual; report the share of the image that is frozen bytecode (data) separately |

Expected difficulties:

- Bootloader at base `0x0` (RAM) while stored in flash: the transplant has to use the link
  address, not the storage address.
- GCC 9 is older than the other targets' compilers; no known cverif issue with it.
- MicroPython runtime: the same situation as Coldcard's main firmware (see `coldcard.md`).
- The product is a DIY kit with a small user base; the Shield is still sold.

**Priority: medium.** Bootloader after the Coldcard bootloader (same kind of target, smaller
user base); main firmware with the Coldcard and Passport main firmwares.
