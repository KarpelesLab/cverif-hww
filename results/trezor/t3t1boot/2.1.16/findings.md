# Findings: Trezor Safe 5 bootloader 2.1.16

## What was established

- The image is `https://data.trezor.io/bootloader/t3t1/bootloader-t3t1-2.1.16.bin`
  (sha256 `9e276650…6c3fb8`): the same bytes as `core/embed/models/T3T1/bootloaders/bootloader_T3T1.bin`
  in `trezor-firmware` at `core/v2.13.1`, and as the bootloader embedded (raw deflate) in the
  published T3T1 firmware 2.13.1, which installs it.
- Its header (`TRZB`) commits to the code: the one non-empty SHA-256 chunk hash matches.
  Fingerprint `33cf3e14…2d0551`.
- No vendor metadata names the source commit of a bootloader release; the source is the tag
  `core/bl2.1.16` (commit `764df17a`).
- **The build reproduces**: `build-docker.sh --models T3T1 --targets bootloader core/bl2.1.16`
  gives the published image once the signature (`sigmask`, signature) and the code hashes are
  zeroed. The local build leaves the code hashes to the signing tool; the fingerprint
  `build-docker.sh` prints (which recomputes them) equals the published header's.
- About 63% of the image is C (75.5 KB of code), 35% Rust (the bootloader UI: 28 KB of code,
  17.5 KB of data), the rest toolchain and headers (see the README's composition table).

## Coverage

9.3% of the code bytes and 27% of the source's statements and branches are proved (114
functions, cverif 0.1.1). The main limit is cverif issue 6 (`docs/cverif-issues.md`): 90 of the 166
units include CMSIS's `cmsis_compiler.h`, whose `__CSMC__` branch contains `@`, and are
skipped: the STM32 HAL, the drivers, the flash and MPU code. Two more are skipped for a VLA
bound in a cast (`rtl/scm_revision.h`). The Rust UI (35% of the image) is out of scope.

## Mismatches (102): all triaged as cverif false alarms

| count | class | verdict | confidence |
|---:|---|---|---|
| 92 | `binary calls _ZN17compiler_builtins3mem6{memcpy,memset,strlen}…` where the source calls `memcpy`, `memset`, `strlen` or `explicit_bzero`, or a `memset` the compiler emits for `T x[1] = {0}` | false alarm, cverif issue 11 | high |
| 5 | `binary calls backlight_get where the source is calling display_get_backlight` (also `mpu_reconfig`/`mpu_restore`, `flash_write_quadword`/`flash_write_block`) | false alarm, cverif issue 11 | high |
| 4 | `__aeabi_memcpy`, `__aeabi_memcpy4`, `__aeabi_memclr`, `__aeabi_memclr4`: memory at return differs at `0xffffffff` | false alarm (Rust code compared with cverif's library model) | medium-high |
| 1 | `erase_areas`: `binary calls flash_sector_size where the source is calling mpu_get_mode` | false alarm: the compiler specialised a static function for its callers (cverif issue 12) | high |

**Calls through thunks (97).** In this image `memcpy`, `memset` and `strlen` are not newlib's:
they are the weak symbols of Rust's `compiler_builtins`, 12-byte wrappers
(`push {r7,lr}; mov r7,sp; pop {r7,lr}; b.w _ZN17compiler_builtins3mem6memcpy17h…E`), which
take the place of newlib's. newlib's `explicit_bzero` falls through into `bzero`, which
branches to `memset`. Likewise `display_get_backlight` is the single instruction
`b.w backlight_get` (its source is `return backlight_get();`), `mpu_restore` is
`b.w mpu_reconfig`, `flash_write_block` is `b.w flash_write_quadword`. In every case the
binary calls the very symbol the source names, with the source's arguments (checked in the
disassembly of `system_exit_fatal`, `display_fade`, `erase_areas`); cverif names the call by
the end of the chain of tail calls, then compares names. That the C code's memory functions
are Rust code is itself worth knowing: they are outside what cverif verifies.

**`__aeabi_mem*` (4).** These are `compiler_builtins`' (Rust) thunks; the image has no C
source for them and cverif compares them with its own library model. The counterexample puts
the destination at `0xffffffff` with the stack pointer such that the thunk's
`push {r7, lr}` writes the same byte: an object overlapping the callee's own new stack frame,
which no C caller can produce.

**`erase_areas` (1).** `static secbool erase_areas(areas, area_count, cb)` starts with
`for (i = 0; i < area_count; i++) total += flash_area_get_size(areas[i].area);`. Its two
callers (`sys/flash/flash_utils.c:82`, `:102`) pass `ARRAY_LENGTH(areas)` of non-empty
constant arrays, so GCC compiled the loop as a do-while: the binary calls
`flash_area_get_size` once even for `area_count < 1`, the case of cverif's counterexample
(`--dump erase_areas`). The function is correct for every argument it can receive; cverif
verifies a static function for any input.

## Other results

- 5 `UNSUPPORTED`: `chacha_drbg_init`, `_generate`, `_reseed` (`__FILE_NAME__`, cverif
  issue 10), `drbg_random8` (`ldaexb` at `0xc01bc88`, not decoded), and
  `gfx_color16_gradient_a4` (a static cache it could not locate).
- 32 `BOUNDED`, 5 `INCONCLUSIVE`: limits, not differences.
- Constant time (marks from `ct/`): the bootloader handles no long-term secret; of the marked functions present, `ECRYPT_keysetup` (ChaCha key setup of its random generator) is proved constant time, `sha256_Transform` and `sha512_Transform` are constant time on the paths explored (time limit), `memzero` not established. No violation.
- No stack-protector mismatch here: the bootloader is built with `-fstack-protector-strong`
  (not `-all`); `__stack_chk_fail` itself is proved.
