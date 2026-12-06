# trezor/t2b1 2.13.1

Verified on 2026-12-06 with cverif 0.1.5.

## Result

| | |
|---|---|
| functions | 1829 proved, 235 bounded, 25 mismatch, 17 inconclusive, 34 unsupported |
| code bytes proved | 255772 of 613796 (41.7%) |
| source statements and branches proved | 25809 of 35670 (72.4%) |
| initialised data | 652 objects compared, 1 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 24 cverif-false-alarm, 1 unspecified-behaviour.

- `parse_boardloader_capabilities` at 0x804561c: call #3 to mpu_restore: local parse_boardloader_capabilities.#3@1 lies below the stack pointer (**cverif-false-alarm**, tailcall-escaped-local)
- `boot_image_replace` at 0x8045b54: binary calls memset where the source is calling memzero (**cverif-false-alarm**, memory-builtin-calls)
- `rdi_handler` at 0x80490b4: binary returns without calling wait (**cverif-false-alarm**, rdi-inlined-wait)
- `__assert_impl` at 0x805308c: argument 1 of call #1 to strlen: source gives 0x40000, binary gives 0x805d407 for r0=0x40000 (**cverif-false-alarm**, icf-fatal-error)
- `memcpy` at 0x805ca76: memory at return: 1-byte value stored at r0: source gives 0x68, binary gives 0x0 for r0=0xffffffff r1=0x42281048 r2=0x1 mem[0x42281048]=0x68 mem[0xffffffff]=0x00 (**cverif-false-alarm**, rust-mem-thunks)
- `memset` at 0x805ca82: memory at return: 1-byte value stored at r0: source gives 0x4, binary gives 0x0 for r0=0xffffffff r1=0x4 r2=0x1 mem[0xffffffff]=0x00 (**cverif-false-alarm**, rust-mem-thunks)
- `__assert_impl` at 0x8088904: argument 1 of call #1 to strlen: source gives 0x40000, binary gives 0x8181272 for r0=0x40000 (**cverif-false-alarm**, icf-fatal-error)
- `mnemonic_to_seed` at 0x808cb10: argument 2 of call #3 to memcpy: source gives 0xe43ffe6, binary gives 0x8189593 for r0=0x807ffffe r1=0xe43ffe6 r2=0x7ffffffe r3=0x80000000 ret1:strnlen=0x2 (**cverif-false-alarm**, memory-builtin-calls)
- `ed25519_sign_ext_keccak` at 0x80948a8: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 1025)[31:4]) + 160): source gives 0x2, binary gives 0x0 for r0=0x95899f6e r2=0x3600000a r3=0xc0a00000 stk0=0x7fdfff77 mem[0x7ffffd20]=0x02 mem[0x7ffffd21]=0x00 mem[0x7ffffd22]=0x00 mem[0x7ffffd23]=0x00 (**cverif-false-alarm**, realigned-locals)
- `ed25519_cosi_commit` at 0x8094b98: memory at call #1 to random_buffer: 4-byte value stored at (16*zext32((SP0 - 273)[31:4])): source gives 0x1, binary gives 0x0 for r0=0x22222a2e r1=0xc2038920 mem[0xacfe3130]=0x01 mem[0xacfe3131]=0x00 mem[0xacfe3132]=0x00 mem[0xacfe3133]=0x00 (**cverif-false-alarm**, realigned-locals)
- `ed25519_sign_ext` at 0x8094d18: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 833)[31:4]) + 160): source gives 0x77ac9c65, binary gives 0x0 for r0=0x27a63c7d r2=0x895fc7f r3=0xe00efc7e stk0=0x77e3ccb7 mem[0x81c31d0]=0x65 mem[0x81c31d1]=0x9c mem[0x81c31d2]=0xac mem[0x81c31d3]=0x77 (**cverif-false-alarm**, realigned-locals)
- `curve25519_scalarmult_basepoint` at 0x80951ac: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 337)[31:4]) + 208): source gives 0x1, binary gives 0x0 for r0=0x60d8010e r1=0x50d00054 mem[0x70c000d0]=0x01 mem[0x70c000d1]=0x00 mem[0x70c000d2]=0x00 mem[0x70c000d3]=0x00 (**cverif-false-alarm**, realigned-locals)
- `shamir_interpolate` at 0x809a514: argument 1 of call #1 to memset: source passes the address of shamir_interpolate.<alloca>#1@1~0, binary passes a stack address outside its frame (**cverif-false-alarm**, memory-builtin-calls)
- `mod_trezorcrypto_Sha3_512_update` at 0x80a698c: memory at call #1 to nlr_jump: 4-byte value stored at 0x20006a18: source gives 0x81d1fac, binary gives 0xfffffff4 for r0=0x4045ffe r1=0xf7faed4c mem[0x200069ec]=0x00 mem[0x200069ed]=0x80 mem[0x20006a1c]=0xdc mem[0x20006a1d]=0xff mem[0x20006a1e]=0xff mem[0x20006a1f]=0xff mem[0x20006a64]=0x0c mem[0x20006a65]=0x00 (**cverif-false-alarm**, emergency-exception-wrap)
- `mod_trezorcrypto_monero_bignum256modm_make_new` at 0x80aacf0: memory at call #1 to nlr_jump: 4-byte value stored at 0x20006a18: source gives 0x81d1fac, binary gives 0xfffffff4 for r0=0x35fef r2=0x1 r3=0x80408006 mem[0x200069ec]=0x00 mem[0x200069ed]=0x80 mem[0x20006a1c]=0xdc mem[0x20006a1d]=0xff mem[0x20006a1e]=0xff mem[0x20006a1f]=0xff mem[0x20006a64]=0x0c mem[0x20006a65]=0x00 (**cverif-false-alarm**, emergency-exception-wrap)
- `mp_cstack_check` at 0x80b04a0: binary returns without calling nlr_jump (**unspecified-behaviour**, stack-depth-check)
- `mp_obj_float_divmod` at 0x80b798c: binary calls _RNvNtNtNtCsbH3ITBH832Q_17compiler_builtins4math9libm_math5floor6floorf where the source is calling copysignf (**cverif-false-alarm**, copysignf-builtin)
- `__aeabi_memclr` at 0x80c4c90: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0x2 for r0=0xffffffff r1=0x1 mem[0xffffffff]=0x02 (**cverif-false-alarm**, rust-mem-thunks)
- `__aeabi_memclr4` at 0x80c4c9c: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0x2 for r0=0xffffffff r1=0x1 mem[0xffffffff]=0x02 (**cverif-false-alarm**, rust-mem-thunks)
- `__aeabi_memclr8` at 0x80c4ca8: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0x2 for r0=0xffffffff r1=0x1 mem[0xffffffff]=0x02 (**cverif-false-alarm**, rust-mem-thunks)
- `__aeabi_memcpy` at 0x80c4cb4: memory at return: 1-byte value stored at r0: source gives 0x20, binary gives 0x2 for r0=0xffffffff r1=0xc2681048 r2=0x1 mem[0xc2681048]=0x20 mem[0xffffffff]=0x02 (**cverif-false-alarm**, rust-mem-thunks)
- `__aeabi_memcpy4` at 0x80c4cc0: memory at return: 1-byte value stored at r0: source gives 0x20, binary gives 0x2 for r0=0xffffffff r1=0xc2681048 r2=0x1 mem[0xc2681048]=0x20 mem[0xffffffff]=0x02 (**cverif-false-alarm**, rust-mem-thunks)
- `memcpy` at 0x80c4d28: memory at return: 1-byte value stored at r0: source gives 0x26, binary gives 0x8 for r0=0xffffffff r1=0x82281048 r2=0x1 mem[0x82281048]=0x26 mem[0xffffffff]=0x08 (**cverif-false-alarm**, rust-mem-thunks)
- `memmove` at 0x80c4d34: memory at return: 1-byte value stored at r0: source gives 0x80, binary gives 0x7f for r0=0xffffffff r1=0xb0020012 r2=0x1 mem[0xb0020012]=0x80 mem[0xffffffff]=0x7f (**cverif-false-alarm**, rust-mem-thunks)
- `memset` at 0x80c4d40: memory at return: 1-byte value stored at r0: source gives 0x10, binary gives 0xa for r0=0xffffffff r1=0x10 r2=0x1 mem[0xffffffff]=0x0a (**cverif-false-alarm**, rust-mem-thunks)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/trezor-storage.ct` (59 marks placed; 15 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 16 bounded, 7 inconclusive, 62 proved, 158 violation.

- `aes_encrypt_key128`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:99) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt`: the condition of the branch `beq 0x80541ce` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-encrypt-length)
- `memzero`: argument 1 of the call to explicit_bzero depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/memzero.c:55) (**cverif-false-alarm**, ct-explicit-bzero)
- `ECRYPT_encrypt_bytes`: `ldr r3, [sp, #16]` in an IT block is conditional on secrets and does not take the same time executed or not on the Cortex-M4 (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/chacha20poly1305/chacha_merged.c:164) (**spec-too-broad**, ct-chacha-counter)
- `rfc7539_init`: not constant time (**spec-too-broad**, ct-chacha-counter)
- `sha256_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Update`: the condition of the branch `beq 0x805bbd0` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:860) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Final`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:916) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Raw`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `hmac_sha256_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha256_Final`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha256`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `storage_wipe`: the call to mpu_reconfig may read secrets from memory (stored there by this function, or by a call it gave secrets to), and mpu_reconfig is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:1803) (**cverif-false-alarm**, ct-coarse-memory)
- `wait_random`: the condition of the branch `blt 0x80492a4` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/random_delays/stm32/random_delays.c:191) (**declassified-by-design**, ct-randomness)
- `drbg_random8`: the condition of the branch `cbnz r4, 0x8049054` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/random_delays/stm32/random_delays.c:90) (**cverif-false-alarm**, ct-coarse-memory)
- `rng_fill_buffer_strong`: the call to rng_use_flags_clear may read secrets from memory (stored there by this function, or by a call it gave secrets to), and rng_use_flags_clear is not checked as constant time for that (/reproducible-build/trezor-firmware/core/embed/sec/rng/rng_strong.c:39) (**cverif-false-alarm**, ct-coarse-memory)
- `rng_fill_buffer_strong_time`: the call to optiga_random_buffer_time may read secrets from memory (stored there by this function, or by a call it gave secrets to), and optiga_random_buffer_time is not checked as constant time for that (/reproducible-build/trezor-firmware/core/embed/sec/rng/rng_strong.c:89) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_wipe`: argument 1 of the call to flash_area_erase depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:94) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_get`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_set`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_set_ex`: the condition of the branch `beq 0x8049a82` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:163) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_delete`: the condition of the branch `beq 0x8049a82` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:163) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_update_bytes`: the condition of the branch `beq 0x8049a82` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:163) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_ptr`: the condition of the branch `bls 0x8049902` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:79) (**cverif-false-alarm**, ct-coarse-memory)
- `find_item`: the condition of the branch `beq 0x8049a82` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:163) (**cverif-false-alarm**, ct-coarse-memory)
- `read_item`: the condition of the branch `cbnz r0, 0x80499d4` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow_bitwise.h:70) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_delete_head`: the call to flash_unlock_write may read secrets from memory (stored there by this function, or by a call it gave secrets to), and flash_unlock_write is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow_bitwise.h:90) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_delete_item`: the call to flash_unlock_write may read secrets from memory (stored there by this function, or by a call it gave secrets to), and flash_unlock_write is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow_bitwise.h:104) (**cverif-false-alarm**, ct-coarse-memory)
- `find_start_offset`: the condition of the branch `cbz r0, 0x8049968` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:136) (**cverif-false-alarm**, ct-coarse-memory)
- `find_free_offset`: the condition of the branch `bne 0x8049b2c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:189) (**cverif-false-alarm**, ct-coarse-memory)
- `time_estimate_clock_cycles_ms`: `udiv r3, r3, r2` gets an operand that depends on secrets; on the Cortex-M4 it takes 2 to 12 cycles, depending on the values of the operands (/reproducible-build/trezor-firmware/core/embed/sec/time_estimate/stm32/time_estimate.c:30) (**cverif-false-alarm**, ct-coarse-memory)
- `time_estimate_pbkdf2_ms`: `udiv r3, r3, r2` gets an operand that depends on secrets; on the Cortex-M4 it takes 2 to 12 cycles, depending on the values of the operands (/reproducible-build/trezor-firmware/core/embed/sec/time_estimate/stm32/time_estimate.c:30) (**cverif-false-alarm**, ct-coarse-memory)
- `storage_set_encrypted`: the condition of the branch `bne 0x804a8de` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:277) (**cverif-false-alarm**, ct-coarse-memory)
- `auth_update`: the call to hmac_sha256 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and hmac_sha256 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:261) (**cverif-false-alarm**, ct-coarse-memory)
- `is_not_wipe_code`: the call to hmac_sha256 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and hmac_sha256 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:449) (**cverif-false-alarm**, ct-coarse-memory)
- `set_pin_time`: the call to optiga_pin_init_time may read secrets from memory (stored there by this function, or by a call it gave secrets to), and optiga_pin_init_time is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:894) (**cverif-false-alarm**, ct-coarse-memory)
- `unlock_time`: the condition of the branch `bls 0x8049902` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:79) (**cverif-false-alarm**, ct-coarse-memory)
- `ui_progress_init`: the call to optiga_read_sec may read secrets from memory (stored there by this function, or by a call it gave secrets to), and optiga_read_sec is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:484) (**cverif-false-alarm**, ct-coarse-memory)
- `ui_progress`: the call to systick_ms may read secrets from memory (stored there by this function, or by a call it gave secrets to), and systick_ms is not checked as constant time for that (../sys/time/inc/sys/systick.h:95) (**cverif-false-alarm**, ct-coarse-memory)
- `ui_progress_finish`: the condition of the branch `cbz r3, 0x804a58c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:561) (**cverif-false-alarm**, ct-coarse-memory)
- `set_pin`: argument 2 of the call to pbkdf2_hmac_sha256_Init depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:648) (**cverif-false-alarm**, ct-coarse-memory)
- `bn_cmov`: the condition of the branch `beq 0x808b66c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:308) (**timing-leak**, ct-assert-branch)
- `bn_cnegate`: the condition of the branch `beq 0x808bdfc` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:328) (**timing-leak**, ct-assert-branch)
- `bn_mult_k`: the condition of the branch `bls 0x808b9ee` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:530) (**cverif-false-alarm**, ct-coarse-memory)
- `bn_mod`: not constant time (**timing-leak**, ct-assert-branch)
- `bn_multiply`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:570) (**timing-leak**, ct-table-index)
- `bn_subi`: the condition of the branch `bhi 0x808bc90` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:1492) (**cverif-false-alarm**, ct-coarse-memory)
- `sha3_Update`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `keccak_Final`: the condition of the branch `blt 0x8099ece` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha3.c:380) (**cverif-false-alarm**, ct-coarse-memory)
- `keccak_512`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `aes_encrypt_key128`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:99) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt`: the condition of the branch `beq 0x8089f0a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_cbc_encrypt`: the condition of the branch `bne 0x8089230` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aes_modes.c:354) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_cbc_decrypt`: the condition of the branch `bne 0x80893aa` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aes_modes.c:447) (**spec-too-broad**, ct-aes-encrypt-length)
- `sha256_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Init_ex`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Update`: the condition of the branch `beq 0x8098d28` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:860) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Final`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:916) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Raw`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha512_Update`: the condition of the branch `beq 0x8099486` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:1174) (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Final`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:1228) (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Raw`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `memzero`: argument 1 of the call to explicit_bzero depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/memzero.c:55) (**cverif-false-alarm**, ct-explicit-bzero)
- `point_add`: the condition of the branch `cbnz r0, 0x8090154` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:51) (**cverif-false-alarm**, ct-coarse-memory)
- `point_double`: the condition of the branch `cbnz r0, 0x808fee2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:97) (**cverif-false-alarm**, ct-coarse-memory)
- `point_multiply`: the condition of the branch `beq 0x80908a6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:416) (**declassified-by-design**, ct-key-validity)
- `point_is_infinity`: the condition of the branch `cbz r0, 0x808fe7a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:147) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_equal`: the condition of the branch `cbz r0, 0x8090068` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:152) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_negative_of`: the condition of the branch `cbnz r0, 0x80900ae` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:159) (**cverif-false-alarm**, ct-coarse-memory)
- `scalar_multiply`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdh_multiply`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdsa_sign_digest`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdsa_get_public_key33`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdsa_get_public_key65`: not constant time (**declassified-by-design**, ct-key-validity)
- `ed25519_publickey`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ed25519_sign`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `curve25519_scalarmult`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ed25519_cosi_sign`: the condition of the branch `cbnz r0, 0x8094cb4` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/ed25519.c:81) (**declassified-by-design**, ct-key-validity)
- `hmac_sha256_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha512_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha512_Final`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha512`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `ed25519_publickey_keccak`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ed25519_sign_keccak`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ECRYPT_encrypt_bytes`: `ldr r3, [sp, #16]` in an IT block is conditional on secrets and does not take the same time executed or not on the Cortex-M4 (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/chacha20poly1305/chacha_merged.c:164) (**spec-too-broad**, ct-chacha-counter)
- `rfc7539_init`: not constant time (**spec-too-broad**, ct-chacha-counter)
- `hmac_drbg_init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_drbg_reseed`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_drbg_generate`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `init_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_k_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `zkp_ecdsa_get_public_key33`: the condition of the branch `bne 0x80a45fe` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_ecdsa.c:85) (**declassified-by-design**, ct-key-validity)
- `zkp_ecdsa_get_public_key65`: the condition of the branch `bne 0x80a46c8` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_ecdsa.c:142) (**declassified-by-design**, ct-key-validity)
- `zkp_ecdsa_sign_digest`: the condition of the branch `beq 0x80a47dc` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_ecdsa.c:229) (**declassified-by-design**, ct-key-validity)
- `zkp_ecdh_multiply`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_k_random`: the call to random_buffer may read secrets from memory (stored there by this function, or by a call it gave secrets to), and random_buffer is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/rand.h:38) (**declassified-by-design**, ct-randomness)
- `curve_to_jacobian`: not constant time (**timing-leak**, ct-table-index)
- `jacobian_to_curve`: not constant time (**timing-leak**, ct-table-index)
- `point_jacobian_add`: the condition of the branch `bls 0x8090402` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:230) (**cverif-false-alarm**, ct-coarse-memory)
- `point_jacobian_double`: the condition of the branch `bls 0x8090660` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:344) (**cverif-false-alarm**, ct-coarse-memory)
- `tc_ecdh_multiply`: the condition of the branch `cbz r0, 0x8091182` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:647) (**declassified-by-design**, ct-key-validity)
- `tc_ecdsa_get_public_key33`: the condition of the branch `cbz r0, 0x8090c6a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:796) (**declassified-by-design**, ct-key-validity)
- `tc_ecdsa_get_public_key65`: the condition of the branch `cbz r0, 0x8090d22` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:822) (**declassified-by-design**, ct-key-validity)
- `expand256_modm`: the call to U8TO32_LE may read secrets from memory (stored there by this function, or by a call it gave secrets to), and U8TO32_LE is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:244) (**cverif-false-alarm**, ct-byte-helpers)
- `expand_raw256_modm`: argument 1 of the call to U8TO32_LE points to secret memory, and U8TO32_LE is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:293) (**cverif-false-alarm**, ct-byte-helpers)
- `contract256_modm`: argument 2 of the call to U32TO8_LE depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:326) (**cverif-false-alarm**, ct-byte-helpers)
- `update_k`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha3_process_block`: the condition of the branch `bls 0x80997ea` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha3.c:256) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_ec_pubkey_serialize`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:274) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_ec_pubkey_create`: argument 3 of the call to secp256k1_memczero depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:624) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_context_randomize`: the condition of the branch `cbnz r4, 0x80a396e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:757) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_fe_impl_normalize_var`: the condition of the branch `beq 0x809cc1e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/field_10x26_impl.h:155) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_scalar_clear`: the call to secp256k1_memzero_explicit may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_memzero_explicit is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:258) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_scalar_set_b32`: argument 1 of the call to secp256k1_read_be32 points to secret memory, and secp256k1_read_be32 is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/scalar_8x32_impl.h:178) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_scalar_set_b32_seckey`: not constant time (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_scalar_get_b32`: argument 1 of the call to secp256k1_write_be32 points to secret memory, and secp256k1_write_be32 is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/scalar_8x32_impl.h:197) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_ge_set_gej`: the call to secp256k1_fe_sqr_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_sqr_inner is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/field_10x26_impl.h:1011) (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_gej_double`: the call to secp256k1_fe_mul_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_mul_inner is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/field_10x26_impl.h:1007) (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_gej_add_ge`: the call to secp256k1_fe_sqr_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_sqr_inner is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/field_10x26_impl.h:1011) (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_gej_rescale`: the call to secp256k1_fe_sqr_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_sqr_inner is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/field_10x26_impl.h:1011) (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_ecmult`: the condition of the branch `cbnz r0, 0x80a2748` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/ecmult_impl.h:270) (**declassified-by-design**, ct-key-validity)
- `secp256k1_ecmult_const`: the condition of the branch `cbz r4, 0x80a2166` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/ecmult_const_impl.h:200) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_ecmult_gen`: not constant time (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_sha256_write`: the condition of the branch `bls 0x809ebfc` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/hash_impl.h:130) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_sha256_finalize`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_hmac_sha256_finalize`: the call to secp256k1_memzero_explicit may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_memzero_explicit is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:258) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_rfc6979_hmac_sha256_initialize`: argument 1 (a pointer) of the call to memcpy depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/hash_impl.h:133) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_sha256_initialize_tagged`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_pubkey_load`: the condition of the branch `bne 0x80a0ade` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:242) (**declassified-by-design**, ct-libsecp-by-design)
- `nonce_function_rfc6979`: the condition of the branch `cbz r3, 0x80a1d30` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/hash_impl.h:255) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_ecdsa_sign_inner`: argument 3 of the call to <indirect call> points to secret memory, and <indirect call> is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:540) (**cverif-false-alarm**, ct-indirect-callback)
- `secp256k1_ec_pubkey_create_helper`: the call to secp256k1_memzero_explicit may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_memzero_explicit is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:258) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_ec_seckey_tweak_add_helper`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_ec_pubkey_tweak_add_helper`: the condition of the branch `cbz r3, 0x80a2a1c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:692) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_ecdh`: the call to secp256k1_memzero_explicit may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_memzero_explicit is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:258) (**cverif-false-alarm**, ct-explicit-bzero)
- `ecdh_hash_function_sha256`: the call to secp256k1_memzero_explicit may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_memzero_explicit is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:258) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_ecdsa_recoverable_signature_serialize_compact`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/recovery/main_impl.h:65) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_ecdsa_sign_recoverable`: the condition of the branch `cbnz r7, 0x80a3bec` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/recovery/main_impl.h:127) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_xonly_pubkey_serialize`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:50) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_xonly_pubkey_from_pubkey`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:105) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_keypair_create`: argument 3 of the call to secp256k1_memczero depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:208) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_keypair_sec`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:218) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_keypair_xonly_pub`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:241) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_keypair_xonly_tweak_add`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:263) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_extrakeys_ge_even_y`: the condition of the branch `beq 0x80a15c6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:92) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_keypair_load`: the condition of the branch `cbz r0, 0x80a0b26` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:185) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_schnorrsig_sign32`: not constant time (**declassified-by-design**, ct-libsecp-by-design)
- `nonce_function_bip340`: the call to secp256k1_memzero_explicit may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_memzero_explicit is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:258) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_schnorrsig_challenge`: not constant time (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_schnorrsig_sign_internal`: the condition of the branch `cbnz r3, 0x80a30ee` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/schnorrsig/main_impl.h:148) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_context_writable_randomize`: the call to random_buffer may read secrets from memory (stored there by this function, or by a call it gave secrets to), and random_buffer is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_context.c:46) (**declassified-by-design**, ct-randomness)
- `zkp_context_get_read_only`: the condition of the branch `cbnz r0, 0x80a4406` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_context.c:100) (**cverif-false-alarm**, ct-coarse-memory)
- `zkp_context_release_writable`: the condition of the branch `cbnz r3, 0x80a44aa` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_context.c:118) (**cverif-false-alarm**, ct-coarse-memory)
- `zkp_bip340_get_public_key`: the condition of the branch `cbnz r4, 0x80a4cac` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_bip340.c:79) (**declassified-by-design**, ct-key-validity)
- `zkp_bip340_sign_digest`: the condition of the branch `beq 0x80a4d22` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_bip340.c:126) (**declassified-by-design**, ct-key-validity)
- `zkp_bip340_tweak_private_key`: the condition of the branch `bne 0x80a510e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_bip340.c:312) (**declassified-by-design**, ct-key-validity)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://data.trezor.io/firmware/t2b1/trezor-t2b1-2.13.1.bin`, sha256 `4ae44d81720ee4d1ffd81a6825bad0f49ea8a7279b78ebc044ed72d6a3f2d639` |
| fingerprint | the header's fingerprint `5d456f5baa991e9884bdd65ea699eca6c280300e9af1d9ad8047143d3a9bbfa2` is the one the vendor's release metadata gives |
| header | the signed header's code hashes match the code |
| source | https://github.com/trezor/trezor-firmware.git, tag `core/v2.13.1`, commit `4289e23b317e98ab6a5e8237723e0cd57f44934c` (the commit the vendor's release metadata names) |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `681eb2cc4f189ddbfc20f47e67eb3e177902eec792982c04e944dcde421e1586`) |
| bundle | 293 translation units linked into the firmware (parts: kernel, firmware) (from the link map the build wrote); 16 linked inputs without C source (Rust, toolchain libraries, embedded binaries) |
| toolchain | arm-none-eabi-gcc (Arm GNU Toolchain 13.3.Rel1 (Build arm-13.24)) 13.3.1 20240614; arm-none-eabi-gcc (Arm GNU Toolchain 13.3.Rel1 (Build arm-13.24)) 13.3.1 20240614 |
| extract | code at 0x8040600, 1539072 bytes; every published byte is in a section of the ELF verified (except 169544 bytes of erased flash) |
| verify | cverif on the published bytes, 15 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link maps. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | header | initialised data | other | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| C | 357874 | 0 | 0 | 405 | 4 | 116327 | 474610 | 34.6% |
| Rust | 164338 | 0 | 0 | 228 | 0 | 250956 | 415522 | 30.3% |
| MicroPython frozen bytecode (generated C) | 0 | 0 | 0 | 0 | 0 | 396032 | 396032 | 28.9% |
| embedded binary .bootloader | 0 | 0 | 0 | 0 | 71967 | 0 | 71967 | 5.2% |
| Rust compiler_builtins (toolchain) | 6056 | 0 | 0 | 0 | 0 | 0 | 6056 | 0.4% |
| assembly | 3092 | 0 | 1060 | 0 | 0 | 0 | 4152 | 0.3% |
| linker fill | 0 | 1911 | 0 | 0 | 0 | 0 | 1911 | 0.1% |
| embedded binary .vendorheader | 0 | 0 | 512 | 0 | 0 | 0 | 512 | 0.0% |
| toolchain libraries (newlib, libgcc) | 302 | 0 | 0 | 0 | 0 | 0 | 302 | 0.0% |
| total |  |  |  |  |  |  | 1371064 | |

Binaries embedded in the image (the published bytes):

- `.vendorheader` at 0x8040000, 512 bytes, sha256 `71fb10c088ca52f1dde4cc8ab2fb9aaf77bb8270dece5c730ccfc38f2c699eb4`; a `TRZV` image
- `.bootloader` at 0x80c4e94, 71967 bytes, sha256 `0b15038b35a42eebe0ded4d2e74276930525c072c7bb34a5ca7bf28c2b356e0b`; raw deflate of 101376 bytes, sha256 `2bd714bccce87b63a7cfcbf80cb0bbfebcb3464159ea1ebd61fd7ae67675b2e8`; a `TRZB` image version 2.1.18
