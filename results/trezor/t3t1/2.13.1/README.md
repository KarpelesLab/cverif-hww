# trezor/t3t1 2.13.1

Verified on 2026-12-06 with cverif 0.1.5.

## Result

| | |
|---|---|
| functions | 2088 proved, 258 bounded, 29 mismatch, 15 inconclusive, 46 unsupported |
| code bytes proved | 488624 of 1557143 (31.4%) |
| source statements and branches proved | 30367 of 41915 (72.4%) |
| initialised data | 711 objects compared, 1 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm. Analysis: [findings.md](findings.md).

Verdicts: 27 cverif-false-alarm, 2 unspecified-behaviour.

- `fb_queue_take` at 0xc053230: memory at `msr primask` (event #3): 2-byte value stored at (r0 + 2*zext32(mem2.8[(r0 + 4)])): source gives 0xff00, binary gives 0xff01 for r0=0x3abfe mem[0x3ac02]=0x02 mem[0x3ac03]=0xff (**unspecified-behaviour**, fb-queue-index)
- `parse_boardloader_capabilities` at 0xc058a5c: call #3 to mpu_restore: local parse_boardloader_capabilities.#3@1 lies below the stack pointer (**cverif-false-alarm**, tailcall-escaped-local)
- `boot_image_replace` at 0xc059068: binary calls memset where the source is calling memzero (**cverif-false-alarm**, memory-builtin-calls)
- `bootargs_set` at 0xc069788: memory at return: 4-byte value stored at 0x3002ff04: source gives 0x0, binary gives 0x80000006 for r1=0x80000006 mem[0x30034b68]=0x00 (**cverif-false-alarm**, boot-command-64bit)
- `reboot_and_upgrade` at 0xc0698d0: memory at call #1 to call_with_new_stack: 4-byte value stored at 0x3002ff24: source gives 0x40000, binary gives 0x0 for r0=0x3002fee8 mem[0x3002ff04]=0x00 mem[0x3002ff05]=0x00 mem[0x3002ff06]=0x04 mem[0x3002ff07]=0x00 mem[0x30034b68]=0x00 (**cverif-false-alarm**, boot-command-64bit)
- `reboot_and_wipe` at 0xc069930: memory at call #1 to call_with_new_stack: 4-byte value stored at 0x3002ffc4: source gives 0x8000000, binary gives 0x0 for r0=0x3002fe48 mem[0x3002ff04]=0x00 mem[0x3002ff05]=0x00 mem[0x3002ff06]=0x00 mem[0x3002ff07]=0x08 mem[0x30034b68]=0x00 (**cverif-false-alarm**, boot-command-64bit)
- `__assert_impl` at 0xc06ba90: argument 1 of call #1 to strlen: source gives 0x40000, binary gives 0xc075ee1 for r0=0x40000 (**cverif-false-alarm**, icf-fatal-error)
- `memcpy` at 0xc07543a: memory at return: 1-byte value stored at r0: source gives 0x8, binary gives 0x1 for r0=0xffffffff r1=0xdc641048 r2=0x1 mem[0xdc641048]=0x08 mem[0xffffffff]=0x01 (**cverif-false-alarm**, rust-mem-thunks)
- `memset` at 0xc075446: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0x4a for r0=0xffffffff r1=0x0 r2=0x1 mem[0xffffffff]=0x4a (**cverif-false-alarm**, rust-mem-thunks)
- `__assert_impl` at 0xc0b71e4: argument 1 of call #1 to strlen: source gives 0x40000, binary gives 0xc0f7bf2 for r0=0x40000 (**cverif-false-alarm**, icf-fatal-error)
- `mnemonic_to_seed` at 0xc0bb400: argument 2 of call #3 to memcpy: source gives 0xe43ffe6, binary gives 0xc1000bb for r0=0x807ffffe r1=0xe43ffe6 r2=0x7ffffffe r3=0x80000000 ret1:strnlen=0x2 (**cverif-false-alarm**, memory-builtin-calls)
- `ed25519_sign_ext_keccak` at 0xc0c31b0: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 1025)[31:4]) + 160): source gives 0x2, binary gives 0x0 for r0=0x95899f6e r2=0x3600000a r3=0xc0a00000 stk0=0x7fdfff77 mem[0x7ffffd20]=0x02 mem[0x7ffffd21]=0x00 mem[0x7ffffd22]=0x00 mem[0x7ffffd23]=0x00 (**cverif-false-alarm**, realigned-locals)
- `ed25519_cosi_commit` at 0xc0c34a0: memory at call #1 to random_buffer: 4-byte value stored at (16*zext32((SP0 - 273)[31:4])): source gives 0x1, binary gives 0x0 for r0=0x22222a2e r1=0xc2038920 mem[0xacfe3130]=0x01 mem[0xacfe3131]=0x00 mem[0xacfe3132]=0x00 mem[0xacfe3133]=0x00 (**cverif-false-alarm**, realigned-locals)
- `ed25519_sign_ext` at 0xc0c3620: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 833)[31:4]) + 160): source gives 0x1, binary gives 0x0 for r0=0xaf8e0bfd r2=0x8483bfdf r3=0x63eeb7fe stk0=0xfbdbee67 mem[0x84041030]=0x01 mem[0x84041031]=0x00 mem[0x84041032]=0x00 mem[0x84041033]=0x00 (**cverif-false-alarm**, realigned-locals)
- `curve25519_scalarmult_basepoint` at 0xc0c3ab4: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 337)[31:4]) + 208): source gives 0x1, binary gives 0x0 for r0=0x60d8010e r1=0x50d00054 mem[0x70c000d0]=0x01 mem[0x70c000d1]=0x00 mem[0x70c000d2]=0x00 mem[0x70c000d3]=0x00 (**cverif-false-alarm**, realigned-locals)
- `shamir_interpolate` at 0xc0c8e24: argument 1 of call #1 to memset: source passes the address of shamir_interpolate.<alloca>#1@1~0, binary passes a stack address outside its frame (**cverif-false-alarm**, memory-builtin-calls)
- `mod_trezorcrypto_Sha3_512_update` at 0xc0d53f0: memory at call #1 to nlr_jump: 4-byte value stored at 0x3001db28: source gives 0xc155648, binary gives 0xfffffff4 for r0=0x9dfe r1=0xfbeaad98 mem[0x3001dafc]=0x00 mem[0x3001dafd]=0x80 mem[0x3001db2c]=0xdc mem[0x3001db2d]=0xff mem[0x3001db2e]=0xff mem[0x3001db2f]=0xff mem[0x3001db74]=0x0c mem[0x3001db75]=0x00 (**cverif-false-alarm**, emergency-exception-wrap)
- `mod_trezorcrypto_monero_bignum256modm_make_new` at 0xc0d9754: memory at call #1 to nlr_jump: 4-byte value stored at 0x3001db28: source gives 0xc155648, binary gives 0xfffffff4 for r0=0x35fef r2=0x1 r3=0x80408006 mem[0x3001dafc]=0x00 mem[0x3001dafd]=0x80 mem[0x3001db2c]=0xdc mem[0x3001db2d]=0xff mem[0x3001db2e]=0xff mem[0x3001db2f]=0xff mem[0x3001db74]=0x0c mem[0x3001db75]=0x00 (**cverif-false-alarm**, emergency-exception-wrap)
- `mp_cstack_check` at 0xc0e2cd4: binary returns without calling nlr_jump (**unspecified-behaviour**, stack-depth-check)
- `mp_obj_float_divmod` at 0xc0ea1d4: binary returns without calling copysignf (**cverif-false-alarm**, copysignf-builtin)
- `__aeabi_memclr` at 0xc0f73cc: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0x1 for r0=0xffffffff r1=0x1 mem[0xffffffff]=0x01 (**cverif-false-alarm**, rust-mem-thunks)
- `__aeabi_memclr4` at 0xc0f73d8: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0x1 for r0=0xffffffff r1=0x1 mem[0xffffffff]=0x01 (**cverif-false-alarm**, rust-mem-thunks)
- `__aeabi_memclr8` at 0xc0f73e4: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0x1 for r0=0xffffffff r1=0x1 mem[0xffffffff]=0x01 (**cverif-false-alarm**, rust-mem-thunks)
- `__aeabi_memcpy` at 0xc0f73f0: memory at return: 1-byte value stored at r0: source gives 0x21, binary gives 0x0 for r0=0xffffffff r1=0x6500008 r2=0x1 mem[0x6500008]=0x21 mem[0xffffffff]=0x00 (**cverif-false-alarm**, rust-mem-thunks)
- `__aeabi_memcpy4` at 0xc0f73fc: memory at return: 1-byte value stored at r0: source gives 0x21, binary gives 0x0 for r0=0xffffffff r1=0x6500008 r2=0x1 mem[0x6500008]=0x21 mem[0xffffffff]=0x00 (**cverif-false-alarm**, rust-mem-thunks)
- `__aeabi_memset` at 0xc0f7420: memory at return: 1-byte value stored at r0: source gives 0x40, binary gives 0x31 for r0=0xffffffff r1=0x1 r2=0x40 mem[0xffffffff]=0x31 (**cverif-false-alarm**, rust-mem-thunks)
- `memcpy` at 0xc0f746a: memory at return: 1-byte value stored at r0: source gives 0x4, binary gives 0x2 for r0=0xffffffff r1=0x804e0008 r2=0x1 mem[0x804e0008]=0x04 mem[0xffffffff]=0x02 (**cverif-false-alarm**, rust-mem-thunks)
- `memmove` at 0xc0f7476: memory at return: 1-byte value stored at r0: source gives 0x82, binary gives 0x0 for r0=0xffffffff r1=0x1f7 r2=0x1 mem[0x1f7]=0x82 mem[0xffffffff]=0x00 (**cverif-false-alarm**, rust-mem-thunks)
- `memset` at 0xc0f7482: memory at return: 1-byte value stored at r0: source gives 0x2, binary gives 0x0 for r0=0xffffffff r1=0x2 r2=0x1 mem[0xffffffff]=0x00 (**cverif-false-alarm**, rust-mem-thunks)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/trezor-storage.ct` (61 marks placed; 13 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 8 bounded, 3 inconclusive, 62 proved, 4 unsupported, 176 violation.

- `storage_wipe`: the call to mpu_reconfig may read secrets from memory (stored there by this function, or by a call it gave secrets to), and mpu_reconfig is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:1803) (**cverif-false-alarm**, ct-coarse-memory)
- `storage_pin_fails_increase`: the condition of the branch `bne 0xc05ebcc` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:982) (**cverif-false-alarm**, ct-coarse-memory)
- `wait_random`: the condition of the branch `blt 0xc05c7e8` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/random_delays/stm32/random_delays.c:191) (**declassified-by-design**, ct-randomness)
- `rng_fill_buffer_strong`: the call to rng_use_flags_clear may read secrets from memory (stored there by this function, or by a call it gave secrets to), and rng_use_flags_clear is not checked as constant time for that (/reproducible-build/trezor-firmware/core/embed/sec/rng/rng_strong.c:39) (**cverif-false-alarm**, ct-coarse-memory)
- `rng_fill_buffer_strong_time`: the call to optiga_random_buffer_time may read secrets from memory (stored there by this function, or by a call it gave secrets to), and optiga_random_buffer_time is not checked as constant time for that (/reproducible-build/trezor-firmware/core/embed/sec/rng/rng_strong.c:89) (**cverif-false-alarm**, ct-coarse-memory)
- `show_pin_too_many_screen`: the call to strncpy may read secrets from memory (stored there by this function, or by a call it gave secrets to), and strncpy is not checked as constant time for that (/reproducible-build/trezor-firmware/core/embed/sec/rsod/rsod_special.c:53) (**cverif-false-alarm**, ct-coarse-memory)
- `secure_aes_ecb_encrypt_hw`: the call to HAL_CRYP_Init may read secrets from memory (stored there by this function, or by a call it gave secrets to), and HAL_CRYP_Init is not checked as constant time for that (/reproducible-build/trezor-firmware/core/embed/sec/secure_aes/stm32u5/secure_aes.c:110) (**cverif-false-alarm**, ct-unmarked-callees)
- `secure_aes_unpriv_encrypt`: the condition of the branch `beq 0xc05d1ee` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/secure_aes/stm32u5/secure_aes_unpriv.c:127) (**cverif-false-alarm**, ct-coarse-memory)
- `tz_set_saes_unpriv`: the call to HAL_GTZC_TZSC_ConfigPeriphAttributes may read secrets from memory (stored there by this function, or by a call it gave secrets to), and HAL_GTZC_TZSC_ConfigPeriphAttributes is not checked as constant time for that (/reproducible-build/trezor-firmware/core/embed/sec/trustzone/stm32u5/tz_periph.c:40) (**cverif-false-alarm**, ct-coarse-memory)
- `tz_set_tamper_unpriv`: the call to HAL_GTZC_TZSC_ConfigPeriphAttributes may read secrets from memory (stored there by this function, or by a call it gave secrets to), and HAL_GTZC_TZSC_ConfigPeriphAttributes is not checked as constant time for that (/reproducible-build/trezor-firmware/core/embed/sec/trustzone/stm32u5/tz_periph.c:47) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_wipe`: argument 1 of the call to flash_area_erase depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:94) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_set`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_set_ex`: the condition of the branch `beq 0xc05d4f2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:163) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_delete`: the condition of the branch `beq 0xc05d4f2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:163) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_update_bytes`: the condition of the branch `beq 0xc05d4f2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:163) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_ptr`: the condition of the branch `bls 0xc05d32a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:79) (**cverif-false-alarm**, ct-coarse-memory)
- `read_item`: the condition of the branch `cbnz r0, 0xc05d3fe` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow_blockwise.h:129) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_delete_item`: the call to flash_unlock_write may read secrets from memory (stored there by this function, or by a call it gave secrets to), and flash_unlock_write is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow_blockwise.h:189) (**cverif-false-alarm**, ct-coarse-memory)
- `find_start_offset`: the condition of the branch `cbz r0, 0xc05d390` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:136) (**cverif-false-alarm**, ct-coarse-memory)
- `find_free_offset`: the condition of the branch `bne 0xc05d59c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:189) (**cverif-false-alarm**, ct-coarse-memory)
- `time_estimate_clock_cycles_ms`: `udiv r3, r3, r2` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/embed/sec/time_estimate/stm32/time_estimate.c:30) (**cverif-false-alarm**, ct-coarse-memory)
- `time_estimate_pbkdf2_ms`: `udiv r3, r3, r2` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/embed/sec/time_estimate/stm32/time_estimate.c:30) (**cverif-false-alarm**, ct-coarse-memory)
- `storage_set_encrypted`: the condition of the branch `bne 0xc05e4fe` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:277) (**cverif-false-alarm**, ct-coarse-memory)
- `pin_fails_increase`: the condition of the branch `bne 0xc05eb78` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/pinlogs_blockwise.h:80) (**cverif-false-alarm**, ct-coarse-memory)
- `auth_update`: the call to hmac_sha256 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and hmac_sha256 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:261) (**cverif-false-alarm**, ct-coarse-memory)
- `is_not_wipe_code`: the call to hmac_sha256 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and hmac_sha256 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:449) (**cverif-false-alarm**, ct-coarse-memory)
- `set_pin_time`: the call to optiga_pin_init_time may read secrets from memory (stored there by this function, or by a call it gave secrets to), and optiga_pin_init_time is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:894) (**cverif-false-alarm**, ct-coarse-memory)
- `ui_progress_init`: the call to optiga_read_sec may read secrets from memory (stored there by this function, or by a call it gave secrets to), and optiga_read_sec is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:484) (**cverif-false-alarm**, ct-coarse-memory)
- `ui_progress`: the call to systick_ms may read secrets from memory (stored there by this function, or by a call it gave secrets to), and systick_ms is not checked as constant time for that (../sys/time/inc/sys/systick.h:95) (**cverif-false-alarm**, ct-coarse-memory)
- `ui_progress_finish`: the condition of the branch `cbz r3, 0xc05dfb0` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:561) (**cverif-false-alarm**, ct-coarse-memory)
- `mcu_pin_stretch`: argument 2 of the call to pbkdf2_hmac_sha256_Init depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:648) (**cverif-false-alarm**, ct-unmarked-callees)
- `derive_kek_unlock`: the call to optiga_pin_stretch_cmac_ecdh may read secrets from memory (stored there by this function, or by a call it gave secrets to), and optiga_pin_stretch_cmac_ecdh is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:816) (**timing-leak**, ct-assert-branch)
- `set_pin`: the call to optiga_pin_init may read secrets from memory (stored there by this function, or by a call it gave secrets to), and optiga_pin_init is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:702) (**cverif-false-alarm**, ct-coarse-memory)
- `tzsc_ensure_unlocked`: the call to __fatal_error may read secrets from memory (stored there by this function, or by a call it gave secrets to), and __fatal_error is not checked as constant time for that (/reproducible-build/trezor-firmware/core/embed/sec/trustzone/stm32u5/tz_periph.c:30) (**cverif-false-alarm**, ct-coarse-memory)
- `aes_encrypt_key128`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:99) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt`: the condition of the branch `beq 0xc06cbd6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-encrypt-length)
- `memzero`: argument 1 of the call to explicit_bzero depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/memzero.c:55) (**cverif-false-alarm**, ct-explicit-bzero)
- `ECRYPT_encrypt_bytes`: `ldr r3, [sp, #16]` in an IT block is conditional on secrets and does not take the same time executed or not on the Cortex-M33 (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/chacha20poly1305/chacha_merged.c:164) (**spec-too-broad**, ct-chacha-counter)
- `rfc7539_init`: not constant time (**spec-too-broad**, ct-chacha-counter)
- `sha256_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Update`: the condition of the branch `beq 0xc074590` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:860) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Final`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:916) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Raw`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `hmac_sha256_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha256_Final`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha256`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `bn_cmov`: the condition of the branch `beq 0xc0b9f58` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:308) (**timing-leak**, ct-assert-branch)
- `bn_cnegate`: the condition of the branch `beq 0xc0ba6ec` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:328) (**timing-leak**, ct-assert-branch)
- `bn_mult_k`: the condition of the branch `bls 0xc0ba2da` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:530) (**cverif-false-alarm**, ct-coarse-memory)
- `bn_mod`: not constant time (**timing-leak**, ct-assert-branch)
- `bn_multiply`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:570) (**timing-leak**, ct-table-index)
- `bn_reduce`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `bn_fast_mod`: `umull r5, r8, r7, r5` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:787) (**cverif-false-alarm**, ct-umull-m33)
- `bn_addmod`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `bn_subi`: the condition of the branch `bhi 0xc0ba580` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:1492) (**cverif-false-alarm**, ct-coarse-memory)
- `sha3_Update`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `keccak_Final`: the condition of the branch `blt 0xc0c87de` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha3.c:380) (**cverif-false-alarm**, ct-coarse-memory)
- `keccak_512`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `aes_encrypt_key128`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:99) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt`: the condition of the branch `beq 0xc0b87ee` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_decrypt`: the condition of the branch `beq 0xc0b8ae0` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aescrypt.c:239) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_cbc_encrypt`: the condition of the branch `bne 0xc0b7b14` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aes_modes.c:354) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_cbc_decrypt`: the condition of the branch `bne 0xc0b7c8e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aes_modes.c:447) (**spec-too-broad**, ct-aes-encrypt-length)
- `sha256_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Init_ex`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Update`: the condition of the branch `beq 0xc0c762c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:860) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Final`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:916) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Raw`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha512_Update`: the condition of the branch `beq 0xc0c7d8e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:1174) (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Final`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:1228) (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Raw`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `memzero`: argument 1 of the call to explicit_bzero depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/memzero.c:55) (**cverif-false-alarm**, ct-explicit-bzero)
- `bn_multiply_reduce_step`: `umull r3, r9, r0, r3` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:650) (**cverif-false-alarm**, ct-umull-m33)
- `point_add`: the condition of the branch `cbnz r0, 0xc0bea50` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:51) (**cverif-false-alarm**, ct-coarse-memory)
- `point_double`: the condition of the branch `cbnz r0, 0xc0be7de` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:97) (**cverif-false-alarm**, ct-coarse-memory)
- `point_multiply`: the condition of the branch `beq 0xc0bf1a2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:416) (**declassified-by-design**, ct-key-validity)
- `point_is_infinity`: the condition of the branch `cbz r0, 0xc0be776` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:147) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_equal`: the condition of the branch `cbz r0, 0xc0be964` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:152) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_negative_of`: the condition of the branch `cbnz r0, 0xc0be9aa` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:159) (**cverif-false-alarm**, ct-coarse-memory)
- `scalar_multiply`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdh_multiply`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdsa_sign_digest`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdsa_get_public_key33`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdsa_get_public_key65`: not constant time (**declassified-by-design**, ct-key-validity)
- `ed25519_publickey`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ed25519_sign`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `curve25519_scalarmult`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ed25519_cosi_sign`: the condition of the branch `cbnz r0, 0xc0c35bc` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/ed25519.c:81) (**declassified-by-design**, ct-key-validity)
- `hmac_sha256_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha512_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha512_Final`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha512`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `ed25519_publickey_keccak`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ed25519_sign_keccak`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ECRYPT_encrypt_bytes`: `ldr r3, [sp, #16]` in an IT block is conditional on secrets and does not take the same time executed or not on the Cortex-M33 (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/chacha20poly1305/chacha_merged.c:164) (**spec-too-broad**, ct-chacha-counter)
- `rfc7539_init`: not constant time (**spec-too-broad**, ct-chacha-counter)
- `hmac_drbg_init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_drbg_reseed`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_drbg_generate`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `init_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_k_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `zkp_ecdsa_get_public_key33`: the condition of the branch `bne 0xc0d305e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_ecdsa.c:85) (**declassified-by-design**, ct-key-validity)
- `zkp_ecdsa_get_public_key65`: the condition of the branch `bne 0xc0d3128` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_ecdsa.c:142) (**declassified-by-design**, ct-key-validity)
- `zkp_ecdsa_sign_digest`: the condition of the branch `beq 0xc0d323c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_ecdsa.c:229) (**declassified-by-design**, ct-key-validity)
- `zkp_ecdh_multiply`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_k_random`: the call to random_buffer may read secrets from memory (stored there by this function, or by a call it gave secrets to), and random_buffer is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/rand.h:38) (**declassified-by-design**, ct-randomness)
- `curve_to_jacobian`: not constant time (**timing-leak**, ct-table-index)
- `jacobian_to_curve`: not constant time (**timing-leak**, ct-table-index)
- `point_jacobian_add`: the condition of the branch `bls 0xc0becfe` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:230) (**cverif-false-alarm**, ct-coarse-memory)
- `point_jacobian_double`: the condition of the branch `bls 0xc0bef5c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:344) (**cverif-false-alarm**, ct-coarse-memory)
- `tc_ecdh_multiply`: the condition of the branch `cbz r0, 0xc0bfa7e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:647) (**declassified-by-design**, ct-key-validity)
- `tc_ecdsa_get_public_key33`: the condition of the branch `cbz r0, 0xc0bf566` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:796) (**declassified-by-design**, ct-key-validity)
- `tc_ecdsa_get_public_key65`: the condition of the branch `cbz r0, 0xc0bf61e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:822) (**declassified-by-design**, ct-key-validity)
- `curve25519_scalar_product`: `umull r3, r5, r2, r3` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:98) (**cverif-false-alarm**, ct-umull-m33)
- `curve25519_mul`: `umull r1, r4, r2, r10` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:192) (**cverif-false-alarm**, ct-umull-m33)
- `curve25519_square`: `umull r2, r1, r3, r10` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:285) (**cverif-false-alarm**, ct-umull-m33)
- `barrett_reduce256_modm`: `umull r3, r2, r3, r9` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:76) (**cverif-false-alarm**, ct-umull-m33)
- `mul256_modm`: `umull r6, r7, r8, lr` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:200) (**cverif-false-alarm**, ct-umull-m33)
- `expand256_modm`: the call to U8TO32_LE may read secrets from memory (stored there by this function, or by a call it gave secrets to), and U8TO32_LE is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:244) (**cverif-false-alarm**, ct-byte-helpers)
- `expand_raw256_modm`: argument 1 of the call to U8TO32_LE points to secret memory, and U8TO32_LE is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:293) (**cverif-false-alarm**, ct-byte-helpers)
- `contract256_modm`: argument 2 of the call to U32TO8_LE depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:326) (**cverif-false-alarm**, ct-byte-helpers)
- `curve25519_scalarmult_donna`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `update_k`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha3_process_block`: the condition of the branch `bls 0xc0c80f2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha3.c:256) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_ec_pubkey_serialize`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:274) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_ec_pubkey_create`: argument 3 of the call to secp256k1_memczero depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:624) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_context_randomize`: the condition of the branch `cbnz r4, 0xc0d23e2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:757) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_fe_impl_normalize_var`: the condition of the branch `beq 0xc0cb6a2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/field_10x26_impl.h:155) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_scalar_clear`: the call to secp256k1_memzero_explicit may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_memzero_explicit is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:258) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_scalar_set_b32`: argument 1 of the call to secp256k1_read_be32 points to secret memory, and secp256k1_read_be32 is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/scalar_8x32_impl.h:178) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_scalar_set_b32_seckey`: not constant time (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_scalar_get_b32`: argument 1 of the call to secp256k1_write_be32 points to secret memory, and secp256k1_write_be32 is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/scalar_8x32_impl.h:197) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_scalar_mul`: `umull r2, lr, r6, r2` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/scalar_8x32_impl.h:426) (**cverif-false-alarm**, ct-umull-m33)
- `secp256k1_scalar_mul_512`: `umull r3, r4, r3, r4` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/scalar_8x32_impl.h:553) (**cverif-false-alarm**, ct-umull-m33)
- `secp256k1_ge_set_gej`: the call to secp256k1_fe_sqr_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_sqr_inner is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/field_10x26_impl.h:1011) (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_gej_double`: the call to secp256k1_fe_mul_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_mul_inner is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/field_10x26_impl.h:1007) (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_gej_add_ge`: the call to secp256k1_fe_sqr_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_sqr_inner is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/field_10x26_impl.h:1011) (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_gej_rescale`: the call to secp256k1_fe_sqr_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_sqr_inner is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/field_10x26_impl.h:1011) (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_ecmult`: the condition of the branch `cbnz r0, 0xc0d11bc` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/ecmult_impl.h:270) (**declassified-by-design**, ct-key-validity)
- `secp256k1_ecmult_const`: the condition of the branch `cbz r4, 0xc0d0bda` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/ecmult_const_impl.h:200) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_ecmult_gen`: not constant time (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_sha256_write`: the condition of the branch `bls 0xc0cd674` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/hash_impl.h:130) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_sha256_finalize`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_hmac_sha256_finalize`: the call to secp256k1_memzero_explicit may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_memzero_explicit is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:258) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_rfc6979_hmac_sha256_initialize`: argument 1 (a pointer) of the call to memcpy depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/hash_impl.h:133) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_sha256_initialize_tagged`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_pubkey_load`: the condition of the branch `bne 0xc0cf556` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:242) (**declassified-by-design**, ct-libsecp-by-design)
- `nonce_function_rfc6979`: the condition of the branch `cbz r3, 0xc0d07a8` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/hash_impl.h:255) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_ecdsa_sign_inner`: argument 3 of the call to <indirect call> points to secret memory, and <indirect call> is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:540) (**cverif-false-alarm**, ct-indirect-callback)
- `secp256k1_ec_pubkey_create_helper`: the call to secp256k1_memzero_explicit may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_memzero_explicit is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:258) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_ec_seckey_tweak_add_helper`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_ec_pubkey_tweak_add_helper`: the condition of the branch `cbz r3, 0xc0d1490` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:692) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_ecdh`: the call to secp256k1_memzero_explicit may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_memzero_explicit is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:258) (**cverif-false-alarm**, ct-explicit-bzero)
- `ecdh_hash_function_sha256`: the call to secp256k1_memzero_explicit may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_memzero_explicit is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:258) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_ecdsa_recoverable_signature_serialize_compact`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/recovery/main_impl.h:65) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_ecdsa_sign_recoverable`: the condition of the branch `cbnz r7, 0xc0d2660` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/recovery/main_impl.h:127) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_xonly_pubkey_serialize`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:50) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_xonly_pubkey_from_pubkey`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:105) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_keypair_create`: argument 3 of the call to secp256k1_memczero depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:208) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_keypair_sec`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:218) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_keypair_xonly_pub`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:241) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_keypair_xonly_tweak_add`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:263) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_extrakeys_ge_even_y`: the condition of the branch `beq 0xc0d003e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:92) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_keypair_load`: the condition of the branch `cbz r0, 0xc0cf59e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:185) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_schnorrsig_sign32`: not constant time (**declassified-by-design**, ct-libsecp-by-design)
- `nonce_function_bip340`: the call to secp256k1_memzero_explicit may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_memzero_explicit is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:258) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_schnorrsig_challenge`: not constant time (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_schnorrsig_sign_internal`: the condition of the branch `cbnz r3, 0xc0d1b62` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/schnorrsig/main_impl.h:148) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_context_writable_randomize`: the call to random_buffer may read secrets from memory (stored there by this function, or by a call it gave secrets to), and random_buffer is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_context.c:46) (**declassified-by-design**, ct-randomness)
- `zkp_context_get_read_only`: the condition of the branch `cbnz r0, 0xc0d2e72` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_context.c:100) (**cverif-false-alarm**, ct-coarse-memory)
- `zkp_context_release_writable`: the condition of the branch `cbnz r3, 0xc0d2f0e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_context.c:118) (**cverif-false-alarm**, ct-coarse-memory)
- `zkp_bip340_get_public_key`: the condition of the branch `cbnz r4, 0xc0d370c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_bip340.c:79) (**declassified-by-design**, ct-key-validity)
- `zkp_bip340_sign_digest`: the condition of the branch `beq 0xc0d3782` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_bip340.c:126) (**declassified-by-design**, ct-key-validity)
- `zkp_bip340_tweak_private_key`: the condition of the branch `bne 0xc0d3b6e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_bip340.c:312) (**declassified-by-design**, ct-key-validity)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://data.trezor.io/firmware/t3t1/trezor-t3t1-2.13.1.bin`, sha256 `d0b2d2e113ea3375517f4c899fdcdd274499a2ad3bc02edf4ea33d7b99b8c7bd` |
| fingerprint | the header's fingerprint `0d242f4ef04fef0415757d06049bffccdddf57709c96b8eb0967af349cf2f71c` is the one the vendor's release metadata gives |
| header | the signed header's code hashes match the code |
| source | https://github.com/trezor/trezor-firmware.git, tag `core/v2.13.1`, commit `4289e23b317e98ab6a5e8237723e0cd57f44934c` (the commit the vendor's release metadata names) |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `46ed825ec7017c2686a5497e8a2abb6a006db7dd9131ab0d8b60646aadd71adb`) |
| bundle | 327 translation units linked into the firmware (parts: kernel, firmware) (from the link map the build wrote); 15 linked inputs without C source (Rust, toolchain libraries, embedded binaries) |
| toolchain | arm-none-eabi-gcc (Arm GNU Toolchain 13.3.Rel1 (Build arm-13.24)) 13.3.1 20240614; arm-none-eabi-gcc (Arm GNU Toolchain 13.3.Rel1 (Build arm-13.24)) 13.3.1 20240614 |
| extract | code at 0xc050800, 1589760 bytes; every published byte is in a section of the ELF verified |
| verify | cverif on the published bytes, 14 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link maps. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | header | initialised data | other | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| C | 409200 | 0 | 0 | 521 | 0 | 170613 | 580334 | 36.5% |
| Rust | 245314 | 0 | 0 | 246 | 0 | 297992 | 543552 | 34.1% |
| MicroPython frozen bytecode (generated C) | 0 | 0 | 0 | 0 | 0 | 352306 | 352306 | 22.1% |
| embedded binary .bootloader | 0 | 0 | 0 | 0 | 93849 | 0 | 93849 | 5.9% |
| linker fill | 0 | 10038 | 0 | 0 | 0 | 0 | 10038 | 0.6% |
| Rust compiler_builtins (toolchain) | 5806 | 0 | 0 | 0 | 0 | 257 | 6063 | 0.4% |
| assembly | 3284 | 0 | 1060 | 0 | 0 | 0 | 4344 | 0.3% |
| embedded binary .vendorheader | 0 | 0 | 1024 | 0 | 0 | 0 | 1024 | 0.1% |
| toolchain libraries (newlib, libgcc) | 298 | 0 | 0 | 0 | 0 | 0 | 298 | 0.0% |
| total |  |  |  |  |  |  | 1591808 | |

Binaries embedded in the image (the published bytes):

- `.vendorheader` at 0xc050000, 1024 bytes, sha256 `9c98222bc7680d7d8d024b04a5c6dbd473cbe4f2a221b0a537846dfd6e82e03b`; a `TRZV` image
- `.bootloader` at 0xc1bd7ec, 93849 bytes, sha256 `bdfca250f8c339979ce79e2b725955ba3a3a1e54aebfcd64851fdd54b1a929cb`; raw deflate of 130048 bytes, sha256 `9e276650572519ce1524858527270e95eafa9fbf75773604e5977b8d776c3fb8`; a `TRZB` image version 2.1.16
