# Cypherock X1

Repository: <https://github.com/Cypherock/x1_wallet_firmware> (MIT). Facts below were
checked against `main` at commit `643d9129` (2026-12-08), tag `v0.6.3345` (lightweight,
commit `642271fc`), and the published files of release v0.6.3345 (2026-12-18). Research date:
2026-12-19.

**Verdict: high feasibility for the application firmware; the bootloader is not
published.** The firmware is C only (STM32 HAL, LVGL, trezor-crypto-derived crypto, the
coin applications), for a Cortex-M4F, and the release asset is the raw `objcopy` output of
the build, not a signed container: the published file is directly the image to compare. The
build runs in a Docker image with a pinned Arm toolchain (GCC 10.3-2021.10). The device's
keys are split by Shamir sharing over four NFC cards (CyCards); the card applets are another
chip's code and out of scope.

## 1. Device, MCU, published images

| item | value | source |
|---|---|---|
| device | Cypherock X1 Vault (joystick, OLED, NFC reader) plus four X1 Cards | `README.md` |
| MCU | STM32L486RG, Cortex-M4F, hard-float ABI | `STM32L486RGTX_FLASH.ld`, `startup_stm32l486xx.s`; `utilities/cmake/firmware/firmware.cmake` (`-mcpu=cortex-m4 -mthumb -mfpu=fpv4-sp-d16 -mfloat-abi=hard`) |
| application address | `0x08023000` (850 KiB) | `STM32L486RGTX_FLASH.ld` (`FLASH ORIGIN = 0x8023000`) |
| secure element | Microchip ATECC608 (`common/libraries/atecc`) | source |
| bootloader | below `0x08023000`; XMODEM update with two P-256 signatures, firewall setup (`docs/bootloader.md`) | **source not in Cypherock's public repositories** (list checked 2026-12-19) |

Published per release (GitHub releases): `Cypherock-Main.bin` (multi-coin, v0.6.3345:
700228 bytes), `Cypherock-Main-BTC.bin` (Bitcoin-only, 527560 bytes) and `version.txt`.
Older releases (until about 2023) also had `Cypherock-Initial.bin`, the factory firmware
(`VERIFY.md`).

## 2. Release channel

- Download: `https://github.com/Cypherock/x1_wallet_firmware/releases/download/v<version>/<file>`.
  The user installs firmware through the cySync desktop application, which fetches a
  signed package from Cypherock's servers (`README.md`, "communicates with the secure
  servers"); that package was not examined here. The GitHub release is the public channel.
- Version numbering: `version.txt` holds `firmware version=000:006:013:017`; the release
  name is major.minor.(patch×256+build): 0.6.3345 = 0.6.13.17. The `version.txt` asset of
  v0.6.3345 says `013:017`, while the repository file at `main` (later) says `013:016`; take
  the version from the release asset.
- Tags `v0.6.NNNN`, lightweight, not signed; `targetCommitish` of the release is `main`, so
  the commit comes from the tag only.
- The release body gives the sha256 of both binaries. Checked for v0.6.3345: the downloaded
  assets match the body and the GitHub digests (`aafd23c0…f4c3` multi-coin,
  `bd2ac393…e31f` Bitcoin-only).

## 3. Image format

- The published `.bin` is `arm-none-eabi-objcopy -O binary` of the ELF
  (`firmware.cmake`, post-build step); the release workflow builds with `-DSIGN_BINARY=OFF`.
  It starts with the vector table (v0.6.3345: initial SP `0x20018000`, reset handler
  `0x0808A911`) and is loaded at `0x08023000`. Nothing to strip.
- The device-side package (`docs/bootloader.md`, `utilities/script/index.py add-header` /
  `sign-header`): a 128-byte data header (size, magic `0x45227A01`, firmware and hardware
  version, CRC, signature over the first 64 bytes) and a 128-byte block with two P-256
  signatures over the firmware's digest, followed by the same binary. Only the binary is
  published, so the signatures cannot be checked from the release; the hash in the release
  body is the vendor's statement of what it signed.

## 4. Build

- Documented procedure (`VERIFY.md`): in the Docker image `cypherock/x1-firmware-builder`,
  clone the tag with submodules, `cmake -DCMAKE_BUILD_TYPE=Release -DFIRMWARE_TYPE=Main
  -DCMAKE_BUILD_PLATFORM=Device -G Ninja ..`, `ninja`, compare `sha256sum Cypherock-Main.bin`.
  The release CI (`.github/workflows/containerized-build.yml`) uses image tag `v1.0.0` and adds
  `-DDEV_SWITCH=OFF -DUNIT_TESTS_SWITCH=OFF -DBTC_ONLY=<ON|OFF> -DSIGN_BINARY=OFF
  -DVENDOR=Cypherock`; `VERIFY.md` still names `v0.0.0`. Use the workflow's command line.
- Environment: the image's Dockerfile is public
  (<https://github.com/Cypherock/x1_wallet_firmware_build_image>): `ubuntu:22.04`, CMake and
  Ninja 1.11.1 built from source (the `v1.0.0` image reports CMake 3.25.3), **Arm GNU Toolchain 10.3-2021.10** from Arm's server (no
  checksum), Python 3.10. The image is used by tag from Docker Hub, not by digest; rebuilding
  it from the Dockerfile gives the same compiler.
- Flags: CMake `Release` defaults (`-O3 -DNDEBUG`; no override in the tree), `-ffunction-sections
  -fdata-sections`, `--gc-sections`, newlib with `_printf_float`.
- Submodules (all public under github.com/Cypherock): `stm32-hal` (`x1_wallet_hal_stm32`),
  `common/cypherock-common` (protobuf definitions), `vendor/nanopb`, `vendor/mini-gmp`,
  `vendor/poseidon`.
- Reproducibility: claimed (`VERIFY.md`: "all our firmware builds are Reproducible build",
  since 0.4.773). WalletScrutiny (<https://walletscrutiny.com/hardware/cypherockx1/>, page
  dated 2026-10-30, version 0.6.3331) shows verdict `sourceavailable` and describes the
  procedure, with no build result. Rebuilt here: both images of v0.6.3345 reproduce
  byte for byte (section 7).

## 5. Language split

C only. Rough count at `main`: about 166k lines of `.c` in `apps/`, `src/`, `common/`
(including LVGL), plus the HAL submodule. No Rust, no interpreter, no prebuilt libraries in
the tree (`find -name '*.a'` finds none).

- `common/libraries/crypto`: trezor-crypto-derived primitives (bignum, secp256k1, ed25519,
  BIP-32/39, hashes, Monero, ChaCha20-Poly1305); `shamir`: the share split/merge across cards;
  `atecc`: cryptoauthlib for the ATECC608; `common/Firewall/sec_flash.c`: the application side
  of the STM32 firewall: `firewall_func` calls a function pointer at
  `FIREWALL_CODE_SEGMENT_ADDR + 1`, code that is in the protected segment, not in the image.
- `apps/`: one directory per coin family (Bitcoin family, EVM, Solana, NEAR, Tron, XRP,
  Stellar, ICP, Starknet, …), the inheritance and exchange apps.
- `src/`: UI flows, card operations (NFC secure channel with the cards), onboarding, settings.

## 6. Plan for `targets/cypherock/x1.sh` (and `x1-btc`)

| step | what to do |
|---|---|
| `t_releases` | GitHub releases with tag `v*` and a `Cypherock-Main.bin` asset (skip pre-0.4.773 releases, built outside Docker) |
| `t_fetch` | download the asset, check it against the sha256 in the release body and the GitHub digest |
| `t_source` | clone the tag with submodules; record the commit |
| `t_build` | the workflow's cmake/ninja command unmodified in an image built from `x1_wallet_firmware_build_image` (or the Docker Hub tag, recording its digest); then the instrumented rebuild with `arm-none-eabi-gcc`/`ar` wrapped (the toolchain file finds `arm-none-eabi-gcc` with `which`, so wrappers first on `PATH`) |
| `t_extract` | raw image at `0x08023000`, compared byte for byte; `cpu` = `cortex-m4` with FPv4-SP, hard-float |
| `t_verify`, `t_report` | as usual |

Expected difficulties:

- `-O3` (rather than the `-Os`/`-O2` of the other targets): more unrolling and inlining,
  larger functions; cverif's run time per function will be higher.
- The application calls the firewall-protected code through a function pointer to a fixed
  address (`firewall_func` in `common/Firewall/sec_flash.c`); that code is outside the image
  and unverified, and the call is an indirect call for cverif.
- The bootloader is unpublished, so the root of trust on the device is not covered, and the
  signed package users install cannot be compared with the GitHub file from public data.
- Frequent releases (v0.6.3341, v0.6.3344, v0.6.3345 in two months): pick the latest and the
  one before, as for other vendors.

**Priority: high.** Second among the new vendors, after Keycard Shell: all C, simple raw
image, pinned toolchain; only the bootloader's absence and the server-side package keep it
from first place.

## 7. Status (2026-12-21)

**Targets written: `cypherock/x1` (multi-coin, `Cypherock-Main.bin`) and `cypherock/x1-btc`
(Bitcoin-only, `Cypherock-Main-BTC.bin`, published from v0.6.3328).** `targets/cypherock/`.

- `fetch` checks the asset against the GitHub digest and the sha256 in the release body,
  the release body's "Application version" and `version.txt` (major.minor.(patch×256+build))
  against the version, and reads the tag and commit the image itself carries: version.c's
  strings (`GIT_BRANCH` "HEAD", `GIT_TAG`, the 7-digit `GIT_REV`, with `+` for a modified
  tree). `source` requires the tag's commit to start with that `GIT_REV`: the image, not
  only the lightweight tag, names the source.
- `build` runs the release workflow's `cmake -B build_Cypherock_<variant> ...` and `ninja` in
  `cypherock/x1-firmware-builder:v1.0.0` (the tag the workflow names at the release; pulled
  from Docker Hub by `lib/hww/oci.py`, manifest `sha256:cace9324…2ec2`, recorded in
  `official.json`) under bwrap, as root in a user namespace, without network, with the
  checkout at the CI job's path `/__w/x1_wallet_firmware/x1_wallet_firmware/x1_wallet_firmware`;
  then the same with the compiler wrapped. The toolchain file takes the compiler's directory
  from `which arm-none-eabi-gcc`; the post-build `objcopy` is called by name, so the wrappers
  change nothing.
- **v0.6.3345 reproduces:** both the multi-coin (`aafd23c0…f4c3`) and the Bitcoin-only
  (`bd2ac393…e31f`) images are byte-identical to the build, and the instrumented rebuilds to
  the official ones (569 and 408 units in the bundles). v0.6.3344 (multi-coin,
  `31ad72a5…4931e`) reproduces too.
- Verify, earlier test run (cverif 0.2.3, 16 jobs on a loaded machine, stopped at the default
  1800 s deadline; not committed): multi-coin v0.6.3345: 893 proved, 306 bounded,
  88 inconclusive, 337 unsupported, 53 mismatch, 8 constant-time violations; initialised data
  1947 objects, 0 differ. The mismatches are untriaged; the visible groups are cverif
  limitations: `#pragma pack(push, 1)` is not applied to struct layouts (EVM transaction
  structs: `evm_*`, `eth_get_to_address`, the `*_sign_transaction` functions; a struct
  declared `__attribute__((packed))` is read correctly), an extern function inlined by `-O3`
  while its out-of-line copy is kept (every `<app>_send_error` calling `<app>_send_result`),
  and `printf` of a constant string ending in a newline compiled to `puts`. The rest
  (trezor-crypto `bn_mult_k`, `bn_fast_mod`, `bn_addmod`; LVGL style bit-fields;
  proof-of-work nonce arguments) is to be looked at once a full run exists.
- Committed results (cverif 0.2.4, the pinned release; one run per image, 30 minutes per
  function, 3-hour deadline; triage in each `findings.json`):

  | target | version | cverif | mismatches | constant time |
  |---|---|---|---|---|
  | [`cypherock/x1`](../../results/cypherock/x1/0.6.3345/) | 0.6.3345 | 947 proved, 261 bounded, 76 inconclusive, 330 unsupported; 38.2% of code bytes, 52.1% of statements and branches; 1953 initialised objects, none differs | 44, all cverif false alarms or behaviour C leaves open | 26 violations: false alarms, design (the zero-scalar case), spec too broad (the AES round count), and low-severity leaks through the STM32L4's flash data cache (AES tables, the precomputed point table of `scalar_multiply`) |
  | [`cypherock/x1-btc`](../../results/cypherock/x1-btc/0.6.3345/) | 0.6.3345 | 744 proved, 163 bounded, 43 inconclusive, 306 unsupported; 37.8% of code bytes, 53.9% of statements and branches; 912 initialised objects, none differs | 18, the same families | 27, the same as `x1` |

  What limits coverage: 310 (Bitcoin-only: 288) functions are `UNSUPPORTED` because the
  `ASSERT` macro reads the program counter with `mov %0, pc` (KarpelesLab/cverif#208, fixed
  after 0.2.4), and the same inline assembly makes every `<app>_send_error` a false mismatch
  once GCC inlines `<app>_send_result` into it. The units have no `-g`, so cverif does not
  apply GCC's strict-aliasing rule to them: trezor-crypto's `bn_mult_k`, `bn_fast_mod`,
  `bn_addmod` are false mismatches for partially overlapping bignums (#224). The other
  families, each reduced to a small reproduction: a 2-D VLA parameter's stride (Shamir
  recovery, #216), `malloc`'s result overlapping an argument (#217), `malloc`+`memset` as
  `calloc` (#218), a static reached through an argument (#219), a struct returned through a
  temporary (#220), `strcat` folded (#221), an inline `memcmp` (#222), LVGL's heap pointer
  wrapping to `NULL` (#223); LVGL's 1-bit colour union and `_read`'s call to an undefined weak
  function are behaviour C leaves open.
- `extract`: the file is the image (no header); the vector table is checked (SP
  `0x20018000`, reset handler in the image). The ELF covers the whole file except
  objcopy's zero fill between sections (56 bytes before the 64-aligned `.text`, 8 before
  `.rodata`), which the extract step accepts. Composition (multi-coin): 93.6% C, 6.2% newlib
  and libgcc, 0.1% assembly (start-up).
- Not covered: the bootloader (unpublished) and the firewall-protected code
  `firewall_func` calls (outside the image); the signed package cySync installs is not
  public, so the link from the GitHub file to what a device runs is the vendor's statement.
