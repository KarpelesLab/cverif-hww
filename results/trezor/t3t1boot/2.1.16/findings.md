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

45.0% of the code bytes are proved (567 functions, cverif 0.1.8; 517 and 41.7% with 0.1.5,
114 and 9.3% with 0.1.1), 71.6% of the C source's statements and branches. Units are read as
the secure code they are compiled as (`-mcmse`, so `__ARM_FEATURE_CMSE` is 3: the secure
peripheral aliases, `FLASH_BASE` `0x0c000000`). The Rust UI (35% of the image) is out of
scope. The assembly sources (`vectortable.S`, `header.S`) are verified since 2026-12-08:
before, the bundle's preprocessed copies kept GCC's `-g3` macro definitions and cverif
skipped them; `reset_handler` and `default_handler` are now proved.

## Mismatches (1): needing undefined behaviour

| count | class | verdict | confidence |
|---:|---|---|---|
| 1 | `fb_queue_take`: `rix == FRAME_BUFFER_COUNT` | unspecified behaviour | high |

With cverif 0.1.5 there were 18 more, all cverif false alarms, gone with 0.1.8: 10 `HAL_PCD_*`
USB callbacks compared with the HAL's empty `__weak` definitions
([cverif#18](https://github.com/KarpelesLab/cverif/issues/18)); 6 `memcpy`/`memset`/`__aeabi_mem*`
wrappers that tail-jump to Rust's `compiler_builtins`, with a destination overlapping the
wrapper's own frame ([cverif#34](https://github.com/KarpelesLab/cverif/issues/34); now
`BOUNDED`); and `bootargs_init`/`bootargs_set`, the 64-bit `boot_command_t`
([cverif#19](https://github.com/KarpelesLab/cverif/issues/19)). With 0.1.4 there were 20 more
again (canary aliasing, fixed in 0.1.5).

**`boot_command_t`.** `BOOT_COMMAND_POWER_OFF = 0x24EEE8828` has nine hex digits, so GCC
makes the enumeration 64-bit: `g_boot_command` is 8 bytes. cverif reads it as GCC does since
0.1.6, and both functions are proved. The constant looks like a typo (every other command is
32-bit) and is in every Trezor core tree verified here. It has no effect found: every producer
and consumer of the command is C built with the same header, and the linker scripts align
`.boot_args` to 8 after `.boot_command`.

**`fb_queue_take` (1).** The counterexample's queue has `rix == 2` with
`FRAME_BUFFER_COUNT == 2`: `queue->entries[queue->rix]` is past the array and lands on `rix`
itself. `rix` is only set by `(rix + 1) % FRAME_BUFFER_COUNT` or reset to 0.

## Other results

- 18 `UNSUPPORTED`: naked functions and inline assembly (`call_with_new_stack`, the fault
  handlers, `scheduler_pendsv`, `MRS control_ns`), six system-timer functions with a
  `volatile uint64_t` ([cverif#73](https://github.com/KarpelesLab/cverif/issues/73)), and
  `init_linker_sections` (`_data_section_start` not located).
- Two units skipped: `trustzone.c` and `i2c_bus.c`, whose initializers take `&FLASH->PRIVBB1R1`
  and `&RCC->APB1RSTR1` ([cverif#72](https://github.com/KarpelesLab/cverif/issues/72)).
- 74 `BOUNDED`, 5 `INCONCLUSIVE`: limits, not differences; `USBD_StdDevReq` is an internal
  error of cverif 0.1.8 ([cverif#71](https://github.com/KarpelesLab/cverif/issues/71)).
- Constant time (marks from `ct/`): the bootloader handles no long-term secret.
  `ECRYPT_keysetup`, `memzero` and `sha256_Transform` are proved constant time;
  `sha512_Transform` on the paths explored. The 0.1.5 violation (`memzero` calling newlib's
  `explicit_bzero`, [cverif#29](https://github.com/KarpelesLab/cverif/issues/29)) is gone.
