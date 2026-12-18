# Vendor documents

One document per vendor: devices and MCUs, which images are published and where, the
image format and what to strip before comparing with a local build, the vendor's build and
whether it reproduces, how much of the firmware is C (what cverif can verify), and a plan
for a target in this repository.

| document | devices | feasibility, in one line |
|---|---|---|
| [trezor.md](trezor.md) | Model One, Model T, Safe 3/5/7 | **High** for the Model One (C only, reproduces) and the core bootloaders (published, tagged); **medium** for core firmware: reproduces, commit and fingerprint in releases.json, but about a third C (the rest Rust and MicroPython bytecode), and cverif does not yet read CMSIS headers or model the stack protector. |
| [onekey-legacy.md](onekey-legacy.md) | OneKey devices on the Trezor One (legacy) code base | see the document |
| [onekey-core.md](onekey-core.md) | OneKey devices on the Trezor core code base | see the document |
| [keepkey.md](keepkey.md) | KeepKey | **Target written** (`keepkey/keepkey`, `keepkey/keepkey-btconly`): C only, Cortex-M3, Trezor One-derived; 7.14.2 and 7.14.3 reproduce, signatures checked, libopencm3 (prebuilt in the image) rebuilt into the bundle. Verify to run. |
| [bitbox.md](bitbox.md) | BitBox02, BitBox02 Nova | **Target written** (`bitbox/bitbox02-multi`, `bitbox/bitbox02-btconly`): v9.30.0 reproduces byte for byte (both editions), GPG-signed assertion and tag, P-256 signature chain checked; built in the vendor's published container, rootless. About a quarter of the image is C (platform, drivers, secure-chip code, secp256k1-zkp), much of it link-time optimised; the rest is Rust, in scope since cverif 0.2.2 (coin logic, keystore, API). |
| [coldcard.md](coldcard.md) | Mk4, Mk5, Q | **Targets written** (`coldcard/mk4-bootloader`, `coldcard/q1-bootloader`, `coldcard/mk`, `coldcard/q1`): the bootloaders (C only) reproduce byte for byte with Arm GCC 10.3-2021.10 (Mk4 3.3.0, 3.2.1; Q 1.1.0, 1.0.4); the main firmware reproduces with the vendor's `make repro` (5.6.3, 1.5.3Q), but half of it is MicroPython bytecode, so only the C under it (VM, libngu, C modules, HAL) is in scope. No container engine needed (bubblewrap). |
| [keystone.md](keystone.md) | Keystone 3 Pro | **Low-medium.** Application extractable (QuickLZ-compressed update file, checked against the vendor's hash); its Rust wallet logic is now in scope (cverif ≥ 0.2.2), but the bootloader inside the release is closed, the MCU has closed parts, and the build is heavy, nightly-Rust and loosely pinned. |
| [keycard-shell.md](keycard-shell.md) | Keycard Shell | **Target written** (`keycard/shell`, `keycard/shell-btc`, `keycard/shell-bootloader`): C only, STM32H573 (Cortex-M33); v1.5.3 reproduces (the CI-published firmware hash for both firmwares; every image byte-identical with its 64 bytes at offset 588 zeroed); source commit from the CI run the release links. |
| [cypherock.md](cypherock.md) | Cypherock X1 | **Target written** (`cypherock/x1`, `cypherock/x1-btc`): C only, STM32L486 (Cortex-M4F); the release asset is the raw build output; v0.6.3345 reproduces byte for byte (both editions) in the vendor's GCC 10.3 container; the image names its commit. Bootloader not published. |
| [specter.md](specter.md) | Specter DIY, Specter Shield / Shield Lite | **Medium.** C bootloader (and start-up code) published inside the initial flash image, well-pinned Docker build; main firmware reproduces but its wallet logic is MicroPython. |
| [passport.md](passport.md) | Passport Core, Passport Founder's Edition | **Medium-low.** 2048-byte header, published build hash (checked for v2.4.0); wallet logic MicroPython (out of scope), native part C plus a small Rust library (in scope), compiler from Ubuntu's archive; bootloader not published. Passport Prime is Cortex-A (out of scope). |
| [portal.md](portal.md) | Portal (TwentyTwo Devices) | **Low** (medium as a Rust test case). Rust plus libsecp256k1 (cross-language LTO, clang/LLVM) on STM32L476 (Cortex-M4F); the release publishes the image and the ELF with symbols; Nix-pinned build but no reproducibility claim or hash; one release (2025-02), device discontinued. |

Suggested order (all candidates, revised 2026-12-19 for cverif's Rust support, 0.2.2 and
later): KeepKey and BitBox02 (targets written; BitBox02's Rust three quarters are now in
scope, so it is the most valuable re-run); Keycard Shell (target written); Cypherock X1 (target written);
Coldcard bootloader; Specter bootloader; Keystone (its Rust wallet logic moves it up, but the
build and closed bootloader keep it below the clean targets); Coldcard main firmware; Specter
main firmware; Passport Core; Portal (small, all-Rust: a good test case for cverif's Rust
support rather than for users). After these, only if there is time: BITHD (a Trezor One
fork with signed images on GitHub, cheap with the existing legacy machinery, but the product
is no longer sold) and BitBox01 (end of life). Bitkey, Prokey and Ledger apps are blocked
(below) until images or a way to obtain them are published.

The Rust parts of the existing Trezor core targets (`trezor/t2t1`, `t2b1`, `t3b1`, `t3t1`
and the core bootloaders, whose UI is Rust) and of the OneKey core targets are now in scope
as well: their results so far cover C only, and a re-run with the Rust sources (cverif
`--cargo-messages`, `--cargo-metadata`) would extend coverage to the Rust UI and, in the
firmware, the Rust protocol and layout code. MicroPython bytecode (Trezor core, Coldcard,
Specter, Passport) stays out of scope.

## Not documented separately

Checked on 2026-12-19 (repositories, release pages, WalletScrutiny's hardware pages at
<https://gitlab.com/walletscrutiny/walletScrutinyCom> commit `ad6a8a25`); one line each.

Blocked (in scope in principle, but no image to compare):

- **Bitkey** (Block): firmware is C for Cortex-M33 (Silicon Labs EFR32MG24; the 2026 W3
  device adds an STM32U585), source in <https://github.com/proto-at-block/bitkey>
  (`firmware/`), but firmware images are delivered by Block's servers through the app and not
  published, and the README says outside parties cannot build it (proprietary fingerprint
  library). Source snapshots carry no firmware version tags (`source/<date>` tags only).
- **Prokey Optimum**: Trezor One fork (STM32F205, C), <https://github.com/prokey-io/prokey-optimum-firmware>;
  GitHub releases have no binaries (v1.10.5, 2023), images come only through the vendor's web
  app; repository inactive since 2023.
- **Ledger** (Nano S Plus, Nano X, Stax, Flex): the OS (BOLOS) is closed. Apps are open
  source (C or Rust, built with clang as position-independent code), but app binaries are not
  published: Ledger's manager API (`manager.api.live.ledger.com/api/v2/apps/by-target`) lists
  each app's sha256 `hash`, size and a `sourceURL`, and the code is installed through Ledger's
  HSM session, not downloadable. Some `sourceURL`s point to repositories that do not exist
  publicly (the Bitcoin app's `LedgerHQ/app-bitcoin-dev`). A target would have to rebuild
  an app and match Ledger's hash, which needs the exact hashing and builder image; not worth
  it before the others.

Possible but low value:

- **BITHD Razor / Watch**: Trezor One fork, C, <https://github.com/bithd/bithd-mcu>; signed
  images on GitHub releases (v4.2.0, 2022-12); WalletScrutiny reproduced 4.1.8; product no
  longer sold.
- **BitBox01** (Shift Crypto): C, Atmel SAM4S (Cortex-M4), <https://github.com/digitalbitbox/mcu>
  (archived); `firmware.deterministic.7.1.0.bin` and signed file on GitHub (2020); end of life
  (sending removed from the BitBoxApp in 2025).
- **Cardware**: C on STM32H743 (<https://github.com/cardware-wallet/cardware-hardware>), but
  the firmware is not upgradable and no image is published.

Out of scope (not Arm Cortex-M, or not firmware cverif can read):

- **Blockstream Jade / Jade Plus / Jade Core**: ESP32 / ESP32-S3 (Xtensa).
- **Frostsnap**: ESP32-C3 (RISC-V), Rust.
- **Krux**: Kendryte K210 (RISC-V), MicroPython.
- **SeedSigner**, **Pitrezor**: Raspberry Pi (Linux, Python).
- **Passport Prime**: SAMA5D2 (Cortex-A5), KeyOS in Rust.
- **GridPlus Lattice1**: firmware not published (the repositories hold tools and release
  notes); Linux general-purpose side.
- **SafePal S1**: incomplete source (<https://github.com/SafePalWallet/safepal-s1>, WalletScrutiny
  `nosource`); runs U-Boot and Linux according to the Kraken review WalletScrutiny quotes.
- **Satochip, Seedkeeper, Satodime, Keycard (card), GridPlus SafeCard**: JavaCard applets.
- **Coinkite Tapsigner / Satscard**, **Tangem**, **Arculus**: closed smart-card firmware
  (Coinkite publishes the protocol only).
- **NGRAVE Zero, ELLIPAL Titan, D'CENT** (binaries-only repository), **SecuX**, **CoolWallet**,
  **imKey**, **BC Vault**, **Archos Safe-T**: no firmware source (WalletScrutiny `nosource`).
- **BitBox03**: not released (no tag at `BitBoxSwiss/bitbox02-firmware` as of 2026-12-19).
