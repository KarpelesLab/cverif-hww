# OneKey: Classic 1S (and Classic, Mini), forks of Trezor's legacy firmware

OneKey's button devices run a fork of the Trezor One ("legacy") firmware: C, built with
`arm-none-eabi-gcc` for a Cortex-M4 (GigaDevice GD32F470 on the Classic 1S, soft float),
with OneKey's own chains, UI and a secure element (SE, "THD89") that holds the seed.

Target: `onekey/classic1s` ([targets/onekey/classic1s.sh](../../targets/onekey/classic1s.sh),
shared steps in [targets/onekey/common.sh](../../targets/onekey/common.sh)).

## Release channel

- Source and releases: <https://github.com/OneKeyHQ/firmware-classic1s>. Each version has a
  GitHub release `vX.Y.Z` (and `vX.Y.Z-btc` for the bitcoin-only variant) with three assets:
  - `classic1s.X.Y.Z-Stable-<commit7>.signed.bin`: the MCU firmware, what we verify;
  - `thd89_app_PROD_<date>_<sever>_<commit>_0x10.enc.signed.bin`: the SE firmware,
    encrypted (header magic `TF89`);
  - `classic1s.X.Y.Z-Stable-<commit7>_thd89_....signed.bin`: the two concatenated.
- The file name holds the short source commit; the release's `target_commitish` holds the
  full one. `t_source` checks that the tag resolves to both.
- OneKey publishes no hashes or fingerprints for its firmware: the release notes don't have
  any, and the `fingerprint` fields of the app's update channel
  (<https://data.onekey.so/config.json>, key `classic1s`) are empty. What we record instead
  is GitHub's own sha256 digest of the asset (checked against the download) and the release
  metadata (author, dates, commit).
- The OneKey app installs the **combined** file from `web.onekey-asset.com`.
  `t_fetch` downloads it too and checks that it is byte-for-byte the GitHub MCU image
  followed by the GitHub SE blob (true for 3.21.0), so the image verified here is the one
  the app installs.

## Image format

`legacy/firmware/header.S`, `image_header` in `legacy/fw_signatures.h`, signing tool
`legacy/bootloader/firmware_sign.py`. Parsed by `fwimage.py onekey-legacy`.

| offset | field |
|---|---|
| 0x000 | `TRZF` |
| 0x004 | reset handler (Trezor's `hdrlen` slot, as in T1); the header is always 1024 bytes |
| 0x00C | code length |
| 0x010 | Trezor version, always 2.99.99; 0x014 fix version (same) |
| 0x018 | hardware model (`C2B2`), 0x01C revision |
| 0x020 | 16 chunk hashes (SHA-256) |
| 0x220 | sig1..sig4 (64 bytes each) |
| 0x320 | sigindex1..4 |
| 0x3B3 | purpose (0 general, 1 bitcoin-only) |
| 0x3B7 | minimum SE version |
| 0x3BB | OneKey version (major, minor, patch) |
| 0x3BF | Trezor's sigmask/sig slot, unused (zero) |

Differences from Trezor One: no 256-byte legacy `TRZR` header; four signatures (4 of 7
keys, Trezor's v3 "SignMessage" scheme: double SHA-256 of
`"\x18Bitcoin Signed Message:\n\x20" || SHA-256(header with sig1..4 and sigindex1..4 zeroed)`);
**256 KiB** hash chunks instead of 64 KiB (the first covers the first 255 KiB of code,
since the header shares it; the last is padded with 0xff). Zeroing 0x220..0x323 gives
what a local build produces. Signatures are not checked cryptographically (see the
methodology).

Flash: header at 0x08010000 (`FLASH_FWHEADER_START`), code at 0x08010400; linker script
`legacy/gd32_hard/memory_app_1.8.0_gd32.ld`.

## Build

`build-docker.sh` is Trezor's older script (Alpine 3.15 + Nix 2.4 image, `poetry`; the
toolchain comes from pinned nixpkgs tarballs in `shell.nix`: `gcc-arm-embedded` 12.2.Rel1);
`docs/common/reproducible-build.md` is Trezor's document, not adapted to OneKey (it talks
about Trezor's tags and the T1 legacy header). The script clones the checkout inside the
container to `/tmp/trezor-firmware`, updates submodules **from the network** (so the build
depends on GitHub serving the pinned submodule commits), runs `poetry install` (network,
from `poetry.lock`) and `legacy/script/cibuild`.

**The published build script does not work as is** for the legacy firmware (3.21.0):

- the script it generates for the container ends with
  `cp bootloader/*.bin build/bootloader/bootloader.bin` and the same for
  `intermediate_fw/*.bin`; both globs match two files, so `cp` fails *after* the firmware
  is built, and since the container is `--rm` and built in `/tmp`, the firmware is lost;
- it runs `docker run -it`; with a pseudo-terminal (`script(1)`), `poetry install` stopped
  without an error message in our run (without `-it` it works). Not investigated further.

So `t_build` runs `build-docker.sh --skip-core --skip-legacy vX.Y.Z` unmodified (with
`CONTAINER_NAME=onekey-classic1s-env.nix`), which only builds the Docker image, then runs
the generated legacy script line for line in that image, without `-it` and without the two
failing `cp` lines (they copy the bootloader and intermediate firmware, not verified here).
Inside the container, nix-shell prints an evaluation error for `<nixpkgs>` (the image's
unpinned channel needs a newer Nix); it is only used to find `bash`, and is harmless.

The script leaves no snapshot of the built tree, so the instrumented rebuild repeats the
same steps in the same image with the compiler wrappers, and must give the same
`firmware.bin` (it does).

**Reproducibility: yes, for 3.21.0.** The published image with sig1..sig4 and their
indices zeroed is byte-identical to the local build (sha256 in the result). The signing
tool's own "fingerprint" of the build (`firmware_sign.py`, SHA-256 of the header with
signatures zeroed) equals that of the published image,
`32d6f50f999f40ff2bdd7a07b8e6202760877c2bb60058f0cea7922bc25ef68f`. Note the ELF's
`.header` section has no chunk hashes (`firmware_sign.py` writes them into the `.bin`
after linking): the transplant reports those 192 bytes as differing, as expected.

## Out of scope

- The SE firmware (`thd89_*.enc.signed.bin`): encrypted, for another processor. Only its
  presence and hash in the combined file are recorded.
- The bitcoin-only variant (`-btc` releases): same pipeline with `BITCOIN_ONLY=1`, not run.
- The bootloader (not published as a separate release asset for the Classic 1S) and the
  Bluetooth (nRF) firmware.
- Signature validity: not checked.

## Results

Per release in [results/onekey/classic1s/](../../results/onekey/classic1s/); vendor-wide
findings in [results/onekey/findings.json](../../results/onekey/findings.json).

3.21.0 with cverif 0.2.11 (2027-01-02, one run, 16-hour deadline, finished in 8.2 hours; the same as 0.2.10, which took 10.6 hours, with one more function proved): 2015
functions proved, 90.1% of code bytes, 75.7% of source statements and branches (0.2.5: 1978,
86.0%, 62.5%); 3 mismatches, all cverif false alarms, none reduced (`_toStringCompactInt`, a
`strlen` of a 200-byte buffer taken to exceed it; `decode_output`, the output pointer placed over
the function's own local; `fil_parser_getItem`, reported in the full run only); `formatProtocol`
(#238) is no longer reported. Constant time: 60 violations (11 with 0.2.5), as cverif now checks
far more of the crypto, all under the existing findings (no new leak). The earlier runs:

3.21.0 (cverif 0.1.10, one run for all units with each unit's own flags; before: 0.1.8 with 5
flag groups, first verified with 0.1.5): fetched, tag checked, **build reproduces**, header
hashes check, transplant covers every published byte. 270 translation units linked; one,
**`config.c`, is skipped by cverif 0.1.9/0.1.10** (`aligned(1)` on a typedef, used only in
`offsetof`: [cverif#113](https://github.com/KarpelesLab/cverif/issues/113)), so its 70 functions,
proved with 0.1.8, are not verified this time. 1870 functions proved (1963 with 0.1.8, 1814
with 0.1.5), 85.8% of the code bytes (84.8%), 62.1% of the source statements and branches
(60.5%).

- **1 mismatch (5 with 0.1.8, 39 with 0.1.5), not a real difference**: `babylon_derive_context_hash`,
  a counterexample overlapping objects no caller can ([cverif#34](https://github.com/KarpelesLab/cverif/issues/34)).
  0.1.8's other four are gone: `webusb_control_vendor_request` (a store before a `memcpy`,
  [cverif#77](https://github.com/KarpelesLab/cverif/issues/77)) and `bitstring_write_bit` are proved,
  `secp256k1_ec_pubkey_parse` ([cverif#83](https://github.com/KarpelesLab/cverif/issues/83)) is bounded,
  `secp256k1_gej_double_var` is inconclusive (not reported from its callers).
  `hard_fault_handler_impl`/`mem_manage_handler_impl` were reported from the weak definitions
  of `setup.c` until our merge matched the link map's directory-less `fault_entry.o` with its
  source (2026-12-08); with one run that question no longer arises.
- **Initialised data**: all 1956 objects match (0.1.5 misread an initialiser over a struct
  with an anonymous union in 11 `*_set_menu_items` tables, and reported `__stack_chk_guard`).
- **Constant time (108 violations; 95 with 0.1.8, 98 with 0.1.5)**: no timing leak established.
  Every violation of a claim is now listed and libsecp256k1, the RNG and the SE driver are
  checked with their callers, so more functions are reported, each triaged. cverif is told
  the core (`--cpu cortex-m4`), so the Cortex-M4's single-cycle `UMULL`/`UMLAL` are not
  reported; libsecp256k1's field assembly, which cverif doesn't check for constant time, is
  such multiplies only. The secure-element channel's MAC comparison
  `thd89_v2_constant_time_equal` is constant time (branch-free loop; the reports are its
  pointer argument); the other channel reports are frame lengths, status words, padding
  and the established flag that cross the I2C bus anyway, or the PIN length the protocol
  sends; the RNG's repeated-output test and rejection sampling act on fresh randomness only.
  Most of the rest are cverif false alarms: pointers into secret memory taken as secret
  values and whole objects taken as secret ([cverif#74](https://github.com/KarpelesLab/cverif/issues/74), fixed after 0.1.10), and
  a secret stored into one global making every global secret, so the UI-language lookup
  `gettextX` is reported ([cverif#114](https://github.com/KarpelesLab/cverif/issues/114), filed).
  Secret-indexed loads remain (`pmult[digit]` in `point_multiply`, in SRAM: no cache, fixed
  timing; Gladman AES's key schedules on the channel's MAC and encryption keys, tables in
  flash): the GD32F4xx flash controller has no cache to enable (only a wait-state setting),
  but whether flash reads beyond its zero-wait area have address-dependent latency is not
  established here (info). `bn_cmov`/`bn_cnegate` have no assert branch (`NDEBUG` is defined).

## OneKey Classic and Mini (repository OneKeyHQ/firmware)

The older devices are built from <https://github.com/OneKeyHQ/firmware>, tags
`classic/vX.Y.Z` and `mini/vX.Y.Z`, released on that repository's GitHub releases page
(e.g. `classic.3.12.0-Stable-0205-05bae9f.signed.bin`). Same `build-docker.sh` (honours
`CONTAINER_NAME`), same legacy tree. One difference matters for reproducibility: there
`legacy/firmware/Makefile` puts the **build date** in the firmware name,
`NAME=classic.$(VERSION)-Stable-$(shell date +%m%d)-$(COMMIT)`, and compiles that name in
(`-DBUILD_ID='"$(NAME)"'`). A rebuild on another day therefore differs in that string; the
date (`0205`) is in the published file name, so a rebuild would have to fake the date
(e.g. `libfaketime`) or the comparison must allow for that string. The Classic 1S tree
dropped the date (`# FIRMWARE_BUILD_DATE=...` is commented out). Not run here; adding them
means a target per device with `ONEKEY_GH=OneKeyHQ/firmware`, `ONEKEY_TAG=classic/v%s`, a
date-aware asset pattern, and checking their memory layout and header format against
their tree.

## Open questions

- Signatures: the four signatures (4 of 7 keys, `pubkey_v3` in `legacy/fw_signatures.c`)
  are not checked cryptographically.
- The bootloader is not published as a release asset, but the firmware **carries one**:
  `legacy/firmware/bootloader.dat` (64 KiB, a prebuilt binary committed to the tree) is
  compiled in as `bl_data` and installed by `bl_check.c` when the device's bootloader is
  an older known one (`bl_check.txt`). For 3.21.0 it is bootloader 2.1.3 (double SHA-256
  `1374f712...af8e`, the last line of `bl_check.txt`). Whether the tree's `legacy/bootloader`
  sources build to that blob is not checked yet (the vendor build compiles a bootloader
  but its output is discarded); that would make it a separate target.
- `poetry install` stopping under `docker run -it`: not diagnosed.
- The bitcoin-only variant (`-btc` releases) and the Classic/Mini (OneKeyHQ/firmware)
  are not run.
- The SE firmware is encrypted: nothing about it can be checked from the release.
