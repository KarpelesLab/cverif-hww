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

50.2% of the code bytes are proved (606 functions, cverif 0.1.10; 567 and 45.0% with 0.1.8,
517 and 41.7% with 0.1.5, 114 and 9.3% with 0.1.1), 78.4% of the C source's statements and
branches. Since 0.1.10 all 166 units are verified in one cverif run, each with its own command
line (`--compile-commands`), and no unit is skipped (`trustzone.c` and `i2c_bus.c` are read since
0.1.9's fix of `&PERIPH->REG` initializers, [cverif#72](https://github.com/KarpelesLab/cverif/issues/72);
the system-timer functions on a `volatile uint64_t`, [cverif#73](https://github.com/KarpelesLab/cverif/issues/73),
are proved). Units are read as the secure code they are compiled as (`-mcmse`, so
`__ARM_FEATURE_CMSE` is 3). The Rust UI (35% of the image) is out of scope. The assembly sources
(`vectortable.S`, `header.S`) are verified since 2026-12-08.

## Mismatches: none

None with cverif 0.1.10. `fb_queue_take`, the one left with 0.1.8 (a counterexample with
`rix == FRAME_BUFFER_COUNT`, reading past `entries[]`, which C leaves undefined), is proved.
With 0.1.5 there were 19 (18 cverif false alarms: the HAL's `__weak` USB callbacks, the Rust
memory wrappers, the 64-bit `boot_command_t`), with 0.1.4 20 more.

**`boot_command_t`.** `BOOT_COMMAND_POWER_OFF = 0x24EEE8828` has nine hex digits, so GCC
makes the enumeration 64-bit: `g_boot_command` is 8 bytes. cverif reads it as GCC does since
0.1.6. The constant looks like a typo (every other command is 32-bit) and is in every Trezor
core tree verified here; no effect found (every producer and consumer is C built with the same
header, and the linker scripts align `.boot_args` to 8 after `.boot_command`).

## Other results

- 12 `UNSUPPORTED`: naked functions and inline assembly (`call_with_new_stack`, the fault
  handlers, `scheduler_pendsv`'s `MSR control`, `systask_exit_fault`'s `MRS control_ns`),
  `init_linker_sections` (`_data_section_start` not located), `gfx_color16_gradient_a4`
  (its static `cache` not located).
- 65 `BOUNDED`, 6 `INCONCLUSIVE`: limits, not differences.
- Constant time (marks from `ct/`): no violation. The bootloader handles no long-term secret.
  `ECRYPT_keysetup` and `sha256_Transform` are proved constant time; `sha512_Transform` is
  inconclusive; `memzero` rests on newlib's `explicit_bzero` (no source).
