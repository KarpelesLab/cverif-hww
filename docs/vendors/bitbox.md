# BitBox02 (Shift Crypto / BitBox Swiss)

Repository: <https://github.com/BitBoxSwiss/bitbox02-firmware> (Apache-2.0). Facts below were
checked against `master` at commit `20f799a8` (2026-12-03), tags `firmware/v9.27.1`
(`391864cd`) and `firmware/v9.29.0` (`0e94aae3`), and the published release files.
Research date: 2026-12-04. Targets written and run 2026-12-19 (section 6).

**Verdict: feasible, with the best release metadata of the four, and now in scope almost
entirely.** The image format is trivial (a 588-byte signature prefix on the build output),
the Docker build is documented, reproduced by the maintainers and by WalletScrutiny, and the
published unsigned hash can be checked directly. Over the years most of the application logic
has moved to Rust (statically linked into the same image, about three quarters of it); since
cverif 0.2.2 reads Rust as well as C, the coin logic, keystore and API are in scope too, next
to the C platform layer, drivers, secure-chip code and C libraries (secp256k1-zkp, fatfs).
Only the closed QTouch blobs and the toolchain libraries stay out. (Revised 2026-12-19 for
cverif's Rust support.)

## 1. Devices, MCUs, published images

| device | MCU | other chips | source |
|---|---|---|---|
| BitBox02 (Multi, Bitcoin-only) | Microchip ATSAMD51J20A, Cortex-M4F | secure chip ATECC608B (older) or Infineon OPTIGA Trust M (newer units, `src/optiga/`) | `README.md`, `CMakeLists.txt` (`-mcpu=cortex-m4 -mfloat-abi=softfp -mfpu=fpv4-sp-d16 -D__SAMD51J20A__`) |
| BitBox02 Nova (Multi, Bitcoin-only) | same MCU, same unsigned firmware binary | Bluetooth: Renesas DA14531 | `releases/README.md`, `src/da14531/`, `bitbox-da14531-firmware.bin` |
| BitBox03 | STM32U5A9 / U5G9 (Cortex-M33) | — | in development in `src/rust/bins/bitbox03-*` (Rust only); no release |

Since v9.25.0 one tag serves both editions and both products; each release has four signed
files (BitBox02 / Nova × Multi / Bitcoin-only). From the release notes and `releases/README.md`:
the unsigned firmware binaries are the same for BitBox02 and Nova (except v9.26.2), so there
are two distinct unsigned images per release, Multi and Bitcoin-only.

Published images:

- **Firmware**: `firmware-<product>-<edition>.vX.Y.Z.signed.bin` on GitHub releases (from
  v9.23.1; v9.23.0 has a mix; older: `firmware.vX.Y.Z.signed.bin` and `firmware-btc.vX.Y.Z.signed.bin`, up to
  v9.23.0 also the unsigned `firmware.vX.Y.Z.bin`).
- **Bootloader**: two stages since 2026 (`src/bootloader/`, `bootloader-stage0.ld`,
  `bootloader-stage1.ld`): stage0 (8 KiB at `0x0`, version 3) and stage1 (at `0x2000`, signed,
  version 1.2.3; 1.2.4 for development builds). Their binaries are committed in
  `src/bootloader_upgrade/bin/` with `checksums.txt`, and are delivered to devices embedded in
  "intermediate" firmware releases (v9.26.2: bootloader v1.2.2; v9.27.2: stage0 v3 and stage1
  v1.2.3, per `CHANGELOG.md`). There is no separate bootloader download, and no
  reproducibility assertion for the bootloader in `releases/`.
- **DA14531 (Nova) firmware**: a binary blob in the repository
  (`bitbox-da14531-firmware.bin` + `.sha256`), linked only into `factory-setup`; out of scope
  (another chip's code, source not in this repository).

## 2. Release channel

- Download: GitHub releases,
  `https://github.com/BitBoxSwiss/bitbox02-firmware/releases/download/firmware%2FvX.Y.Z/<file>`.
  The BitBoxApp installs firmware it bundles (not reviewed here); the GitHub release is the
  public channel.
- Tags: `firmware/vX.Y.Z` (Multi; since v9.25.0 also Bitcoin-only), before that
  `firmware-btc-only/vX.Y.Z` for Bitcoin-only; `bootloader/vX.Y.Z`,
  `bootloader-stage0/vN`. Tags are GPG-signed (tagger Marko Bencun). Some tags have no release
  (v9.28.0, whose changes ship in v9.29.0; v9.25.1 has only a simulator).
- Metadata per release (body): the "hash shown by the BitBox02 at startup" for each of the
  four files; GitHub asset digests. The **unsigned** hash and the commit are in the repository:
  `releases/firmware-vX.Y.Z/assertion-bitbox02-{multi,btconly}.txt` give tag, commit and sha256
  of the unsigned binary, with GPG signatures of maintainers and outside builders
  (`assertion-*-<name>.sig`, keys in `releases/pubkeys/`).
- At `master` `20f799a8`, assertion directories exist up to `firmware-v9.27.1`; v9.27.2 and
  v9.29.0 (released 2026-11-19) have none yet, although the v9.29.0 release body links to
  `releases/firmware-v9.29.0`. So for the newest releases the commit comes from the tag only.
- Signatures: inside the signed file (below); keys: 3 root keys in the bootloader, 3 signing
  keys certified by them in the file.

Checked: for v9.27.1, the BitBox02 and Nova Bitcoin-only files both contain the unsigned
image with sha256 `4fbf3da0…e24a92`, as in `assertion-bitbox02-btconly.txt` (commit
`391864cd`, which tag `firmware/v9.27.1` resolves to); monotonic version 55.

## 3. Image format

From `releases/describe_signed_firmware.py` and `src/bootloader/`:

| offset | size | content |
|---|---|---|
| 0 | 4 | edition/product magic (big-endian): `653F362B` BitBox02 Multi, `11233B0B` BitBox02 BTC, `5B648CEB` Nova Multi, `48714774` Nova BTC |
| 4 | 388 | signing pubkeys data: version (4) + 3 signing keys (64 each) + 3 root signatures (64 each) |
| 392 | 196 | firmware data: monotonic version (4, little-endian) + 3 signatures (64 each) |
| 588 | — | the firmware binary exactly as the reproducible build outputs it (`firmware.bin` / `firmware-btc.bin`) |

- Load address: the firmware binary goes to `FLASH_APP_START` = `0x10000` (`src/flags.h`:
  bootloader 56 KiB + 8 KiB shared data; `firmware.ld`: `rom ORIGIN = 0x00010000`). The
  signature data is stored by the bootloader elsewhere; it is not part of the code.
- Comparison: strip the first 588 bytes; the rest must equal the local build byte for byte.
  Nothing has to be zeroed.
- What is signed (and shown on screen): from monotonic version 57,
  `sha256(0x01 ‖ product_id ‖ version ‖ firmware padded with 0xFF to 884736 bytes)`, the
  signature verifier hashing this once more; versions 51–56 without the `0x01`; up to 50
  `sha256d(version ‖ padded firmware)`. `t_extract` can recompute this and compare it with the
  hash in the release body (a check that the right bytes were parsed, not of the signatures).

## 4. Build

- Documented procedure (`releases/README.md`, `releases/build.sh`): `./build.sh <tag> "make
  firmware EDITION=multi"` (or `EDITION=btc-only`; for v9.27.1 and older `make firmware` /
  `make firmware-btc`, and per-product `make firmware-blupgrade-…` for v9.26.2). The script
  clones the tag with submodules, fetches tags (the build reads them to decide on pre-release
  metadata), builds the Docker image from the repository's `Dockerfile` with
  `--platform linux/amd64 --no-cache`, and runs the make command in it. Output:
  `temp/build-bitbox02-cmake-relwithdebinfo/bin/firmware{,-btc}.bin` (v9.28.0+) or
  `temp/build/bin/…` before.
- Environment (`Dockerfile`): `ubuntu:22.04` with `apt-get upgrade` (not pinned), Arm GNU
  toolchain 15.2.rel1 pinned by sha256, Rust 1.96.0 (`rust-toolchain.toml`) installed with
  rustup, `cbindgen` 0.29.2 and `bindgen-cli` 0.72.1 with `--locked`, Rust crates vendored in
  `external/vendor/`. The Docker image itself is not published by digest; each verifier
  builds it.
- Known quirks recorded in `build.sh`: v9.26.3 needs its own tag deleted after fetching (its
  binaries accidentally had pre-release metadata); v9.15.0 needs `--locked` patched into the
  Dockerfile; v4.1.0 and older need `python` installed by hand. `releases/README.md` says
  plainly that binaries are "only practically reproducible for a limited amount of time".
- Build: CMake (C, `-Os`, `RelWithDebInfo`, `-ffunction-sections -fdata-sections`, newlib nano)
  plus Cargo for a static library `lib<firmware>_rust_c.a` (`src/rust/bitbox02-rust-c`, release
  profile `opt-level = 'z'`, `lto = true`, `codegen-units = 1`). Several Rust crates compile C
  with the `cc` crate inside Cargo: `bitbox-secp256k1` (secp256k1-zkp), `fatfs-sys`,
  and `bitbox-lvgl-sys` (LVGL, used only by the BitBox03 crates).
- Reproducibility: claimed, with signed assertions by maintainers and outside builders in
  `releases/`. WalletScrutiny (<https://old.walletscrutiny.com/hardware/bitBox2>) reports
  v9.21.0 Multi as reproducible; the current page (<https://walletscrutiny.com/hardware/bitBox2>,
  dated 2026-10-30, version 9.27.1) shows verdict `sourceavailable` with no newer build result.
  Rebuilt here for v9.30.0 (section 6): both editions reproduce.

## 5. Language split

Line counts at `master` (rough, for orientation): about 75k lines of C and headers in `src/`
outside `src/rust`, about 85k lines of first-party Rust in `src/rust`, plus vendored C
(`external/`: ASF4 drivers, cryptoauthlib, OPTIGA Trust M host library, SAMD51 device files,
LVGL; secp256k1-zkp and fatfs under `src/rust/*/depend`) and vendored Rust crates.

- **Rust** (in scope with cverif ≥ 0.2.2, through `--cargo-messages`/`--cargo-metadata`):
  the API and all coin logic (Bitcoin, Ethereum, Cardano, …), the keystore, Noise, the
  workflows and much of the UI logic (`bitbox02-rust`), built into `lib<fw>_rust_c.a` with
  `lto = true`; plus Rust's `core`/`alloc` and `compiler_builtins` from the toolchain.
- **C** (in scope): startup and platform (`src/platform`, `src/system.c`, memory/flash
  handling `src/memory`), USB/HWW/U2F transport, screen and UI primitives, touch, SD card,
  the secure-chip layers (`src/securechip`, `src/atecc`, `src/optiga` and the vendored
  cryptoauthlib / OPTIGA libraries: the secure-chip protocol and the key-derivation calls into
  the chip), `src/pukcc` (P-256 via the SAMD51 crypto accelerator), and C libraries compiled through
  Cargo (secp256k1-zkp, fatfs).
- **Closed blobs**: Microchip QTouch libraries (`external/asf4-drivers/qtouch/lib/gcc/
  libqtm_*.a`, linked into firmware and stage1), `external/lib/libarm_cortexM4l_math.a`
  (CMSIS-DSP; whether it is linked in was not checked) and libssp. They show up as
  unverified bytes.

Best cverif targets: the Rust keystore and signing code (`bitbox02-rust`: seed handling,
BIP-32 derivation, the Bitcoin and Ethereum signing flows and what they show on screen); the
secure-chip and memory code in the firmware (C, security-relevant); the C crypto
(secp256k1-zkp: the signing primitive Rust calls); and **bootloader stage0**,
which is pure C (`src/bootloader/stage0/*.c`, `pukcc`, OLED driver; 8 KiB) and checks the
stage1 signature. Stage1 links a Rust library too.

## 6. Targets: `bitbox/bitbox02-multi` and `bitbox/bitbox02-btconly`

`targets/bitbox/common.sh` holds the steps; `bitbox02-multi.sh` and `bitbox02-btconly.sh` set
the edition (`multi`/`btconly` in file names, `EDITION=multi`/`btc-only` for make, image
`firmware`/`firmware-btc`). Releases whose Makefile takes `EDITION=` (v9.28.0 and later) are
supported; older ones fail in `t_source` with a message. Run on 2026-12-19 on
`firmware/v9.30.0` (commit `943f863a`), both editions: **both reproduce byte for byte.**

| step | what it does |
|---|---|
| `t_releases` | GitHub releases with tag `firmware/v*` and the edition's `firmware-bitbox02-<edition>.v*.signed.bin` |
| `t_fetch` | the BitBox02 and the Nova file of the edition, each checked against GitHub's digest; the startup hash of each recomputed and compared with the release body; from `master` (its commit recorded) `releases/firmware-vX.Y.Z/assertion-bitbox02-<edition>.txt`, its `.sig` files and `releases/pubkeys/`. Fails unless the assertion's tag is the release's, its unsigned sha256 is the one inside the published file, the Nova file holds the same unsigned binary, and every GPG signature on the assertion verifies (with `gpgv`, against the key of the signer the file name gives) |
| `t_source` | `build.sh`'s checkout: the tag with submodules, then `git fetch --tags` (the build reads tags for pre-release metadata). The tag must resolve to the assertion's commit, and its GPG signature must verify with `releases/pubkeys` (`git verify-tag`) |
| `t_build` | `make firmware EDITION=...` with the checkout at `/bb02`, as `build.sh` runs it, in the vendor's build container (below), without network (Cargo runs `--offline`); its `firmware*.bin` must equal the assertion's hash (`official.json`). Then `make clean` and the instrumented rebuild, which must be identical |
| `t_extract` | `fwimage.py bitbox02`: magic, product, monotonic version, startup hash; the signing keys' certificate (2 of the 3 root keys of the tag's `src/bootloader/bootloader.c`) and the firmware signatures (2 of 3 signing keys), P-256, as the bootloader checks them; the code is the file after 588 bytes, at `0x10000` |

**Build environment.** `releases/build.sh` builds the repository's `Dockerfile` (`docker build
--no-cache`, an unpinned `apt-get upgrade` on `ubuntu:22.04`) and runs the make command in it.
This machine has no running container engine, so the target uses the image the same
Dockerfile gives in the vendor's CI: `shiftcrypto/firmware_v2:<.containerversion>` (the image
`make dockerpull` fetches; CI refuses a changed Dockerfile without a new version). The new
`lib/hww/oci.py` pulls it from Docker Hub (every blob checked against its digest; the manifest
digest is recorded in `official.json`) and unpacks it into `work/env/`; the build runs in it
with `bwrap` in a user namespace (uid 0 mapped to the user, a throw-away overlay over the
image as with `docker run --rm`, the image's `Env`). For v9.30.0: `firmware_v2:60`, manifest
`sha256:6193696c…a3b4e2a` (Arm GNU Toolchain 15.2.rel1, rustc 1.96.0, cmake 3.22.1, clang 22.1.8).
The build in it reproduced both editions' asserted hashes, so the choice of image made no
difference to the output.

**Instrumented rebuild.** Wrappers for `arm-none-eabi-{gcc,cc,gcc-ar,ar}` first on `PATH`
catch CMake's calls (`arm.cmake` names `arm-none-eabi-gcc` and `arm-none-eabi-gcc-ar`) and the
`cc` crate's in the Cargo build scripts (for `thumbv7em-none-eabi` it calls
`arm-none-eabi-gcc`/`-ar`; `scripts/bootstrap-cargo-config` sets `CC_` only for the thumbv8m
target). Two things needed help:

- *C objects in the Rust static library.* rustc writes `lib<fw>_rust_c.a` itself, with the
  objects of the `cc` crate's archives (secp256k1-zkp, its `precomputed_ecmult*`, fatfs,
  ctaes, `secp256k1-sys`'s `lax_der_parsing`) under their own member names
  (`c34c43d1bc2b2923-secp256k1.o`). The target logs one archiver call per such member that
  names exactly one logged compile output (`.members.py`, `build/members.log`), so the
  bundle exporter traces it.
- *Link-time optimisation.* The firmware's own C and the secure-chip libraries
  (`src/CMakeLists.txt`: `-flto -ffat-lto-objects`, linked with `-flto`) reach the image
  through GCC's ltrans temporaries, which the map names instead of the units.
  `export_bundle.py` now takes, when the map has ltrans inputs, the `-flto` units of the link
  (objects on its command line and members of its archives) that define a function the ELF
  has; `linkmap.py` counts those bytes as "C, link-time optimised". Cross-unit inlining
  means a function's code may hold other units' functions; cverif reads all units in one run.
- *Rust, for cverif's Rust support (0.2.2 and later).* `cargo` is wrapped too (CMake's
  `find_program` finds the wrapper first on `PATH`); the wrapper is Python, because `sh`
  drops the `CFLAGS_thumbv7em-none-eabi` variable the build sets for the `cc` crate (a shell
  wrapper made ctaes compile without its flags, and the image differ). After the build the
  logged `cargo rustc ... --crate-type=staticlib` runs again as it ran (directory, environment)
  with `--message-format=json`; the library must be unchanged (nothing is rebuilt). With it,
  `cargo metadata` of the manifest and `rustc --print cfg` with the build's `RUSTFLAGS`.
  `lib/container/export_rust.py` copies every package directory the messages name (123-140
  packages: the workspace, `external/vendor`, and the `core`/`alloc`/`compiler_builtins`
  sources of `-Zbuild-std`) and the build scripts' out dirs into the bundle (`bundle/rust/`).
  `verify.py` then passes `--cargo-messages`, `--cargo-metadata` (paths moved under the
  bundle's `root/`), `--cargo-crate bitbox02_rust_c` and `--rust-cfg` to the first run.

Results of the run:

| | v9.30.0 Multi | v9.30.0 Bitcoin-only |
|---|---|---|
| published sha256 | `f2516d28…e94a0a46` | `6a70af6c…d2bfffa4c` |
| unsigned sha256 (= assertion = build) | `c9908014…a2a0e7a0` | `ff28d3eb…dfea6f697` |
| startup hash (= release body) | `198ae29f…0fac80f8` | `28eae7b7…96c03465` |
| assertion signatures | benma: good | benma: good |
| monotonic version; signatures | 59; root keys 0, 1 and signing keys 1, 2 verify (the third of each empty) | same |
| Nova file | same unsigned binary | same unsigned binary |
| code length; transplant | 656820; 0 bytes differ, nothing uncovered | 512156; 0 bytes differ, nothing uncovered |
| units in the bundle | 150 (111 of them `-flto`) | 146 (107 `-flto`) |
| image by origin | Rust 74.4 %, C (LTO) 12.7 %, C 10.6 %, toolchain 1.4 %, QTouch blobs 0.7 % | Rust 68.7 %, C (LTO) 15.0 %, C 13.6 %, toolchain 1.7 %, QTouch blobs 0.9 % |

The C share is about a quarter of the image: Rust holds the API, coin logic, keystore and
most of the UI; the C covers the platform, drivers (ASF4), USB/U2F, screen primitives, memory
and the secure-chip layers (ATECC608 via cryptoauthlib, Optiga Trust M), plus secp256k1-zkp,
fatfs and ctaes compiled through Cargo. Not linked from source: the QTouch libraries (closed
Microchip blobs), newlib/libgcc, and Rust's `compiler_builtins`.

### Committed results

| target | version | cverif | mismatches |
|---|---|---|---|
| [`bitbox/bitbox02-multi`](../../results/bitbox/bitbox02-multi/9.30.0/) | 9.30.0 | 766 proved, 128 bounded, 28 inconclusive, 149 unsupported; 17.9% of code bytes, 65.4% of the read source's statements and branches (cverif 0.2.11, the same 23 mismatches as 0.2.10; one run over the full 187-unit bundle, C and Rust, `-fhosted`, `--compiler gcc-15.2.1`, 8-hour deadline; 0.2.9: 469 proved, 9.8%) | 23, all cverif false alarms (none a difference); 280 initialised objects compared, none differs |
| [`bitbox/bitbox02-btconly`](../../results/bitbox/bitbox02-btconly/9.30.0/) | 9.30.0 | 719 proved, 117 bounded, 27 inconclusive, 115 unsupported; 21.8% of code bytes, 65.4% of the read source's statements and branches (cverif 0.2.11, the same 23 mismatches as 0.2.10; the 184-unit bundle of the fixed exporter, `-fhosted`, `--compiler gcc-15.2.1`; 0.2.9: 460 proved, 12.3%) | 23, all cverif false alarms (none a difference): 21 as on the Multi, `hww_setup` (`realloc` alignment, #261) and `f_opendir` (overlapping objects); 256 initialised objects compared, none differs |

The image reproduces byte for byte, so a mismatch is cverif's reading of the source; each is
triaged in the result's `findings.json`:

- *cverif 0.2.10, full bundle* (2026-12-31; #268 fixed): 22 of 0.2.9's 27 mismatches are proved
  or bounded; 23 remain or are new, most in functions `UNSUPPORTED` before. LTO's specialisation of
  externals for their callers' arguments (#259; 15 functions, the counterexamples pass arguments no
  caller does); two merged Rust helpers at one address (#297); a `memset` of more than 1024 bytes
  (#295); a fresh `malloc` block compared before it escapes (#296); the stack guard taken to change
  across callees (#272); `strlen(s) != 0` folded (#265); a `malloc` result placed on a live object
  (#217). The 0.2.9 notes below are kept for reference.

- *Rust turns GCC's strict-aliasing rule off for the C* (cverif#258): 5 mismatches
  (`usbdc_start`, `secp256k1_fe_impl_from_storage`, `lv_font_get_glyph_dsc_fmt_txt`, ...) and
  3 inconclusive secp256k1 helpers, whose counterexamples overlap objects of different struct
  types. Without the Rust inputs they are proved or bounded.
- *GCC's `arm_acle.h`* (included by CMSIS's `cmsis_gcc.h`) switches off, for the whole unit,
  cverif's fitting of statics to their callers and GCC's aliasing rule (cverif#262): 7 in the
  ASF4 drivers (`_rand_sync_read_data`, the three `__NVIC_*` copies, `usbdc_cb_ctl_done`,
  `_usb_d_dev_ep_trans`, `_usb_d_dev_ep_get_status`).
- *Link-time optimisation* specialised external functions for their callers' arguments
  (cverif#259): `mbedtls_md_free`/`_starts` (no `ctx == NULL` test), `util_utf8_copy`/`_strlcpy`
  (no `dst_len == 0` test), `spi_mem_sector_erase` (no alignment test; its one caller aligns).
- *The bundle*: units whose every function GCC inlined at link time (`atca_debug.c`,
  `calib_counter.c`, `calib_info.c`, `atca_iface.c`, `calib_basic.c`, `pal_os_memory.c`) are
  left out by `export_bundle.py`, which takes only the `-flto` units that define a function of
  the ELF: 6 "binary returns without calling ..." (`calib_random`, `atecc_model`, ...). To fix
  here: take every `-flto` unit the link reads.
- `malloc`'s result not taken as aligned (cverif#261): `trinary_choice_create`.
- `sd_erase_file_in_subdir`, `sd_load_bin`, `sd_write_bin`: GCC folds `strlen(fn) != 0` into
  `fn[0] != 0`; the code matches the source, cverif reports at a critical section deep in the
  mount path (cverif#265, not reduced).

Coverage: almost none of the Rust is read: 36 crates are skipped, among them the top crate
`bitbox02-rust-c` (`#[global_allocator]`), `bitbox02`, `util` and the bindgen crates
(cverif#264), so the result covers the C (about a quarter of the image). Statics of the
`-flto` units (`NAME.lto_priv.N`, or under an empty `STT_FILE`) cannot be located (cverif#260):
81 unsupported, 16 inconclusive. `__attribute__((cleanup))` (the `UTIL_CLEANUP_*` zeroising
helpers) is not modelled (cverif#263): 22 unsupported, `random_32_bytes`, `atecc_kdf` among
them. The 3-hour deadline stopped four secp256k1 signing functions already at the work limit;
none was left unstarted.

### Test verification (cverif 0.2.3, not committed)

`bitbox/bitbox02-multi 9.30.0` was verified end to end with cverif 0.2.3 (2026-12-19, 32 jobs,
the C in 5 runs of at most 32 units; the published results wait for the pin to move). 513
functions proved, 206 bounded, 27 inconclusive, 39 mismatches, 77 unsupported; 10.6 % of the
image's code bytes proved (the C is about a quarter of the image). Not triaged one by one; the
mismatches seen fall in classes that come from the build, not from a difference:

- *Link-time optimisation.* A function's code holds what GCC inlined from other units
  (`screen_process*` calls `malloc` where the source calls `waiting_create`/`screensaver_create`;
  `calib_*` no longer call `atca_trace`; `usb_frame_process`, `_timeout_cb`, `atecc_model`,
  `optiga_crypt_hmac_verify`, `ifx_i2c_tl_transceive`, `util_utf8_*`), more so when the
  callee's unit is in another of the 5 runs. 12 `static _render` functions (one per UI
  component) are mismatched on their indirect call targets. Variables LTO made local
  (`usb_processing`, `_frame_buffer`, `screen_front_color`, ...) "could not be located": most
  of the 77 unsupported.
- *Argument ranges GCC derived from every call site* of a static function: `__NVIC_EnableIRQ`
  and friends (CMSIS) lose their `IRQn >= 0` test, `_rand_sync_read_data` (only called with 8
  and 32) loses its loop for `n_bits > 32`, `gpio_set_pin_*`, `mbedtls_md_*` (never called
  with `NULL`). cverif takes such a function as callable with any argument.
- `secp256k1_*.constprop.0` clones whose interface cverif could not determine; `atecc.c`'s
  `__attribute__((cleanup))` is not modelled (unsupported).

**cverif limitations met** (reported to the coordinator, not filed):

- *Rust refused*: `--cargo-messages` fails with "ambiguous Cargo library 'hex_conservative'
  from multiple packages" when two versions of one crate are linked (hex-conservative 0.2.1
  and 1.0.1 here), with or without `--cargo-metadata`; a two-crate project reproduces it.
  `verify.py` then runs the C without Rust and records the refusal in `merged.json` (`rust`).
- *Memory*: cverif holds every unit's reading before it verifies; with the SAMD51 device
  headers that is ~1.3 GB a unit, so the 150 units do not fit one run under the 96 GB cap
  (aborted before any function started, also with 0.1.20 and 0.2.2). `HWW_MAX_UNITS=32`
  splits them, at the cost of cross-unit knowledge.
- `src/qtouch/qtouch.c` is skipped: GCC's range designator `[0 ... N - 1]`.

Not done: the bootloader (stage0 and stage1: no published image outside the intermediate
firmware releases), releases before v9.28.0 (other make commands and build directory).

**Priority: medium-high.** Second after KeepKey: clean format and metadata, but the
verified share of the image will be well below Trezor One's, and the report must say that the
coin logic is Rust.
