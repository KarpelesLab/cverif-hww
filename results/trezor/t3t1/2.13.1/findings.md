# Findings: Trezor Safe 5 firmware 2.13.1

## What was established

- The image is `https://data.trezor.io/firmware/t3t1/trezor-t3t1-2.13.1.bin`. Its header's 16
  SHA-256 chunk hashes match the code and its fingerprint `0d242f4e…2f71c` is the one
  `releases.json` gives. The tag `core/v2.13.1` is the commit `releases.json` names
  (`4289e23b`).
- **The build reproduces**: `build-docker.sh --models T3T1 --skip-bitcoinonly --targets firmware
  core/v2.13.1` gives the published image byte for byte once the 65-byte signature is zeroed.
  (`build-docker.sh`'s default target list fails for T3T1: it includes `secmon`.)
- The image is two programs: the **kernel** (C, linked as `kernel.elf`, embedded as a binary at
  the start of the code, 162 KB) and the **coreapp** (`firmware.elf`: MicroPython, trezor-crypto,
  the Rust library, frozen bytecode), plus the signed bootloader 2.1.16 (deflated; it
  decompresses to exactly the published `bootloader-t3t1-2.1.16.bin`, verified separately as
  `trezor/t3t1boot`).
- By origin (link maps, every byte counted once): C 36.5% (409 KB of code), Rust 34% (245 KB
  of code), frozen MicroPython bytecode 22%, the embedded bootloader 6%, the rest toolchain,
  assembly, fill and headers.

## What this run covers: the kernel only

The cverif runs of this release were stopped before the coreapp's flag groups (MicroPython,
trezor-crypto's coreapp copy, `embed/upymod`) finished; the coreapp's MicroPython group alone
had run for over two hours. **The figures in the README are the kernel's** (5 flag groups,
151 units): 15 functions proved, 4.5% of the counted code bytes. The coreapp (groups 5 to 11)
is left for a later run (`HWW_CACHE` keeps per-function results, so it resumes).

In the kernel, 116 of the 151 units are skipped by cverif before any proof: 79 for the `@`
in a skipped branch of CMSIS's `cmsis_compiler.h` (a cverif issue fixed in 0.1.2: every unit including the
STM32 HAL), 37 for `typedef enum : int32_t` in `rtl/error_handling.h` (a cverif issue fixed in 0.1.2). What remains
is mostly trezor-crypto (AES, ChaCha20-Poly1305, SHA-2, BLAKE2s, Ed25519, bignum, ECDSA).

## Mismatches (124): all triaged as cverif false alarms

| count | class | verdict | confidence |
|---:|---|---|---|
| 65 | `binary calls __stack_chk_fail, which the source does not call` | false alarm: the `-fstack-protector-all` canary check (a cverif issue fixed in 0.1.2) | high |
| 49 | `binary calls _RNv…compiler_builtins3mem6memcpy/memset…` | false alarm: calls through Rust `compiler_builtins`' `memcpy`/`memset` thunks (a cverif issue fixed in 0.1.2) | high |
| 7 | `binary calls bzero where the source is calling explicit_bzero` | false alarm: newlib's `explicit_bzero` falls into `bzero` (a cverif issue fixed in 0.1.2) | high |
| 2 | `memcpy`, `memset` themselves: memory at return differs at `0xffffffff` | false alarm: Rust thunks against cverif's library model, destination overlapping the thunk's own stack frame | medium-high |
| 1 | `poly1305_update`: memory at return differs, with the context at `0xffffffc4` | false alarm: the counterexample's context object wraps around the end of the address space | medium |

**Stack protector (65).** Every kernel unit is built with `-fstack-protector-all`. A function's
epilogue loads `__stack_chk_guard`, compares it with the copy saved in its frame, and calls
`__stack_chk_fail` if they differ (disassembly of `flash_area_get_size`, `memzero`). cverif
does not model the canary: after any call, it lets `__stack_chk_guard` take another value
(`--dump flash_area_get_size` shows the path `__stack_chk_guard ^ __stack_chk_guard{after call
#1} != 0`), and the call to `__stack_chk_fail` then has no counterpart in the source.

**Thunks (56).** In this image `memcpy` and `memset` are the weak wrappers of Rust's
`compiler_builtins` (`push {r7,lr}; mov r7,sp; pop {r7,lr}; b.w _RNv…mem6memset`), not
newlib's. Calls the source makes (`memcpy`, `memzero` → `explicit_bzero` → `bzero` →
`memset`) and the `memset` GCC emits for zero-initialised aggregates (`blake2s_param P[1] =
{0}` in `blake2s_Init`) reach them; cverif names a call by the end of the chain of tail calls.

**`memcpy`/`memset` (2).** Rust code without C source, compared with cverif's library model;
the counterexample's destination `0xffffffff` overlaps the bytes the thunk's `push` writes.

**`poly1305_update` (1).** The counterexample places the Poly1305 context at `0xffffffc4`, so
the 4-byte field at offset 20 and the buffer after it run past `0xffffffff` and wrap to
address 0 (the counterexample's `mem[0x0]…`). No C object can wrap around the address space.
Not re-examined with `--dump` (the proof attempt takes 20 minutes); medium confidence.

## Constant time (marks from `ct/`)

61 marks apply to the image (the kernel and the coreapp each link trezor-crypto). In the
kernel run: 3 violations, 3 bounded, 4 not established.

| function | violation | verdict | confidence |
|---|---|---|---|
| `aes_encrypt_key128` | the address of a 1-byte load depends on the key (`ldrb sl, [r0, r3]` at `+0x32`: an S-box lookup indexed by a key byte, in the key expansion) | **timing leak** in cverif's model: Gladman's AES is table based. On this MCU the tables are in flash; whether a flash data read's timing depends on its address (prefetch, the instruction cache is for code) is a hardware question this repository does not settle | high (that the access is secret-indexed) |
| `aes_encrypt` | a branch depends on the secret context | spec too broad: the branch reads `cx->inf.b[0]` (offset 240), the key length, which is public; the spec marks the whole key schedule `cx`. The S-box lookups that follow would be reported next, like the key expansion's | high |
| `consteq` | the argument of the call to `__stack_chk_fail` depends on secrets | false alarm: that call happens only if the stack canary was overwritten, and passes whatever `r0` holds; it is not a timing difference (a cverif issue fixed in 0.1.2) | high |

`sha256_Transform`, `sha512_Transform` and `rfc7539_init` are constant time on the paths
explored before the time limit. The storage marks (`mcu_pin_stretch`, `is_not_wipe_code`,
`secequal` and the new `derive_kek_unlock`; `derive_kek_set` is inlined) are in units skipped for the
CMSIS issue, so not established.
