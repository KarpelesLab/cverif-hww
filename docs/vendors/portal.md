# Portal (TwentyTwo Devices)

Repository: <https://github.com/TwentyTwoHW/portal-software> (GPL-3.0-or-later). Facts below
were checked against `master` at commit `a084b3a1` (2025-11-28), tag `fw-v0.3.4` (annotated,
commit `6303a6af`, 2025-02-06), and the published files of release fw-v0.3.4 (2025-02-12).
Research date: 2026-12-19.

**Verdict: feasible in principle now that cverif reads Rust, low priority.** The firmware is
Rust for a Cortex-M4F with one C library (libsecp256k1 through `secp256k1-sys`), the release
publishes the unsigned image **and the ELF with symbols and DWARF**, and the signed file is
the image with a 64-byte signature in front and a 5-byte version behind (checked here). But
there is no reproducibility claim and no published hash, the build is a Nix flake with a
nightly Rust compiler, `build-std` and cross-language LTO (the C is compiled to LLVM bitcode
and optimised together with the Rust), the last release is from February 2025, and the
device is no longer sold (WalletScrutiny: discontinued 2024-09-20).

## 1. Device, MCU, published images

| item | value | source |
|---|---|---|
| device | Portal: NFC-only card-format signer with OLED and a capacitive button, used from a phone app | `firmware/README.md` |
| MCU | STM32L476RG, Cortex-M4F, hard-float ABI | `firmware/README.md`; `firmware/.cargo/config` (`target = "thumbv7em-none-eabihf"`); ELF header flags `0x5000400` (EABI5, hard-float) |
| flash | two banks of 512 KiB; firmware at `0x08000000` (508 KiB), 2 KiB configuration page at `0x0807F800`; bank swap for updates, no separate bootloader in the repository | `firmware/linker-scripts/device/memory.x`, `firmware/README.md` |
| other chips | NXP NT3H2111 (NFC), SSD1306 (display) | `firmware/README.md` |

Published per release (GitHub releases), fw-v0.3.4: `firmware.bin` (516232 bytes),
`firmware.elf` (16254008 bytes, with `.symtab` and `.debug_info`), `fw-signed.bin` (516301
bytes). Only one firmware release exists (`fw-v*` tags).

## 2. Release channel

- Download: `https://github.com/TwentyTwoHW/portal-software/releases/download/fw-v<version>/<file>`;
  users update from the companion app (Nunchuk and others through the SDK).
- The release body is a change summary; no hashes, no commit (the tag gives the commit).
  GitHub shows no asset digests for this (2025) release.
- Signature: a Schnorr signature by the vendor's key over `sha256(firmware.bin ‖ version)`
  (`firmware/scripts/sign.sh`, `hal key schnorr-sign`).

Checked for fw-v0.3.4: `firmware.bin` equals `arm-none-eabi-objcopy -O binary firmware.elf`;
`fw-signed.bin` is 64 bytes of signature, then `firmware.bin`, then 5 bytes `00 00 01 30 00`
(version 0.3.4 encoded as 304, variant 0). The ELF's `.comment` names rustc 1.77.0-nightly
(2024-01-30), clang 18.1.8 and LLD 18.1.8.

## 3. Image format

| offset | size | content |
|---|---|---|
| 0 | 64 | Schnorr signature |
| 64 | n | `firmware.bin`, loaded at `0x08000000` (vector table first) |
| 64 + n | 5 | version: `major×10000 + minor×100 + patch` as 4 bytes big-endian, then the variant byte |

Comparison: the published `firmware.bin` (or the middle of `fw-signed.bin`) against a local
build's `firmware.bin`. Because the vendor publishes its ELF, cverif can also be run on the
vendor's own symbols with no local link at all, comparing the local ELF's symbol table only
as a cross-check.

## 4. Build

- Procedure: `nix build .#firmware` (`flake.nix`, `firmware/default.nix`), which builds with
  crane: `cargo build -Z build-std=std,panic_abort -Z build-std-features=panic_immediate_abort
  --target thumbv7em-none-eabihf --no-default-features --features=device,production`, then
  `objcopy -O binary`. Not documented as a verification procedure.
- Pinning: `flake.lock` (nixpkgs `9f918d61`, rust-overlay `0b973d3e`, crane `529c1a0b`, all
  from July–August 2024; unchanged between the tag and `master`); Rust `nightly-2024-01-31`
  through rust-overlay; crates vendored from `Cargo.lock` and the nightly's `rust-src`
  lock file. A Nix build from a pinned lock is hermetic, so it has a good chance to reproduce,
  but nobody has claimed or checked it.
- Flags: release profile `opt-level = "z"`, `panic = "abort"`, `lto = true`; rustflags
  `-C linker-plugin-lto -C linker=clang-18 -C link-arg=-flto -C link-arg=-fuse-ld=lld
  -C symbol-mangling-version=v0`; C through the `cc` crate with `CC = clang-18` and
  `CFLAGS = -flto -fno-data-sections -fno-function-sections -fno-PIC -fno-stack-protector
  --target=thumbv7em-none-eabihf -mcpu=cortex-m4 -mthumb`.
- Reproducibility: no vendor claim. WalletScrutiny
  (<https://walletscrutiny.com/hardware/twentytwo.portal/>, page dated 2026-10-30, version
  fw-v0.3.4) shows verdict `sourceavailable`, reproducibility "❓". Not rebuilt here.

## 5. Language split

- **Rust** (in scope with cverif ≥ 0.2.2): `firmware/src` (about 5.3k lines: RTIC tasks,
  NFC protocol, handlers for wallet setup, signing, display), `gui` and `portal-model`
  (about 2.8k lines), plus crates: `bdk`/`bitcoin`/`miniscript` for PSBT and descriptors,
  `stm32l4xx-hal` (vendor fork, pinned by git revision), `rtic`, `embedded-graphics`, and
  `core`/`alloc`/`std` rebuilt from the nightly's sources.
- **C** (in scope): libsecp256k1 from `secp256k1-sys` 0.10.0, compiled with clang to bitcode
  and link-time optimised together with the Rust code.
- No interpreter, no closed blobs.

## 6. Plan for `targets/portal/portal.sh`

| step | what to do |
|---|---|
| `t_releases` | GitHub releases with tag `fw-v*` (one so far) |
| `t_fetch` | download the three files; check that `fw-signed.bin` wraps `firmware.bin` and that the ELF converts to it; record sha256 (no published hashes to compare with) |
| `t_source` | clone the tag; record the commit |
| `t_build` | `nix build .#firmware` in a Nix container with sandboxing on; then an instrumented build that also writes `cargo build --message-format=json` and `cargo metadata` for cverif (`--cargo-messages`, `--cargo-metadata`) and the C compile commands of the `cc` crate |
| `t_extract` | code at `0x08000000`; `cpu` = `cortex-m4` with FPv4-SP, hard-float |
| `t_verify`, `t_report` | Rust and C sources with the vendor's or the local ELF symbols; report Rust standard-library code (`core`, `alloc`, rebuilt by `build-std`) separately from first-party code |

Expected difficulties:

- **Cross-language LTO**: libsecp256k1 functions are inlined into Rust callers and vice
  versa, so function boundaries in the image do not follow the source files. cverif's Rust
  support has to cope with mixed-language inlining; check its documentation for LTO first.
- Nightly rustc with `build-std` and `panic_immediate_abort`: the standard library is part of
  the image and compiled with the firmware's flags; it needs the matching `rust-src`.
- clang/LLVM output only (no GCC anywhere in the image): less exercised in this repository
  than GCC output.
- Inactive product: one release, device discontinued in 2024; the value is mostly as a
  small, all-Rust test case for cverif's Rust support.

**Priority: low** for users (discontinued device), **medium as a Rust test case**: small
(about 0.5 MiB), with the vendor's ELF published.
