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
  assembly, fill and headers. Rust and the bytecode's meaning are out of cverif's scope.

## Coverage

cverif 0.1.8, 14 flag groups (kernel 5, coreapp 9), 3 hours each: 2178 functions proved
(2088 with 0.1.5), 77.8% of the C source's statements and branches (72.4%), 65.6% of the
counted code bytes (31.4%; 0.1.8 also proves the constants placed among the code). 7806
initialised-data objects compared, none differs (with 0.1.5, 711 and one report: `entry_table`,
the interpreter's `&&label` table, which 0.1.8 checks only to point into `mp_execute_bytecode`).

Only two units are not read: `i2c_bus.c` and `trustzone.c` (`&PERIPH->REG` in a static
initializer, [cverif#72](https://github.com/KarpelesLab/cverif/issues/72)). The units skipped
with 0.1.5 are read now, among them the kernel's Optiga driver (`optiga.c`,
`optiga_metadata.c`) and libsecp256k1's assembly field multiply (`field_10x26_arm.s`, proved
equivalent to the file).

Not verified: 28 `UNSUPPORTED` (naked functions and inline assembly; six system-timer
functions on a `volatile uint64_t`, [cverif#73](https://github.com/KarpelesLab/cverif/issues/73);
`mp_execute_bytecode`'s computed gotos; four MicroPython float functions using GCC's
floating-point built-ins, [cverif#86](https://github.com/KarpelesLab/cverif/issues/86);
`time_gmtime1970`, whose array is used in its own initializer,
[cverif#89](https://github.com/KarpelesLab/cverif/issues/89); `init_linker_sections`, see
below), 16 `INCONCLUSIVE` (`USBD_StdDevReq`: internal error,
[cverif#71](https://github.com/KarpelesLab/cverif/issues/71)), 207 `BOUNDED`.

## Mismatches (8): none a real difference

| count | functions | verdict | confidence |
|---:|---|---|---|
| 4 | `mp_obj_new_exception_msg`, `mod_trezorcrypto_Sha3_512_update`, `_Sha3_512_make_new`, `_bech32_decode` | cverif false alarm: emergency buffer pointer + 36 wrapping round to `NULL` ([cverif#85](https://github.com/KarpelesLab/cverif/issues/85)) | high |
| 1 | `shamir_interpolate` | cverif false alarm: `memset` calls paired wrong next to VLAs ([cverif#87](https://github.com/KarpelesLab/cverif/issues/87)) | high |
| 1 | `mp_obj_float_divmod` | cverif false alarm: `copysignf` expanded inline ([cverif#86](https://github.com/KarpelesLab/cverif/issues/86)) | high |
| 1 | `fb_queue_take` | unspecified behaviour: `rix == FRAME_BUFFER_COUNT` | high |
| 1 | `mp_cstack_check` | unspecified behaviour: stack depth from a local's address | high |

**Emergency exception buffer (4).** Out of heap, `mp_obj_new_exception_msg`
(`py/objexcept.c:406-415`) puts the string object at
`MP_STATE_VM(mp_emergency_exception_buf) + 36` and then tests it against `NULL`. The
counterexample sets the buffer pointer to `0xffffffdc`, so cverif's source wraps round to
`NULL` and creates the exception without argument; GCC, for which pointer arithmetic stays in
its object, dropped the test and calls `strlen`. The three `mod_trezorcrypto_*` functions
raise through `mp_raise_msg`, which inlines that path (the pending exception at `0x3001db28`
differs). Reproduced in nine lines.

**`shamir_interpolate` (1).** `uint32_t x[8] = {0}`, then the VLAs `xs`/`ys`, each cleared by
an explicit `memset`. GCC clears `x` with a `memset` call (`r7 + 28`, in the frame), then each
VLA twice (`-ftrivial-auto-var-init=zero` and the source's `memset`); cverif pairs the
binary's first call with the source's `memset(xs, ...)`. Reproduced in ten lines.

**`mp_obj_float_divmod` (1).** MicroPython is built with GCC's built-ins; `copysignf(0, y)`
(`objfloat.c:210`, `:221`) is a sign test and `vselge.f32`, with no call.

**`fb_queue_take` (1)** as in the bootloader: `queue->entries[queue->rix]` with `rix == 2`, past
the 2-entry array. **`mp_cstack_check` (1)**: `mp_stack_usage` subtracts a local's address
from the stack top, which depends on the frame layout; MicroPython relies on it on purpose.

With cverif 0.1.5 there were 29; 24 of them, all cverif false alarms, are gone with 0.1.8: the 64-bit
`boot_command_t` (`bootargs_set`, `reboot_and_upgrade`, `reboot_and_wipe`,
[cverif#19](https://github.com/KarpelesLab/cverif/issues/19)); `parse_boardloader_capabilities`'
tail call after freeing the frame ([#48](https://github.com/KarpelesLab/cverif/issues/48));
`boot_image_replace` and `mnemonic_to_seed`'s `= {0}` `memset`s
([#23](https://github.com/KarpelesLab/cverif/issues/23)); `__assert_impl` calling the folded
`system_exit_fatal` (kernel and application, [#24](https://github.com/KarpelesLab/cverif/issues/24)); the 11 Rust
`memcpy`/`memset`/`memmove`/`__aeabi_mem*` wrappers ([#34](https://github.com/KarpelesLab/cverif/issues/34);
now `BOUNDED`); four ed25519-donna functions with `ALIGN(16)` locals
([#33](https://github.com/KarpelesLab/cverif/issues/33)); and
`mod_trezorcrypto_monero_bignum256modm_make_new`, a wrapping emergency buffer
([#34](https://github.com/KarpelesLab/cverif/issues/34)). Three of the eight were `BOUNDED`
with 0.1.5: `mp_obj_new_exception_msg`, `mod_trezorcrypto_Sha3_512_make_new`,
`mod_trezorcrypto_bech32_decode`.

## Constant time (marks from `ct/`)

239 violations (176 with 0.1.5), 84 functions proved constant time.

| verdict | what | severity |
|---|---|---|
| **timing leak** | `bn_cmov`/`bn_cnegate`: the production `assert` is a branch on the secret condition; NIST P-256 nonces and keys (application), the Optiga PIN stretching (kernel, found by disassembly: `hash_to_curve.c` is in another flag group). Fixed upstream after 2.13.1 (`7829d7c7`) | low |
| **timing leak** | AES key expansion (`aes_encrypt_key128`, and now `aes_encrypt_key256`, `aes_decrypt_key256`): S-box loads indexed by key bytes, tables in flash behind the ICACHE | low |
| timing leak (none expected) | `point_multiply`'s table of multiples indexed by the scalar's digit, in uncached SRAM | info |
| cverif false alarm | a pointer into secret memory taken as secret: `memzero` and its callers, libsecp256k1's `ctx` ([cverif#74](https://github.com/KarpelesLab/cverif/issues/74), effect 1) | info |
| cverif false alarm | all memory behind a pointer taken as secret: SHA-2/Keccak lengths, and in the kernel the storage and Optiga stack checked for the PIN (offsets, keys, frame lengths, sequence numbers, metadata, time counters) (#74, effect 2) | info |
| cverif false alarm | callees in another flag group not checked for the caller's secrets (`systick_ms`, `memzero`, `hmac_sha256`, HAL calls) | info |
| cverif false alarm | `umull`/`smull` on the Cortex-M33, single-cycle; the assembly field multiply, straight-line | info |
| cverif false alarm | header statics (`U8TO32_LE`, libsecp256k1's `util.h`, [cverif#78](https://github.com/KarpelesLab/cverif/issues/78)); newlib's `abs` in `ge25519_scalarmult` ([cverif#88](https://github.com/KarpelesLab/cverif/issues/88)); indirect calls | info |
| declassified by design / spec too broad | key and nonce validity, libsecp256k1's declassified values, random delays, the ChaCha20 counter, AES's round count | info |

Each class and its functions: [findings.json](findings.json). With 0.1.5 the `memzero` reports
were newlib's `explicit_bzero` ([cverif#29](https://github.com/KarpelesLab/cverif/issues/29),
fixed) and the public-data reports [cverif#28](https://github.com/KarpelesLab/cverif/issues/28)
(fixed; #74 is its remainder).

## `init_linker_sections`

Not verified by cverif (`_data_section_start` not located); from the disassembly: built with
`-fstack-protector-all`, the kernel's `init_linker_sections` saves `__stack_chk_guard` (in
`.bss`), clears `.bss`, then compares its saved copy with the now-zero guard. The kernel boots
only because the guard is 0 at entry; latent (`init-linker-canary`, low).
