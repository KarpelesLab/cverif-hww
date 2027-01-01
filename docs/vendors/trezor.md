# Trezor (SatoshiLabs)

Repository: <https://github.com/trezor/trezor-firmware> (GPLv3, monorepo: `legacy/` for the
Model One, `core/` for every later model). Facts below were checked against the tags
`legacy/v1.14.3` and `core/v2.13.1` (both commit `4289e23b`), `core/bl2.1.16` (commit
`764df17a`), and the files published on data.trezor.io. Research date: 2026-12-04.

**Verdict.** The release channel and the reproducible build are as good as it gets: every
release names its commit and the fingerprint of the image, and the vendor's one-command
Docker build reproduces the published images byte for byte (signatures aside) for the
Model One and, checked here, the Safe 5. The Model One is C only and fully in scope. The
core models are about one third C code (kernel, drivers, trezor-crypto, the MicroPython
interpreter); the rest is Rust (UI, protobuf, much of the logic) and MicroPython bytecode,
out of cverif's scope. The bootloaders are published as separate images with a source tag
and are the most valuable core targets (small, C with a Rust UI). On core, the pinned cverif
currently skips most of the C (see [results](#results)): it cannot read CMSIS's
`cmsis_compiler.h` or `enum : int32_t`.

## 1. Devices

| model (internal) | device | MCU | core | targets here |
|---|---|---|---|---|
| T1B1 | Model One | STM32F205 | Cortex-M3 | `trezor/t1b1` |
| T2T1 | Model T | STM32F427 | Cortex-M4F | `trezor/t2t1`, `trezor/t2t1boot` |
| T2B1 | Safe 3 rev. A | STM32F427 | Cortex-M4F | `trezor/t2b1`, `trezor/t2b1boot` |
| T3B1 | Safe 3 rev. B | STM32U585 | Cortex-M33 | `trezor/t3b1`, `trezor/t3b1boot` |
| T3T1 | Safe 5 | STM32U585 | Cortex-M33 | `trezor/t3t1`, `trezor/t3t1boot` (bootloader) |
| T3W1 | Safe 7 | STM32U5G9 (+ nRF52832 for Bluetooth, Tropic01 secure element) | Cortex-M33 | `trezor/t3w1`, `trezor/t3w1boot` |

The Safe 3/5/7 also have a secure element (Optiga Trust M, Tropic01 on the Safe 7): its
firmware is not published and is out of scope.

## 2. Release channel

- **Firmware**: `https://data.trezor.io/firmware/<model>/releases.json` lists every release:
  `version`, `firmware_revision` (the source commit), `url` (relative to the data
  repository, `data/firmware/<model>/trezor-<model>-<version>.bin`, served at
  `https://data.trezor.io/firmware/<model>/...`), `fingerprint` (below), and the Bitcoin-only
  variant (`url_bitcoinonly`, `fingerprint_bitcoinonly`). It also gives `bootloader_version`
  (the bootloader the firmware embeds and installs) and `min_bootloader_version`. The same
  files are in the git repository <https://github.com/trezor/data> (git LFS).
- **Fingerprint**: trezorlib's `FirmwareImage.digest()`: the hash (the model's hash
  function, below) of the firmware header with its signature fields zeroed and its chunk
  hashes in place. It commits to the whole code through the chunk hashes. `fwimage.py`
  computes it and the pipeline checks it against `releases.json` (`trezor-core`).
- **Source**: tag `legacy/v<version>` (Model One) or `core/v<version>` (the others); the tag
  is an annotated tag object, its commit is the `firmware_revision`. One commit can carry
  releases of every model: core 2.13.1 for all five core models and legacy 1.14.3 are all
  `4289e23b`.
- **Bootloaders** (core models): `https://data.trezor.io/bootloader/<model>/bootloader-<model>-<version>.bin`
  (in the data repository under `bootloader/<model>/`), source tag `core/bl<version>`.
  Published versions on 2026-12-04: T2T1 2.0.1 to 2.1.16 (7 files), T3T1 2.1.16, T3W1 2.1.16;
  T2B1 and T3B1 have directories as well. No metadata names the source commit of a
  bootloader: the tag is the only link. The signed image is also committed in the firmware
  tree (`core/embed/models/<MODEL>/bootloaders/bootloader_<MODEL>.bin`) and embedded in the
  firmware image, which installs it: in core 2.13.1 for T3T1 the embedded copy is a raw
  deflate stream that decompresses to exactly `bootloader-t3t1-2.1.16.bin` (the pipeline
  checks this, `linkmap.py`). `releases.json` says T3W1 2.13.1 embeds bootloader 2.1.17,
  which is not in the data repository; the tree's `bootloader_T3W1.bin` is a `TRZQ`
  (post-quantum signed) image.
- The Model One bootloader is not published separately (it is in the factory image and in
  firmware that updates it).

## 3. Image formats

### Model One (`legacy/`)

The v2 header (`TRZF`, 1024 bytes, `legacy/firmware/header.S`) followed by the code at
`0x08010400`; firmware older than 1.12 adds a 256-byte `TRZR` header in front, which the
pipeline strips. Three signatures (`sig1..sig3` at `0x220`, key indices at `0x2E0`) are
zeroed to compare with a local build.

`docs/legacy/firmware-format.md` is stale on two points (checked at `legacy/v1.14.3`):

- offset 4 is documented as `hdrlen`; `header.S` stores the **reset handler's address**
  there (`.word reset_handler // reset handler, replace later with ... hdrlen`). The header
  is always 1024 bytes;
- the code hashes are documented over 128 KiB chunks ("first chunk 129792 B"); trezorlib
  (`_modeldata/T1B1.py`) and the bootloader use **64 KiB** chunks, the first shorter by the
  1024-byte header, the last non-empty one padded to 64 KiB with `0xff`. The document also
  calls `0x18..0x20` reserved, where `hw_model` and `hw_revision` are.

### Core models

`vendor header (TRZV) | firmware header (TRZF, 1024 bytes) | code`, as
`docs/core/misc/boot.md` describes. Vendor header lengths (`docs/common/reproducible-build.md`):
T2T1 4608, T2B1 and T3B1 512, T3T1 and T3W1 1024. The vendor header is SatoshiLabs' own,
signed by the boardloader keys, and identical in the build. The firmware header holds
16 chunk hashes and a 65-byte `sigmask` + signature at offset `0x3BF` (zeroed to compare).

Code hashes, from trezorlib `_modeldata/<MODEL>.py` `hash_params` (no padding on core):

| model | hash | chunk |
|---|---|---|
| T1B1 | SHA-256 | 64 KiB, `0xff` padded |
| T2T1, T2B1 | BLAKE2s | 128 KiB |
| T3B1, T3T1 | SHA-256 | 128 KiB |
| T3W1 | SHA-256 | 256 KiB |

The chunks are laid on the flash sector grid from the start of the vendor header: the first
chunk is shorter by both headers. `boot.md` says 128 KiB for every model, which is not true
of T3W1. All five core 2.13.1 images check out: every chunk hash matches and the computed
fingerprint is the one `releases.json` gives.

What the code holds (core 2.13.1), in flash order:

- **kernel**: a separately linked program (`core/embed/projects/kernel`, C only, plus Rust's
  `compiler_builtins`), embedded as a binary in the firmware at the start of the code. It
  runs privileged and does the drivers, storage, secrets, and the syscall interface.
  On T3W1 it embeds in turn the **secure monitor** (secmon, TrustZone secure world), a
  separately signed image committed in the tree (`models/T3W1/secmon/secmon.bin`).
- **coreapp**: the application, linked as `firmware.elf`: the MicroPython interpreter (C),
  trezor-crypto (C), the Rust library (UI, protobuf, translations, much of the logic), and
  the frozen MicroPython bytecode of `core/src` (`frozen_mpy.c`, a generated C file holding
  bytecode as data).
- **bootloader**: the signed bootloader image (deflated unless the model has `boot_ucb`).
- **nRF application** (T3W1): the Bluetooth chip's firmware, a Zephyr image for the nRF52832
  built from `nordic/` (`build-docker.sh --nrf`), not Arm Thumb for this MCU's purposes and
  out of scope here.

T2T1 and T2B1 (STM32F4): the firmware does not fit in the first flash area. xtask's
`elf_to_bin` pads `.flash` (kernel, coreapp code) to `0x08100000` and appends `.flash2`
(read-only data, frozen bytecode first), which the device holds at `FIRMWARE_P2_START`
(`0x08120000`, after the second storage area). The file is therefore not one contiguous
image: `fwimage.py transplant --segment` maps the file to the two flash areas (the
pipeline derives them from the model's `memory.ld`).

On T3W1 the firmware area holds, after the vendor header and the firmware header, the
secure monitor (`TSEC` header, trezorlib `firmware/secmon.py`: lengths, version, model,
sha256 of its code at 0x18, sigmask 0x1bf, signature 0x1c0) and then the kernel and coreapp.
The secmon runs in the secure world and is linked at the secure alias of the firmware area
(`FIRMWARE_START_S`, 0x0c05e000); the kernel and coreapp at the non-secure alias
(`memory_secmon.ld`'s `FIRMWARE_START`, 0x0805e000; `memory.ld` gives the secure one). The
pipeline takes the firmware's addresses from `memory_secmon.ld` when the model has one and
verifies the secmon as a third part (`fwimage.py trezor-secmon` checks it first). The image
also embeds the Bluetooth chip's application (`.nrf_app`, 174,021 bytes, nRF52, built from
another repository) and the bootloader (2.1.17, not deflated): both out of scope here.

Core bootloader images (`TRZB`) have the firmware header's layout without a vendor header,
signed by SatoshiLabs' bootloader keys (checked by the boardloader); the T3W1 bootloader
uses the newer `TRZQ` boot header (Merkle root over SLH-DSA + Ed25519 signatures,
trezorlib `BootableImage`, `core/embed/sec/image/inc/sec/boot_header.h`). `fwimage.py`
parses it: the authenticated part (`auth_size` bytes) and sha256 of the code make the
Merkle leaf, `sha256(0x00 || auth || sha256(code))`; the proof nodes after it give the
root (bootloader 2.1.16: no nodes, the root is the leaf), which two SLH-DSA (7856 bytes)
and two EC (64 bytes) signatures sign. The signatures are not checked here; `unsigned.bin`
has them zeroed. The local build signs with development keys, so the rebuild is compared
with the signatures zeroed on both sides.

## 4. Build

`build-docker.sh [--models M] [--targets T] [--skip-bitcoinonly] <tag>` at the repository
root, as `docs/common/reproducible-build.md` says. It builds an Alpine image with Nix
(`shell.nix`/`flake.nix`, pinned by `flake.lock`), checks out the tag inside, initialises
submodules, `uv sync --locked`, `cargo fetch`, and commits that container as the image
`<CONTAINER_NAME>-<tag>-x86_64` (`CONTAINER_NAME` defaults to `trezor-firmware-env.nix`;
concurrent builds of different tags must set different names, since the base image is
rebuilt under it). It then runs, per model, `uv run make clean vendor build_<target>...`
in that image and prints the fingerprints.

- **Legacy** (Model One): `legacy/script/cibuild`, a make build; gcc links, so the link is
  replayed with `-Wl,-Map` (`export_bundle.py`).
- **Core, from early 2026** (core 2.13.x): `make build_firmware` runs `xtask build firmware`
  (Rust, `core/embed/xtask` + `core/embed/xbuild`). Each component is a cargo package whose
  `build.rs` compiles its C sources (xbuild, through the `cc` crate's compiler,
  `arm-none-eabi-gcc` from the Nix store, found on `PATH`) into `lib<name>.a`; rustc then
  links everything with `arm-none-eabi-gcc` as linker (`.cargo/config.toml`), the C
  archives `+whole-archive`, with `-Wl,-Map` and `--gc-sections`. xtask writes
  `build/artifacts/<MODEL>/<name>.{elf,map,cc.json,bin}`. The link can't be replayed (rustc
  links from temporary files), so `export_bundle.py --map` takes the linked units from the
  map xtask wrote: an input is linked when it gives bytes to an output section. Archive
  members with the same name (`base58.o` of `trezor-crypto/` and `trezor-crypto/monero/`)
  are told apart by the sections the map took from them. The archiver is not called by
  name, so `ar` calls are not logged; members are matched to objects by name.
- The build fetches crates at build time (`cargo -Zbuild-std` for Rust's `core`), which the
  environment's init does not cache: the instrumented rebuild needs the network, as the
  vendor's does.
- **Core bootloader tags up to `core/bl2.1.16`** are still the SCons build (`SConscript.*`);
  gcc links, and the bootloader links a Rust static library for its UI. **From
  `core/bl2.1.18`** (October 2026) xtask builds the bootloader as it does the firmware
  (`build/artifacts/<MODEL>/bootloader.{elf,map,cc.json}`); the pipeline takes either.
- `--targets`: the default (`boardloader,bootloader,secmon,firmware`) **fails for T3T1** at
  `core/v2.13.1` (secmon is built for every model and doesn't compile without the secmon
  layout); the targets here build `--targets firmware` (the bootloader in the firmware is the
  committed binary, not the one built). `reproducible-build.md` also spells the option
  `--models=T3T1`, which the script doesn't parse (it wants `--models T3T1`).
- **TrustZone (`-mcmse`)**: the Cortex-M33 bootloaders, the T3T1 kernel and the T3W1 secmon
  are compiled with `-mcmse`, for which GCC predefines `__ARM_FEATURE_CMSE` as 3. The STM32U5
  headers choose on it the secure peripheral aliases (`FLASH` is `0x50022000`, not
  `0x40022000`; `FLASH_BASE` is `0x0c000000`) and compile the secure-only code
  (`HAL_FLASH_Unlock`'s `SECCR` unlock). Since cverif 0.1.8 (`-mcmse` is passed through; cverif
  predefines 1 on an ARMv8-M `--cpu`, 3 with `-mcmse`) this needs nothing of `verify.py`;
  from 2026-12-05 to 0.1.8 it passed `-D__ARM_FEATURE_CMSE=3`/`=1` itself. Before that, the
  T3T1 bootloader had 47 false mismatches on peripheral accesses and secure flash addresses.
- **`boot_command_t` is 64-bit**: `BOOT_COMMAND_POWER_OFF = 0x24EEE8828`
  (`sys/startup/inc/sys/bootargs.h`, every core tree here) has nine hex digits, so GCC makes
  the enumeration 8 bytes. It looks like a typo; no effect found (same header everywhere, and
  `.boot_args` is aligned to 8 after `.boot_command` anyway). cverif up to 0.1.5 read it as
  32-bit ([cverif#19](https://github.com/KarpelesLab/cverif/issues/19), fixed in 0.1.8).

## 5. Reproducibility

| image | result |
|---|---|
| T1B1 firmware 1.14.3 | reproduces (signatures zeroed), see `results/trezor/t1b1/1.14.3` |
| T3T1 firmware 2.13.1 | **reproduces**: the published image with its signature zeroed is byte-identical to `build-docker.sh --models T3T1 --targets firmware core/v2.13.1`; the build's fingerprint is the one `releases.json` gives |
| T3W1 bootloader 2.1.16 | **reproduces**: `build-docker.sh --models T3W1 --targets bootloader core/bl2.1.16`, with the `TRZQ` signatures zeroed (header's authenticated part and code identical); Merkle root `865cee7d…79b0d9` |
| T3T1 bootloader 2.1.16 | **reproduces**: `build-docker.sh --models T3T1 --targets bootloader core/bl2.1.16`, with the signature and the code hashes zeroed (the SCons build leaves the code hashes to the signing tool; the fingerprint it prints, which recomputes them, is the published header's) |
| T2T1 firmware 2.13.1 | **reproduces** (`--targets firmware`), fingerprint as in `releases.json` |
| T3W1 firmware 2.13.1 | **reproduces** (`--targets firmware`), fingerprint as in `releases.json`. The image embeds, after the vendor and firmware headers, the secure monitor (`TSEC` header, 227,328 bytes, version 1.0.16): it is byte-identical to the signed `core/embed/models/T3W1/secmon/secmon.bin` committed at the tag, and `make build_secmon` at the same tag gives it again with the sigmask and signature (0x1bf..0x200) zeroed; its header's code hash checks out |
| T2T1, T2B1, T3B1 bootloaders 2.1.16, 2.1.18, 2.1.18 | **reproduce** (signature and code hashes zeroed); 2.1.18 is xtask-built |
| T2B1, T3B1 firmware 2.13.1 | **reproduce** (`--targets firmware`), fingerprints as in `releases.json` |

The instrumented rebuild (same image, same commands, compiler calls logged) is
byte-identical to the official build in every run so far.

## 6. In scope, out of scope

cverif verifies C (and assembly) compiled for Arm Thumb. What the T3T1 2.13.1 image is made
of, from the link maps (`linkmap.py`, every byte of the image counted once):

| origin | code | read-only data | other | total | share |
|---|---:|---:|---:|---:|---:|
| C (kernel, drivers, HAL, trezor-crypto, MicroPython VM, ...) | 409,200 | 170,613 | 521 (`.data`) | 580,334 | 36.5% |
| Rust (`firmware` crate: UI, protobuf, ...) | 245,314 | 297,992 | 246 (`.data`) | 543,552 | 34.1% |
| MicroPython frozen bytecode (`frozen_mpy.c`, generated C data) | | 352,306 | | 352,306 | 22.1% |
| embedded bootloader (deflated) | | | 93,849 | 93,849 | 5.9% |
| linker fill | | | 10,038 | 10,038 | 0.6% |
| Rust `compiler_builtins`, newlib | 6,104 | 257 | | 6,361 | 0.4% |
| assembly (startup, vector tables) | 3,284 | | 1,060 (headers) | 4,344 | 0.3% |
| vendor header | | | 1,024 | 1,024 | 0.1% |
| **total** | | | | **1,591,808** | |

So about 412 KB of the 664 KB of code in the image is C or assembly that cverif can
verify; the C read-only data (tables, constants, the MicroPython qstr pool) is compared as
data where the source defines it. Out of scope:

- Rust code and data (34% of the image): cverif reads C;
- MicroPython bytecode (22%): it is data to the C interpreter, which is verified; what the
  bytecode does is not;
- the embedded bootloader: verified as its own target (`trezor/t3t1boot`), and identified
  in the firmware by hash;
- T3W1: the nRF52832 firmware (Zephyr, built from `nordic/`), the secure monitor (C; a
  separately signed image, a later target), the Tropic01 and Optiga secure elements;
- the boardloader (never published as an image: factory-written, write-protected);
- toolchain libraries (newlib, libgcc, Rust's `compiler_builtins`): no source in the tree.

## 7. Targets and status

| target | what | status |
|---|---|---|
| `trezor/t1b1` | Model One firmware 1.14.3 (legacy) | end to end (cverif 0.2.11, one run for all units, as with 0.2.10): reproduces; 985 functions proved, 73.3% of code bytes (76.0% of source statements; 0.2.9: 981, 73.0%; 0.1.10: 971, 71.6%, 71.3%); all 807 initialised-data objects match; 2 mismatches, both cverif false alarms (`secp256k1_ec_pubkey_parse`, [cverif#266](https://github.com/KarpelesLab/cverif/issues/266), is proved with 0.2.10): the stack guard the linker script places at the top of RAM taken to change in `oledRefresh` ([cverif#272](https://github.com/KarpelesLab/cverif/issues/272), after [#110](https://github.com/KarpelesLab/cverif/issues/110)) and `secp256k1_ec_pubkey_parse` ([#266](https://github.com/KarpelesLab/cverif/issues/266)); constant time (91 violations with 0.2.9; 125 with 0.1.10, 122 with 0.1.8, 88 with 0.1.5): the Cortex-M3 multiplies on secret limbs in trezor-crypto's bignum, Ed25519 and libsecp256k1 (low), AES tables in flash (low), the rest false alarms ([cverif#74](https://github.com/KarpelesLab/cverif/issues/74), [#112](https://github.com/KarpelesLab/cverif/issues/112)), declassified checks, fresh randomness or public data (`results/trezor/t1b1/1.14.3/`) |
| `trezor/t3t1boot` | Safe 5 bootloader 2.1.16 | end to end (cverif 0.2.11, as with 0.2.10): reproduces; 654 functions proved, 55.6% of code bytes (0.2.9: 653, 56.3%; 0.1.10: 606, 50.2%); no mismatch (with 0.1.5: 19, 18 of them cverif false alarms); no constant-time violation (`results/trezor/t3t1boot/2.1.16/`) |
| `trezor/t3t1` | Safe 5 firmware 2.13.1 (kernel + coreapp) | end to end (cverif 0.2.11, one run per part, 8 h each): reproduces; 2248 functions proved (85.8% of the C source's statements, 68.1% of code bytes; 0.1.10: 2140, 76.8%, 65.9%); all 7931 initialised-data objects match; 1 mismatch, `init_linker_sections` (the allocator-alignment false alarm, [#261](https://github.com/KarpelesLab/cverif/issues/261), is gone with 0.2.11; `secp256k1_ec_pubkey_parse`, [cverif#266](https://github.com/KarpelesLab/cverif/issues/266), is proved since 0.2.10); constant time (314 violations; 239 with 0.1.8): the `bn_cmov`/`bn_cnegate` assert branch (low, NIST P-256 signing nonces and keys; in the kernel's Optiga PIN stretching, reported by cverif since the one-run verification), the kernel hash-to-curve's `bn_legendre` early return on whether `gx1` is a square (low), AES key expansion's S-box lookups (low), the rest false alarms ([#74](https://github.com/KarpelesLab/cverif/issues/74), [#112](https://github.com/KarpelesLab/cverif/issues/112), [#114](https://github.com/KarpelesLab/cverif/issues/114)), declassified checks or public data; `init_linker_sections`' self-defeating canary in the kernel (latent) (`results/trezor/t3t1/2.13.1/`) |
| `trezor/t2t1` | Model T firmware 2.13.1 | end to end (cverif 0.2.11, 8 h per flag group): reproduces, fingerprint as published; 2143 functions proved (85.1% of the C source's statements, 48.0% of code bytes; 0.1.8: 2003, 77.5%, 43.0%); 1 mismatch, `init_linker_sections` (the allocator-alignment false alarm, [#261](https://github.com/KarpelesLab/cverif/issues/261), is gone with 0.2.11; `secp256k1_ec_pubkey_parse`, [cverif#266](https://github.com/KarpelesLab/cverif/issues/266), is proved since 0.2.10); constant time: the `bn_cmov`/`bn_cnegate` assert branch on NIST P-256 nonces and keys (low; fixed upstream after 2.13.1), no multiply reports (single-cycle on the Cortex-M4); flash data cache off, so AES table lookups are uniform; the rest false alarms or public data; `init_linker_sections`' self-defeating canary in the kernel (latent) (`results/trezor/t2t1/2.13.1/`) |
| `trezor/t2b1` | Safe 3 rev. A firmware 2.13.1 (kernel + coreapp, STM32F4) | end to end (cverif 0.2.11, 8 h per flag group): reproduces, fingerprint as in `releases.json`; embedded bootloader 2.1.18; 2036 functions proved (84.2% of the C source's statements, 51.5% of code bytes; 0.1.8: 1912, 77.5%, 46.7%); 1 mismatch, `init_linker_sections` (the allocator-alignment false alarm, [#261](https://github.com/KarpelesLab/cverif/issues/261), is gone with 0.2.11; `secp256k1_ec_pubkey_parse`, [cverif#266](https://github.com/KarpelesLab/cverif/issues/266), is proved since 0.2.10); constant time: the `bn_cmov`/`bn_cnegate` assert branch (low; P-256 nonces and keys, and in the kernel Optiga PIN stretching; fixed upstream after 2.13.1), no multiply reports (single-cycle on the Cortex-M4); flash data cache off, so AES lookups are uniform; the rest false alarms or public data; `init_linker_sections`' self-defeating canary in the kernel (latent) (`results/trezor/t2b1/2.13.1/`) |
| `trezor/t3b1` | Safe 3 rev. B firmware 2.13.1 (kernel + coreapp, STM32U5) | end to end (cverif 0.2.11, one run per part, 8 h each): reproduces, fingerprint as in `releases.json`; embedded bootloader 2.1.18; 2015 functions proved (84.7% of the C source's statements, 73.9% of code bytes; 0.1.10: 1910, 77.3%, 71.9%); all 7798 initialised-data objects match; 1 mismatch, `init_linker_sections` (the allocator-alignment false alarm, [#261](https://github.com/KarpelesLab/cverif/issues/261), is gone with 0.2.11; `secp256k1_ec_pubkey_parse`, [cverif#266](https://github.com/KarpelesLab/cverif/issues/266), is proved since 0.2.10); constant time (312 violations; 239 with 0.1.8): the `bn_cmov`/`bn_cnegate` assert branch (low; NIST P-256 signing nonces and keys, and in the kernel's Optiga PIN stretching), the kernel hash-to-curve's `bn_legendre` early return (low), AES key expansion through the ICACHE (low), the rest false alarms ([#74](https://github.com/KarpelesLab/cverif/issues/74), [#112](https://github.com/KarpelesLab/cverif/issues/112), [#114](https://github.com/KarpelesLab/cverif/issues/114)), declassified checks or public data; `init_linker_sections`' self-defeating canary in the kernel (latent) (`results/trezor/t3b1/2.13.1/`) |
| `trezor/t2t1boot`, `trezor/t2b1boot`, `trezor/t3b1boot` | Model T, Safe 3 rev. A/B bootloaders (2.1.16, 2.1.18, 2.1.18) | end to end (cverif 0.2.11, one run for all units, as with 0.2.10): reproduce; 588/554/610 functions proved (52.6%/59.8%/62.0% of code bytes; 0.2.9: 588/554/609; 0.1.10: 545/506/557, 49.3%/54.6%/54.6%; 0.1.8: 519/501/553); no mismatch (with 0.1.5: 18/11/11, every one a cverif false alarm: `__weak` HAL callbacks, the 64-bit `boot_command_t`, `__atomic`, identical-code folding, Rust memory thunks); `run_image_upload` is verified on the Safe 3 ([cverif#97](https://github.com/KarpelesLab/cverif/issues/97) fixed), and `compute_pubkey` (its VLA allocation, [#127](https://github.com/KarpelesLab/cverif/issues/127)) and `bootargs_set` ([#128](https://github.com/KarpelesLab/cverif/issues/128)), unsupported with 0.1.10, are read now (proved, or `BOUNDED` on the Safe 3); some proofs of 0.1.8 are lost to the per-function time limit in the one run; no constant-time violation; 2.1.18 is the first xtask-built bootloader (`results/trezor/t2t1boot/2.1.16/`, `results/trezor/t2b1boot/2.1.18/`, `results/trezor/t3b1boot/2.1.18/`) |
| `trezor/t3w1boot` | Safe 7 bootloader 2.1.16 (`TRZQ`) | end to end (cverif 0.2.11, one run for all units, as with 0.2.10): reproduces; 994 functions proved, 55.6% of code bytes (0.2.9: 983, 55.8%; 0.1.10: 933, 49.5%; 0.1.8: 876, 44.6%); no unit skipped; no mismatch (0.1.10: 1, a cverif false alarm, no longer reported): `npm1300_i2c_callback`'s `1024.0 / ntc_adc - 1` computed in single precision as `-fsingle-precision-constant` asks, which cverif ignores ([cverif#126](https://github.com/KarpelesLab/cverif/issues/126)); 0.1.8's `fb_queue_take` (an out-of-range index, undefined behaviour) is proved; with 0.1.5: 35, also cverif false alarms and the battery model's fused multiply-adds (C allows contraction); no constant-time violation; the one data difference is `sigmask`, set by the signing tool (`results/trezor/t3w1boot/2.1.16/`) |
| `trezor/t3w1` | Safe 7 firmware 2.13.1 (secmon + kernel + coreapp) | end to end (cverif 0.2.11, one run per part, 8 h each): reproduces, fingerprint as in `releases.json`; the embedded secmon 1.0.16 is the committed binary and reproduces from the same tag; 2972 functions proved, 83.1% of source statements (50.8% of code bytes; 0.2.10: the same; 0.1.10: 2846, 77.5%, 49.6%); all 8271 initialised-data objects match; 2 mismatches: `init_linker_sections` in the kernel and the secure monitor (a real difference of low severity: it clears the stack guard its own canary is checked against; latent); 0.2.10's cverif false alarm `shamir_interpolate` ([#261](https://github.com/KarpelesLab/cverif/issues/261)) is bounded with 0.2.11 (`secp256k1_ec_pubkey_parse`, [cverif#266](https://github.com/KarpelesLab/cverif/issues/266), is proved with 0.2.10); the Tropic01 driver's PIN functions, unsupported with 0.1.8 (statement expressions), are read: `tropic_pin_set`/`_set_kek_masks` proved equivalent, `tropic_pin_stretch`/`_unmask_kek` bounded; constant time (419 violations with 0.2.9; 456 with 0.1.10, 269 with 0.1.8): the `bn_cmov`/`bn_cnegate` assert branch (P-256 nonces and keys; Optiga PIN stretching in the secmon), the secmon hash-to-curve's `bn_legendre` early return, GHASH branching on H (now reported by cverif), AES key expansion (all low), the rest false alarms ([#74](https://github.com/KarpelesLab/cverif/issues/74), [#112](https://github.com/KarpelesLab/cverif/issues/112), [#114](https://github.com/KarpelesLab/cverif/issues/114), a register a call leaves undefined taken as an argument), declassified checks or public data (`results/trezor/t3w1/2.13.1/`) |

With cverif 0.1.1, what cverif proved on core was bounded by its own limits, not by the code
(issues since fixed in cverif 0.1.2 and 0.1.3): CMSIS's `cmsis_compiler.h` makes every unit including
the STM32 HAL unreadable (the kernel, drivers, most of the bootloader), `enum : int32_t` and
`__FILE_NAME__` take out more of `embed/`, the `-fstack-protector-all` canary check and
calls to `memcpy`/`memset` (which are Rust `compiler_builtins` thunks in these images) are
reported as mismatches. None of the mismatches triaged so far is a difference between
the published code and its source.

### Constant-time observations

- **Asserts in the constant-time bignum helpers.** trezor-crypto's `bn_cmov` and `bn_cnegate`
  start with `assert((int)(cond == 1) | (int)(cond == 0))` (bitwise `|`, "to ensure
  constant-time"). Built without `NDEBUG`, GCC compiles it to `cmp #1; beq; cbz`: a branch on
  the secret condition, about one cycle. Core builds don't define `NDEBUG` (core's
  `rtl/inc/assert.h` then calls `__assert_impl`): in the Safe 7 firmware 2.13.1 the
  application's `bn_cmov` and `bn_cnegate` (called by `point_multiply`, once per window, with
  the scalar's digit signs) and the secure monitor's `bn_cmov` have the branch (with
  `bn_legendre`'s early return on the same Optiga path, `results/trezor/t3w1/2.13.1`); so do the
  Safe 5 and Safe 3 rev. B firmware 2.13.1's (application `bn_cmov`, `bn_cnegate`; kernel
  `bn_cmov`, with `bn_legendre`'s early return, `results/trezor/t3b1/2.13.1`). Traced in
  the Safe 5 application: every ECDSA signature on a curve other than secp256k1 goes
  `tc_ecdsa_sign_digest` → `scalar_multiply(nonce)` → `point_multiply` → `bn_cnegate` per
  window, and public-key derivation and ECDH (`tc_ecdh_multiply`) do the same with the private
  key; the NIST P-256 users are WebAuthn/FIDO2, SignIdentity, GetECDHSessionKey and Evolu.
  secp256k1 signing and ECDH go through libsecp256k1-zkp and are not affected. In the kernel,
  `bn_cmov` is reached from `hash_to_curve_optiga` in the Optiga PIN stretching (reported by
  cverif 0.1.10, which checks the kernel in one run), on a value derived from the stretched PIN,
  which depends on the SAES hardware key and, after the first iteration, on the Optiga's outputs
  (`results/trezor/t3t1/2.13.1`, `ct-assert-branch`). On the same path `bn_legendre` returns
  early when `gx1` is a square, skipping a `bn_is_zero` call: the same bit, a few tens of cycles,
  unchanged upstream (`ct-sswu-legendre`, low). Trezor One defines `NDEBUG`: no branch. Classified low
  severity. **Fixed upstream** in `7829d7c7` (2026-11-16, "hardening against potential
  side-channel leakage"): `assert(cond <= 1)`, one test on `cond` that only an invalid value
  fails, so 0 and 1 take the same path; its message confirms that core's asserts are compiled
  into production firmware. The fix is after `core/v2.13.1`, the latest core release. The same code in the OneKey Pro bootloader: `results/onekey/pro-bootloader/2.8.4`.
  To check a build: disassemble `bn_cmov` and look for a call to `__assert_impl` or
  `__assert_func`.
- **Cortex-M3 multiplies (Trezor One).** `UMULL`/`UMLAL`/`SMULL` finish early on operands below
  2^16 (TRM instruction timings), and secret limbs reach them in trezor-crypto's bignum
  (`bn_fast_mod`, `bn_multiply_reduce_step`), Ed25519/curve25519 (`curve25519_mul`, the
  `ge25519_*` point operations, `mul256_modm`, `barrett_reduce256_modm`; reported since cverif
  0.1.8) and libsecp256k1 (`secp256k1_scalar_mul`, the constant-time inverse
  `secp256k1_modinv32`, and its assembly field multiply, `field_10x26_arm.s`, which cverif
  proves equivalent to the file but does not check for constant time, 0.1.10 included). A cycle or two, on
  roughly 2^-10 to 2^-16 of limbs; low severity (`results/trezor/t1b1/1.14.3`, `ct-umull`,
  `ct-field-asm`).
- **AES tables in flash (Trezor One).** Gladman AES's round tables are in flash and indexed by
  secret bytes, and `setup()` enables the STM32F2's flash data cache (`FLASH_ACR_DCEN`), so a
  lookup takes 0 or 3 wait states depending on the line: low severity, used by
  `CipherKeyValue` (`ct-aes-flash-tables`). KeepKey has the same (`results/keepkey/`).
- **GHASH branches on H (Safe 7).** trezor-crypto's AES-GCM is built without tables
  (`NO_TABLES`), and `gf_mul` branches on each bit of its second operand, the GHASH key H
  (`gf_mul_hh`, `aesgcm.c:152`). Only the Safe 7 links it: the secure monitor's Tropic01
  channel and the application's `AesGcm` (Trezor Host Protocol). Low severity; reported by
  cverif 0.1.10 in the secure monitor (`results/trezor/t3w1/2.13.1`, `gcm-ghash-branches`).
- **`init_linker_sections` and the stack guard (all core 2.13.1 kernels, the Safe 7
  secmon).** Built with `-fstack-protector-all`, the function saves `__stack_chk_guard`, clears
  `.bss` (which holds the guard), and checks its canary against the cleared guard: it calls
  `__stack_chk_fail` unless the guard was already 0 at reset. Latent (the boot chain leaves
  RAM cleared); the bootloaders' copy has no canary (`init-linker-canary`).

## 8. Open questions

- The T3W1 bootloader 2.1.17 (`releases.json` for core 2.13.1) is not in the data
  repository, which has only 2.1.16; the `bootloader_T3W1.bin` committed at `core/v2.13.1`
  (and embedded in the firmware) is a `TRZQ` image of version 2.1.17 (tag `core/bl2.1.17`),
  so the bootloader Safe 7 users run since 2.13.1 has no standalone published image.
- T3W1's secure monitor: answered for 2.13.1 (§5): the committed signed `secmon.bin` is
  the one `make build_secmon` builds at `core/v2.13.1`, signature aside. The tree carries
  no record of which commit it was built from, though: the link is the rebuild.
- The bootloader tags carry no vendor metadata linking them to the published image; the
  link here is the reproducible build itself.
- Boardloaders: not published.
