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

cverif 0.1.10, one run per part (kernel, application) over all its units with
`--compile-commands` (0.1.8 ran 14 flag groups), 3 hours each: 2140 functions proved (2178 with
0.1.8, 2088 with 0.1.5), 76.8% of the C source's statements and branches (77.8%), 65.9% of the
counted code bytes (65.6%). 7930 initialised-data objects compared (7806), none differs.
Fewer functions are proved mostly because callees in other units are now checked for their
callers' secrets: 72 functions proved with 0.1.8 are constant-time violations now.

No unit is skipped: `i2c_bus.c` and `trustzone.c` are read now
([cverif#72](https://github.com/KarpelesLab/cverif/issues/72), fixed).

Not verified: 18 `UNSUPPORTED` (28 with 0.1.8): naked functions and inline assembly,
`mp_execute_bytecode`'s computed gotos, `init_linker_sections` (see below),
`gfx_color16_gradient_a4`, and two new ones, `mod_trezorcrypto_ed25519_cosi_combine_publickeys`
(its VLA allocation "may write an unaligned value to the stack pointer") and
`mod_trezorcrypto_bech32_decode` (a return through a stack word cverif lets hold
`&mp_type_tuple`). The system-timer functions on a `volatile uint64_t`
([cverif#73](https://github.com/KarpelesLab/cverif/issues/73)), the MicroPython float functions
([#86](https://github.com/KarpelesLab/cverif/issues/86)) and `time_gmtime1970`
([#89](https://github.com/KarpelesLab/cverif/issues/89)) are verified. 14 `INCONCLUSIVE` (16),
212 `BOUNDED` (207).

## Mismatches (7): none a real difference

| count | functions | verdict | confidence |
|---:|---|---|---|
| 5 | `gc_init`, `timeq_make_new`, `mp_obj_list_append`, `list_subscr`, `secp256k1_memzero_explicit` | cverif false alarm: a `memset` through a pointer taken to overwrite `__stack_chk_guard` ([cverif#110](https://github.com/KarpelesLab/cverif/issues/110)) | high |
| 1 | `mod_trezorcrypto_ed25519_cosi_combine_signatures` | cverif false alarm: the `"Assert"` literal located at the kernel's copy, inside the kernel image the application embeds ([cverif#116](https://github.com/KarpelesLab/cverif/issues/116), filed) | medium |
| 1 | `mp_cstack_check` | unspecified behaviour: stack depth from a local's address | high |

**`__stack_chk_guard` (5).** Each function fills memory through a pointer (the GC's allocation
table, a new object's items, `mp_seq_clear` of a list's spare items, libsecp256k1's wipe); the
counterexample places the target just below the guard (0x30000200), so the fill reaches it and
the binary's canary check calls `__stack_chk_fail`. Such a fill overruns its object; 0.1.8's
stack-protector assumption excluded it, 0.1.9 no longer applies it to library fills. As on
Trezor One and KeepKey.

**`mod_trezorcrypto_ed25519_cosi_combine_signatures` (1).** The path reaches a failed MicroPython
`assert` (`qstr.c:194-198`), `__assert_impl`'s `__fatal_error("Assert", ...)` and the `svc` of
`system_exit_fatal_ex`. The binary passes its own `"Assert"` (`0xc0f7bf2`); cverif's source side
took `0xc075ee1`, the same bytes in the kernel image the application links as a blob
(`libfirmware.a(kernel.o)`). Reproduced on the firmware, not reduced to a small example.

**`mp_cstack_check` (1)**: `mp_stack_usage` subtracts a local's address from the stack top, which
depends on the frame layout; MicroPython relies on it on purpose.

0.1.8's other mismatches are gone: the emergency exception buffer wrapping round to `NULL`
(`mp_obj_new_exception_msg`, `mod_trezorcrypto_Sha3_512_update`/`_make_new`, #85), the `memset`
pairing next to VLAs (`shamir_interpolate`, #87) and `copysignf` (`mp_obj_float_divmod`, #86)
are fixed in cverif; `fb_queue_take` is no longer reported; `mod_trezorcrypto_bech32_decode` is
`UNSUPPORTED`. With 0.1.5 there were 29.

## Constant time (marks from `ct/`)

314 violations (239 with 0.1.8, 176 with 0.1.5), 138 functions proved constant time (84). With
one run per part, a callee in another unit is checked for its caller's secrets (0.1.8's
`ct-cross-group` is gone), and every violation of a function is listed (a long function's list
may still be cut short, [cverif#111](https://github.com/KarpelesLab/cverif/issues/111)).

| verdict | what | severity |
|---|---|---|
| **timing leak** | `bn_cmov`/`bn_cnegate`: the production `assert` is a branch on the secret condition; NIST P-256 nonces and keys (application) and, **now reported by cverif in the kernel**, the Optiga PIN stretching's hash to curve. Fixed upstream after 2.13.1 (`7829d7c7`) | low |
| **timing leak** | kernel hash to curve: `bn_legendre` returns early when `gx1` is a square, skipping a `bn_is_zero` call: the same bit as the assert, with a larger difference; on a value that depends on the SAES hardware key and the Optiga. Unchanged upstream | low |
| **timing leak** | AES key expansion (`aes_encrypt_key128`, `aes_encrypt_key256`, `aes_decrypt_key256`): S-box loads indexed by key bytes, tables in flash behind the ICACHE | low |
| timing leak (none expected) | `point_multiply`'s table of multiples indexed by the scalar's digit, in uncached SRAM | info |
| cverif false alarm | a pointer into secret memory taken as secret: `memzero` and its callers, the PIN's address, libsecp256k1's `&ctx->illegal_callback` ([cverif#74](https://github.com/KarpelesLab/cverif/issues/74), effect 1) | info |
| cverif false alarm | all memory behind a pointer taken as secret: SHA-2/Keccak lengths, libsecp256k1's context flags; in the kernel the storage, flash, Optiga (frames, AES-CCM channel), SAES HAL, ChaCha20-Poly1305 and DRBG code checked for the PIN (#74, effect 2) | info |
| cverif false alarm | a secret stored into one global makes every global secret: the kernel's MPU, system tick, timer, flash HAL, I2C, task and storage UI state ([cverif#114](https://github.com/KarpelesLab/cverif/issues/114)) | info |
| cverif false alarm | `umull`/`smull` on the Cortex-M33, single-cycle; the assembly field multiply, straight-line | info |
| cverif false alarm | a `NULL` GCC passes in a register the key check left at 0 (`secp256k1_xonly_pubkey_from_pubkey`, `secp256k1_keypair_xonly_pub`, [cverif#112](https://github.com/KarpelesLab/cverif/issues/112)); indirect calls | info |
| declassified by design / spec too broad | key and nonce validity, the Optiga's PIN verdict and the wipe-code comparison, libsecp256k1's declassified values, random delays and the RNG's repeated-output test, the ChaCha20 counter, AES's round count | info |

Gone with 0.1.10: `ct-cross-group` (one run per part), `ct-byte-helpers` (header statics are
checked for their callers' secrets, [cverif#78](https://github.com/KarpelesLab/cverif/issues/78),
fixed) and `ct-abs-call` (newlib's `abs` in `ge25519_scalarmult`,
[#88](https://github.com/KarpelesLab/cverif/issues/88), fixed). Each class and its functions:
[findings.json](findings.json).

## `init_linker_sections`

Not verified by cverif (`_data_section_start` not located, 0.1.10 included); from the
disassembly: built with `-fstack-protector-all`, the kernel's `init_linker_sections` saves
`__stack_chk_guard` (in `.bss`), clears `.bss`, then compares its saved copy with the now-zero
guard. The kernel boots only because the guard is 0 at entry; latent (`init-linker-canary`,
low).
