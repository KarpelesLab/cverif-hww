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

37.9% of the code bytes and 62.8% of the source's statements and branches are proved (491
functions, cverif 0.1.4; with 0.1.1 it was 9.3% and 114). The CMSIS units cverif used to
reject (issue 6) are read now, and units are read as the secure code they are compiled as
(`-mcmse`, so `__ARM_FEATURE_CMSE` is 3: the secure peripheral aliases, `FLASH_BASE`
`0x0c000000`). The Rust UI (35% of the image) is out of scope.

## Mismatches (39): 38 cverif false alarms, 1 needing undefined behaviour

| count | class | verdict | confidence |
|---:|---|---|---|
| 20 | ``binary executes `mrs ipsr` ``: the counterexample points an argument at `__stack_chk_guard` | false alarm, cverif issue 23 | high |
| 10 | `HAL_PCD_*` USB callbacks compared with the HAL's empty `__weak` definitions | false alarm, cverif issue 24 | high |
| 6 | `memcpy`, `memset`, `__aeabi_memcpy{,4}`, `__aeabi_memclr{,4}`: memory at return differs at `0xffffffff` | false alarm (Rust code compared with cverif's library model) | medium-high |
| 2 | `bootargs_init`, `bootargs_set`: the upper word of `g_boot_command` | false alarm, cverif issue 25 (a 64-bit enumeration) | high |
| 1 | `fb_queue_take`: `rix == FRAME_BUFFER_COUNT` | unspecified behaviour | high |

**Canary (20).** In each counterexample a pointer argument (a `pb_istream_t *`, a result
buffer) is `&__stack_chk_guard`. The source's store through it (`stream->errmsg = ...`)
overwrites the canary, the binary's epilogue check fails, and `__stack_chk_fail` runs
(`error_shutdown`, then `systask_exit_fatal`, whose first instruction is `mrs ipsr`). No
caller can pass the address of an object the compiler introduces.

**Weak callbacks (10).** `stm32u5xx_hal_pcd.c` defines `HAL_PCD_SetupStageCallback` and nine
others `__weak` and empty; `embed/io/usb/stm32/usbd_conf.c` defines them for real. The link
map keeps `usbd_conf.o`'s and discards the HAL's (`.text.HAL_PCD_SetupStageCallback 0x0 0x2
...hal_pcd.o`); cverif compares the binary with the weak definition.

**Memory functions (6).** `memcpy`, `memset` and the `__aeabi_mem*` helpers are 12-byte weak
C-ABI wrappers that tail-jump to Rust's `compiler_builtins`
(`push {r7,lr}; mov r7,sp; pop {r7,lr}; b.w _ZN17compiler_builtins3mem6memset…`), with no C
source. The counterexample puts the destination at `0xffffffff` with the stack pointer such
that the wrapper's `push` writes the same byte: an object overlapping the callee's own new
frame, which no C caller can produce.

**`boot_command_t` (2).** `BOOT_COMMAND_POWER_OFF = 0x24EEE8828` has nine hex digits, so GCC
makes the enumeration 64-bit: `g_boot_command` is 8 bytes, `bootargs_init` copies it with
`ldrd`/`strd`, `bootargs_set` takes the command in `r0:r1`. cverif reads the type as 32-bit.
The constant looks like a typo (every other command is 32-bit) and is in every Trezor core
tree verified here. It has no effect found: every producer and consumer of the command is C
built with the same header, and the linker scripts align `.boot_args` to 8 after
`.boot_command`, so the RAM layout is the one a 32-bit enumeration gives.

**`fb_queue_take` (1).** The counterexample's queue has `rix == 2` with
`FRAME_BUFFER_COUNT == 2`: `queue->entries[queue->rix]` is past the array and lands on `rix`
itself. `rix` is only set by `(rix + 1) % FRAME_BUFFER_COUNT` or reset to 0.

## Other results

- 24 `UNSUPPORTED`: naked functions and inline assembly (`call_with_new_stack`, the fault
  handlers, `scheduler_pendsv`), `LDAEXB` and `MSR MSPLIM` not decoded (`drbg_random8`,
  `rdi_handler`, `USBD_StdDevReq`, `reset_handler`; issue 26), `AND R0, R0, #~7`
  (`ensure_thread_mode`; issue 27), statics it could not locate (`uwTick`, a `cache`).
- 79 `BOUNDED`, 4 `INCONCLUSIVE`: limits, not differences.
- Constant time (marks from `ct/`): the bootloader handles no long-term secret.
  `ECRYPT_keysetup` is proved constant time; `sha256_Transform` and `sha512_Transform` are on
  the paths explored. The one violation, `memzero` calling `explicit_bzero` on secret memory,
  is a library call cverif has no constant-time knowledge of: newlib's `explicit_bzero` falls
  into `bzero`, then `memset`, whose branches depend on alignment and length only.
