# trezor/t3b1 2.13.1

Verified on 2026-12-08 with cverif 0.1.8.

## Result

| | |
|---|---|
| functions | 1957 proved, 181 bounded, 8 mismatch, 12 inconclusive, 27 unsupported |
| code bytes proved | 987580 of 1383607 (71.4%) |
| source statements and branches proved | 29660 of 38487 (77.1%) |
| initialised data | 7675 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 7 cverif-false-alarm, 1 unspecified-behaviour.

- `shamir_interpolate` at 0xc0aee74: argument 1 of call #1 to memset: source passes the address of shamir_interpolate.<alloca>#1@1~0, binary passes a stack address outside its frame (**cverif-false-alarm**, memory-builtin-calls)
- `mod_trezorcrypto_Sha3_512_update` at 0xc0bb2c8: memory at call #1 to nlr_jump: 4-byte value stored at 0x30002670: source gives 0xc12a7fc, binary gives 0xfffffff4 for r0=0xffea3fa r1=0x102557fc mem[0x102557fc]=0xfc mem[0x102557fd]=0x57 mem[0x102557fe]=0x25 mem[0x102557ff]=0x10 mem[0x1025580c]=0x00 mem[0x30002644]=0x00 mem[0x30002645]=0x80 mem[0x30002674]=0xdc (**cverif-false-alarm**, emergency-exception-wrap)
- `mod_trezorcrypto_bech32_decode` at 0xc0be55c: memory at call #1 to nlr_jump: 4-byte value stored at 0x30002670: source gives 0xc12a7fc, binary gives 0xfffffff4 for r1=0x3000285c mem[0x10252588]=0x00 mem[0x12252538]=0x78 mem[0x12252539]=0x25 mem[0x1225253a]=0x25 mem[0x1225253b]=0x10 mem[0x30002644]=0x00 mem[0x30002645]=0x80 mem[0x30002674]=0xdc (**cverif-false-alarm**, emergency-exception-wrap)
- `mod_trezorio_poll` at 0xc0bfdb4: memory at call #1 to nlr_jump: 4-byte value stored at 0x30002670: source gives 0xc12a7fc, binary gives 0xfffffff4 for r0=0x1ff8 r1=0x804ffffa r2=0x80000002 mem[0x30002644]=0x00 mem[0x30002645]=0x80 mem[0x30002674]=0xdc mem[0x30002675]=0xff mem[0x30002676]=0xff mem[0x30002677]=0xff mem[0x300026bc]=0x0c mem[0x300026bd]=0x00 (**cverif-false-alarm**, emergency-exception-wrap)
- `mp_cstack_check` at 0xc0c4e58: binary returns without calling nlr_jump (**unspecified-behaviour**, stack-depth-check)
- `mp_obj_exception_make_new` at 0xc0cbc04: binary calls memcpy, which the source does not call at this point (**cverif-false-alarm**, emergency-exception-wrap)
- `mp_obj_new_exception_msg` at 0xc0cbe50: binary calls strlen, which the source does not call at this point (**cverif-false-alarm**, emergency-exception-wrap)
- `mp_obj_float_divmod` at 0xc0cc358: binary returns without calling copysignf (**cverif-false-alarm**, copysignf-builtin)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/trezor-storage.ct` (61 marks placed; 13 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 5 bounded, 1 inconclusive, 84 proved, 239 violation.

- `storage_wipe`: the call to mpu_reconfig may read secrets from memory (stored there by this function, or by a call it gave secrets to), and mpu_reconfig is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:1803) (**cverif-false-alarm**, ct-cross-group)
- `storage_pin_fails_increase`: the condition of the branch `bne 0xc05b848` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:982) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_read_sec`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_random_buffer`: the call to rng_use_flag_set may read secrets from memory (stored there by this function, or by a call it gave secrets to), and rng_use_flag_set is not checked as constant time for that (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga.c:278) (**cverif-false-alarm**, ct-cross-group)
- `optiga_pin_init`: the call to memzero may read secrets from memory (stored there by this function, or by a call it gave secrets to), and memzero is not checked as constant time for that (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga.c:396) (**cverif-false-alarm**, ct-cross-group)
- `optiga_pin_init_time`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_pin_stretch_cmac_ecdh`: the call to hmac_sha256 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and hmac_sha256 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga.c:691) (**cverif-false-alarm**, ct-cross-group)
- `optiga_pin_stretch_cmac_ecdh_time`: `udiv r3, r3, r2` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/embed/sec/time_estimate/stm32/time_estimate.c:30) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_pin_set`: the call to hmac_sha256 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and hmac_sha256 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga.c:744) (**cverif-false-alarm**, ct-cross-group)
- `optiga_pin_set_time`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_pin_verify`: the call to memzero may read secrets from memory (stored there by this function, or by a call it gave secrets to), and memzero is not checked as constant time for that (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga.c:1126) (**cverif-false-alarm**, ct-cross-group)
- `optiga_parse_metadata`: the call to memzero may read secrets from memory (stored there by this function, or by a call it gave secrets to), and memzero is not checked as constant time for that (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_metadata.c:73) (**cverif-false-alarm**, ct-cross-group)
- `optiga_serialize_metadata`: the condition of the branch `cbz r2, 0xc0575b6` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_metadata.c:132) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_compare_metadata`: the condition of the branch `cbnz r1, 0xc057618` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_metadata.c:168) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_get_error_code`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_get_data_object`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_set_data_object`: the condition of the branch `bhi 0xc056a98` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:256) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_get_random`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_encrypt_sym`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:379) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_encrypt_sym_time`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_set_auto_state`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:427) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_set_auto_state_time`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_clear_auto_state`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:489) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_gen_key_pair`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:632) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_gen_sym_key`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:667) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_calc_ssec`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:711) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_calc_ssec_time`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_clear_all_auto_states`: the condition of the branch `bge 0xc0573f0` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:940) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_reset_counter`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_execute_command`: the condition of the branch `cbnz r0, 0xc057de0` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_transport.c:678) (**cverif-false-alarm**, ct-coarse-memory)
- `operation_add_time`: `udiv r4, r4, r6` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:75) (**cverif-false-alarm**, ct-coarse-memory)
- `process_output_fixedlen`: the condition of the branch `bls 0xc05676c` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:101) (**cverif-false-alarm**, ct-coarse-memory)
- `process_output_varlen`: the condition of the branch `bls 0xc05676c` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:101) (**cverif-false-alarm**, ct-coarse-memory)
- `write_uint16`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:160) (**cverif-false-alarm**, ct-coarse-memory)
- `write_prefixed_data`: argument 1 (a pointer) of the call to memcpy depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:170) (**cverif-false-alarm**, ct-coarse-memory)
- `calc_crc`: the condition of the branch `bne 0xc05766c` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_transport.c:189) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_i2c_write`: argument 1 of the call to i2c_bus_submit depends on secrets (../sys/i2c_bus/inc/sys/i2c_bus.h:142) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_send_ack`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_read`: the call to systick_ms may read secrets from memory (stored there by this function, or by a call it gave secrets to), and systick_ms is not checked as constant time for that (../sys/time/inc/sys/systick.h:95) (**cverif-false-alarm**, ct-cross-group)
- `optiga_transceive`: the call to systick_ms may read secrets from memory (stored there by this function, or by a call it gave secrets to), and systick_ms is not checked as constant time for that (../sys/time/inc/sys/systick.h:95) (**cverif-false-alarm**, ct-cross-group)
- `increment_seq`: the condition of the branch `cbnz r3, 0xc0576f6` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_transport.c:661) (**cverif-false-alarm**, ct-coarse-memory)
- `rng_fill_buffer_strong`: the call to rng_use_flags_clear may read secrets from memory (stored there by this function, or by a call it gave secrets to), and rng_use_flags_clear is not checked as constant time for that (/reproducible-build/trezor-firmware/core/embed/sec/rng/rng_strong.c:39) (**cverif-false-alarm**, ct-cross-group)
- `time_estimate_clock_cycles_ms`: `udiv r3, r3, r2` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/embed/sec/time_estimate/stm32/time_estimate.c:30) (**cverif-false-alarm**, ct-coarse-memory)
- `time_estimate_pbkdf2_ms`: `udiv r3, r3, r2` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/embed/sec/time_estimate/stm32/time_estimate.c:30) (**cverif-false-alarm**, ct-coarse-memory)
- `read_metadata`: not constant time (**cverif-false-alarm**, ct-cross-group)
- `write_metadata`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_set_metadata`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_pin_stretch_common`: the call to memzero may read secrets from memory (stored there by this function, or by a call it gave secrets to), and memzero is not checked as constant time for that (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga.c:626) (**cverif-false-alarm**, ct-cross-group)
- `wait_random`: not constant time (**declassified-by-design**, ct-randomness)
- `drbg_random8`: the condition of the branch `cbnz r4, 0xc05921c` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/random_delays/stm32/random_delays.c:90) (**declassified-by-design**, ct-randomness)
- `secure_aes_ecb_encrypt_hw`: the call to HAL_CRYP_Init may read secrets from memory (stored there by this function, or by a call it gave secrets to), and HAL_CRYP_Init is not checked as constant time for that (/reproducible-build/trezor-firmware/core/embed/sec/secure_aes/stm32u5/secure_aes.c:110) (**cverif-false-alarm**, ct-cross-group)
- `secure_aes_unpriv_encrypt`: the condition of the branch `beq 0xc059e6a` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/secure_aes/stm32u5/secure_aes_unpriv.c:127) (**cverif-false-alarm**, ct-coarse-memory)
- `tz_set_saes_unpriv`: the call to HAL_GTZC_TZSC_ConfigPeriphAttributes may read secrets from memory (stored there by this function, or by a call it gave secrets to), and HAL_GTZC_TZSC_ConfigPeriphAttributes is not checked as constant time for that (/reproducible-build/trezor-firmware/core/embed/sec/trustzone/stm32u5/tz_periph.c:40) (**cverif-false-alarm**, ct-cross-group)
- `tz_set_tamper_unpriv`: the call to HAL_GTZC_TZSC_ConfigPeriphAttributes may read secrets from memory (stored there by this function, or by a call it gave secrets to), and HAL_GTZC_TZSC_ConfigPeriphAttributes is not checked as constant time for that (/reproducible-build/trezor-firmware/core/embed/sec/trustzone/stm32u5/tz_periph.c:47) (**cverif-false-alarm**, ct-cross-group)
- `norcow_wipe`: argument 1 of the call to flash_area_erase depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:94) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_get`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_set`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_set_ex`: the condition of the branch `bls 0xc05a9e2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:399) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_delete`: `ldr r3, [sp, #20]` in an IT block is conditional on secrets and does not take the same time executed or not on the Cortex-M33 (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:175) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_update_bytes`: `ldr r3, [sp, #20]` in an IT block is conditional on secrets and does not take the same time executed or not on the Cortex-M33 (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:175) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_ptr`: argument 1 of the call to flash_area_get_address depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:80) (**cverif-false-alarm**, ct-coarse-memory)
- `find_item`: the condition of the branch `bne 0xc05a15c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:180) (**cverif-false-alarm**, ct-coarse-memory)
- `read_item`: the condition of the branch `bhi 0xc05a0e6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow_blockwise.h:138) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_delete_item`: the call to flash_unlock_write may read secrets from memory (stored there by this function, or by a call it gave secrets to), and flash_unlock_write is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow_blockwise.h:189) (**cverif-false-alarm**, ct-cross-group)
- `find_start_offset`: the condition of the branch `bne 0xc05a01e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:140) (**cverif-false-alarm**, ct-coarse-memory)
- `find_free_offset`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `storage_set_encrypted`: the condition of the branch `beq 0xc05b168` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:277) (**cverif-false-alarm**, ct-coarse-memory)
- `pin_get_fails`: the condition of the branch `cbz r7, 0xc05b5ae` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:1817) (**cverif-false-alarm**, ct-coarse-memory)
- `pin_logs_init`: the condition of the branch `beq 0xc05b790` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/pinlogs_blockwise.h:67) (**cverif-false-alarm**, ct-coarse-memory)
- `pin_fails_increase`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `auth_update`: the call to hmac_sha256 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and hmac_sha256 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:261) (**cverif-false-alarm**, ct-cross-group)
- `is_not_wipe_code`: the call to hmac_sha256 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and hmac_sha256 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:449) (**cverif-false-alarm**, ct-cross-group)
- `set_pin_time`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `unlock_time`: the condition of the branch `cbnz r4, 0xc05921c` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/random_delays/stm32/random_delays.c:90) (**declassified-by-design**, ct-randomness)
- `ui_progress_init`: the condition of the branch `cbz r0, 0xc05b9d2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:484) (**cverif-false-alarm**, ct-coarse-memory)
- `ui_progress`: the call to systick_ms may read secrets from memory (stored there by this function, or by a call it gave secrets to), and systick_ms is not checked as constant time for that (../sys/time/inc/sys/systick.h:95) (**cverif-false-alarm**, ct-cross-group)
- `ui_progress_finish`: the condition of the branch `cbz r3, 0xc05ac2c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:561) (**cverif-false-alarm**, ct-coarse-memory)
- `mcu_pin_stretch`: argument 2 of the call to pbkdf2_hmac_sha256_Init depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:648) (**cverif-false-alarm**, ct-explicit-bzero)
- `derive_kek_unlock`: the call to memzero may read secrets from memory (stored there by this function, or by a call it gave secrets to), and memzero is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:827) (**cverif-false-alarm**, ct-cross-group)
- `set_pin`: the call to memzero may read secrets from memory (stored there by this function, or by a call it gave secrets to), and memzero is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:760) (**cverif-false-alarm**, ct-cross-group)
- `aes_encrypt_key128`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:99) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt`: the condition of the branch `beq 0xc068186` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-encrypt-length)
- `memzero`: argument 1 (a pointer) of the call to explicit_bzero depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/memzero.c:55) (**cverif-false-alarm**, ct-explicit-bzero)
- `ECRYPT_encrypt_bytes`: `ldr r3, [sp, #16]` in an IT block is conditional on secrets and does not take the same time executed or not on the Cortex-M33 (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/chacha20poly1305/chacha_merged.c:164) (**spec-too-broad**, ct-chacha-counter)
- `rfc7539_init`: not constant time (**spec-too-broad**, ct-chacha-counter)
- `sha256_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Update`: the condition of the branch `beq 0xc06fb40` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:860) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Final`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:916) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Raw`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `hmac_sha256_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha256_Final`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha256`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `bn_cmov`: the condition of the branch `beq 0xc0a001c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:308) (**timing-leak**, ct-assert-branch)
- `bn_cnegate`: the condition of the branch `beq 0xc0a07b0` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:328) (**timing-leak**, ct-assert-branch)
- `bn_mult_k`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `bn_mod`: not constant time (**timing-leak**, ct-assert-branch)
- `bn_multiply`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:570) (**timing-leak**, ct-table-index)
- `bn_reduce`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `bn_fast_mod`: `umull r5, r8, r7, r5` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:787) (**cverif-false-alarm**, ct-umull-m33)
- `bn_addmod`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `sha3_512_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha3_Update`: the condition of the branch `blt 0xc0ae71a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha3.c:306) (**cverif-false-alarm**, ct-coarse-memory)
- `keccak_Final`: the condition of the branch `blt 0xc0ae82e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha3.c:380) (**cverif-false-alarm**, ct-coarse-memory)
- `keccak_512`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `aes_encrypt_key128`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:99) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt_key256`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:200) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt`: the condition of the branch `beq 0xc09e8b2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_decrypt_key256`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:510) (**timing-leak**, ct-aes-key-expansion)
- `aes_decrypt`: the condition of the branch `beq 0xc09eba4` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aescrypt.c:239) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_cbc_encrypt`: not constant time (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_cbc_decrypt`: not constant time (**spec-too-broad**, ct-aes-encrypt-length)
- `sha256_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Init_ex`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Update`: the condition of the branch `beq 0xc0ad67c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:860) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Final`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:916) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Raw`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha512_Update`: the condition of the branch `beq 0xc0addde` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:1174) (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Final`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:1228) (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Raw`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `memzero`: argument 1 (a pointer) of the call to explicit_bzero depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/memzero.c:55) (**cverif-false-alarm**, ct-explicit-bzero)
- `bn_multiply_reduce_step`: `umull r3, r9, r0, r3` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:650) (**cverif-false-alarm**, ct-umull-m33)
- `point_add`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `point_double`: the condition of the branch `cbz r0, 0xc0a4842` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:100) (**cverif-false-alarm**, ct-coarse-memory)
- `point_multiply`: the condition of the branch `beq 0xc0a51f2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:416) (**declassified-by-design**, ct-key-validity)
- `point_is_infinity`: the condition of the branch `cbz r0, 0xc0a47c6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:147) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_equal`: the condition of the branch `cbz r0, 0xc0a49b4` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:152) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_negative_of`: the condition of the branch `cbnz r0, 0xc0a49fa` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:159) (**cverif-false-alarm**, ct-coarse-memory)
- `scalar_multiply`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdh_multiply`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdsa_sign_digest`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdsa_get_public_key33`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdsa_get_public_key65`: not constant time (**declassified-by-design**, ct-key-validity)
- `ed25519_publickey`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ed25519_sign`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ed25519_sign_ext`: not constant time (**cverif-false-alarm**, ct-byte-helpers)
- `curve25519_scalarmult`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `curve25519_scalarmult_basepoint`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `ed25519_cosi_sign`: the condition of the branch `cbnz r0, 0xc0a960c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/ed25519.c:81) (**declassified-by-design**, ct-key-validity)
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
- `zkp_ecdsa_get_public_key33`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `zkp_ecdsa_get_public_key65`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `zkp_ecdsa_sign_digest`: argument 1 of the call to <indirect call> depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_ecdsa.c:255) (**cverif-false-alarm**, ct-indirect-callback)
- `zkp_ecdh_multiply`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_k_random`: the call to random_buffer may read secrets from memory (stored there by this function, or by a call it gave secrets to), and random_buffer is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/rand.h:38) (**declassified-by-design**, ct-randomness)
- `curve_to_jacobian`: not constant time (**timing-leak**, ct-table-index)
- `jacobian_to_curve`: not constant time (**timing-leak**, ct-table-index)
- `point_jacobian_add`: the condition of the branch `beq 0xc0a4db8` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:269) (**cverif-false-alarm**, ct-coarse-memory)
- `point_jacobian_double`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `tc_ecdh_multiply`: the condition of the branch `cbz r0, 0xc0a5ace` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:647) (**declassified-by-design**, ct-key-validity)
- `tc_ecdsa_sign_digest`: the condition of the branch `bne 0xc0a5538` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:712) (**declassified-by-design**, ct-key-validity)
- `tc_ecdsa_get_public_key33`: the condition of the branch `cbz r0, 0xc0a55b6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:796) (**declassified-by-design**, ct-key-validity)
- `tc_ecdsa_get_public_key65`: the condition of the branch `cbz r0, 0xc0a566e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:822) (**declassified-by-design**, ct-key-validity)
- `curve25519_scalar_product`: `umull r3, r5, r2, r3` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:98) (**cverif-false-alarm**, ct-umull-m33)
- `curve25519_mul`: `umull r1, r4, r2, r10` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:192) (**cverif-false-alarm**, ct-umull-m33)
- `curve25519_square`: `umull r2, r1, r3, r10` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:285) (**cverif-false-alarm**, ct-umull-m33)
- `curve25519_recip`: `umull r2, r1, r3, r9` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:359) (**cverif-false-alarm**, ct-umull-m33)
- `barrett_reduce256_modm`: `umull r3, r2, r3, r9` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:76) (**cverif-false-alarm**, ct-umull-m33)
- `mul256_modm`: `umull r6, r7, r8, lr` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:200) (**cverif-false-alarm**, ct-umull-m33)
- `expand256_modm`: the call to U8TO32_LE may read secrets from memory (stored there by this function, or by a call it gave secrets to), and U8TO32_LE is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:244) (**cverif-false-alarm**, ct-byte-helpers)
- `expand_raw256_modm`: argument 1 of the call to U8TO32_LE points to secret memory, and U8TO32_LE is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:293) (**cverif-false-alarm**, ct-byte-helpers)
- `contract256_modm`: argument 2 of the call to U32TO8_LE depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:326) (**cverif-false-alarm**, ct-byte-helpers)
- `ge25519_p1p1_to_full`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `ge25519_full_to_pniels`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `ge25519_double_p1p1`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `ge25519_double`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `ge25519_pnielsadd`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `ge25519_pack`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `ge25519_set_neutral`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ge25519_scalarmult`: argument 1 of the call to abs depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/ed25519-donna-impl-base.c:485) (**cverif-false-alarm**, ct-abs-call)
- `ge25519_scalarmult_base_wrapper`: not constant time (**cverif-false-alarm**, ct-abs-call)
- `curve25519_scalarmult_donna`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `ed25519_sign_ext_keccak`: not constant time (**cverif-false-alarm**, ct-byte-helpers)
- `update_k`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha3_process_block`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha3.c:246) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_ec_pubkey_serialize`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:274) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_ec_pubkey_create`: the call to secp256k1_memczero may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_memczero is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:624) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_context_randomize`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/ecmult_gen_impl.h:23) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_fe_impl_normalize_var`: the condition of the branch `beq 0xc0b157a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/field_10x26_impl.h:155) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_modinv32`: `smull r1, r0, r7, r9` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modinv32_impl.h:475) (**cverif-false-alarm**, ct-umull-m33)
- `secp256k1_modinv32_update_de_30`: `smull r4, r7, lr, r2` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modinv32_impl.h:429) (**cverif-false-alarm**, ct-umull-m33)
- `secp256k1_scalar_clear`: the call to secp256k1_memzero_explicit may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_memzero_explicit is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:258) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_scalar_set_b32`: argument 1 of the call to secp256k1_read_be32 points to secret memory, and secp256k1_read_be32 is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/scalar_8x32_impl.h:178) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_scalar_set_b32_seckey`: not constant time (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_scalar_get_b32`: argument 1 of the call to secp256k1_write_be32 points to secret memory, and secp256k1_write_be32 is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/scalar_8x32_impl.h:197) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_scalar_mul`: `umull r2, r4, r7, r0` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/scalar_8x32_impl.h:418) (**cverif-false-alarm**, ct-umull-m33)
- `secp256k1_scalar_split_lambda`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `secp256k1_scalar_mul_512`: `umull r3, r4, r3, r4` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/scalar_8x32_impl.h:553) (**cverif-false-alarm**, ct-umull-m33)
- `secp256k1_ge_set_gej`: the call to secp256k1_fe_sqr_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_sqr_inner is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/field_10x26_impl.h:1011) (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_gej_double`: the call to secp256k1_fe_mul_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_mul_inner is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/field_10x26_impl.h:1007) (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_gej_add_ge`: the call to secp256k1_fe_sqr_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_sqr_inner is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/field_10x26_impl.h:1011) (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_gej_rescale`: argument 2 of the call to secp256k1_fe_sqr_inner depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/field_10x26_impl.h:1011) (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_ecmult`: the condition of the branch `cbnz r0, 0xc0b7094` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/ecmult_impl.h:270) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_ecmult_const`: the condition of the branch `cbz r4, 0xc0b6ab2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/ecmult_const_impl.h:200) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_ecmult_gen`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/scalar_8x32_impl.h:120) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_sha256_write`: the condition of the branch `bls 0xc0b354c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/hash_impl.h:130) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_sha256_finalize`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_hmac_sha256_finalize`: the call to secp256k1_memzero_explicit may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_memzero_explicit is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:258) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_rfc6979_hmac_sha256_initialize`: argument 1 (a pointer) of the call to memcpy depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/hash_impl.h:133) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_sha256_initialize_tagged`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_pubkey_load`: the condition of the branch `bne 0xc0b542e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:242) (**declassified-by-design**, ct-libsecp-by-design)
- `nonce_function_rfc6979`: the condition of the branch `cbz r3, 0xc0b6680` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/hash_impl.h:255) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_ecdsa_sign_inner`: argument 3 of the call to <indirect call> points to secret memory, and <indirect call> is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:540) (**cverif-false-alarm**, ct-indirect-callback)
- `secp256k1_ec_pubkey_create_helper`: the call to secp256k1_memzero_explicit may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_memzero_explicit is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:258) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_ec_seckey_tweak_add_helper`: not constant time (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_ec_pubkey_tweak_add_helper`: the condition of the branch `cbz r3, 0xc0b7368` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:692) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_ecdh`: the call to secp256k1_memzero_explicit may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_memzero_explicit is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:258) (**cverif-false-alarm**, ct-byte-helpers)
- `ecdh_hash_function_sha256`: the call to secp256k1_memzero_explicit may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_memzero_explicit is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:258) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_ecdsa_recoverable_signature_serialize_compact`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/recovery/main_impl.h:65) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_ecdsa_sign_recoverable`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/recovery/main_impl.h:127) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_xonly_pubkey_serialize`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:50) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_xonly_pubkey_from_pubkey`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:105) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_keypair_create`: the call to secp256k1_memczero may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_memczero is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:208) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_keypair_sec`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:218) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_keypair_xonly_pub`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:241) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_keypair_xonly_tweak_add`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:263) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_extrakeys_ge_even_y`: the condition of the branch `beq 0xc0b5f16` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:92) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_keypair_load`: the condition of the branch `cbnz r0, 0xc0b54aa` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:169) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_schnorrsig_sign32`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `nonce_function_bip340`: the call to secp256k1_memzero_explicit may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_memzero_explicit is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:258) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_schnorrsig_challenge`: not constant time (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_schnorrsig_sign_internal`: the condition of the branch `cbnz r3, 0xc0b7a3a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/schnorrsig/main_impl.h:148) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_context_writable_randomize`: the call to random_buffer may read secrets from memory (stored there by this function, or by a call it gave secrets to), and random_buffer is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_context.c:46) (**declassified-by-design**, ct-randomness)
- `zkp_bip340_get_public_key`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `zkp_bip340_sign_digest`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `zkp_bip340_tweak_private_key`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://data.trezor.io/firmware/t3b1/trezor-t3b1-2.13.1.bin`, sha256 `993b7d195637878d368478b2650f59933262cd923364f49aec26244a8a0d96dd` |
| fingerprint | the header's fingerprint `79f09b5dca28240ed4b302ce010822e9152d621219ad335c41ddfcfebffd625f` is the one the vendor's release metadata gives |
| header | the signed header's code hashes match the code |
| source | https://github.com/trezor/trezor-firmware.git, tag `core/v2.13.1`, commit `4289e23b317e98ab6a5e8237723e0cd57f44934c` (the commit the vendor's release metadata names) |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `0c48d626ca4b5624b191e62a9b6d3efac71f41431bddfdf930ebc7f197b1b997`) |
| bundle | 307 translation units linked into the firmware (parts: kernel, firmware) (from the link map the build wrote); 15 linked inputs without C source (Rust, toolchain libraries, embedded binaries) |
| toolchain | arm-none-eabi-gcc (Arm GNU Toolchain 13.3.Rel1 (Build arm-13.24)) 13.3.1 20240614; arm-none-eabi-gcc (Arm GNU Toolchain 13.3.Rel1 (Build arm-13.24)) 13.3.1 20240614 |
| extract | code at 0xc050600, 1395712 bytes; every published byte is in a section of the ELF verified |
| verify | cverif on the published bytes, 15 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link maps. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | header | initialised data | other | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| C | 374200 | 0 | 0 | 517 | 0 | 163877 | 538594 | 38.5% |
| Rust | 163968 | 0 | 0 | 228 | 0 | 251032 | 415228 | 29.7% |
| MicroPython frozen bytecode (generated C) | 0 | 0 | 0 | 0 | 0 | 348604 | 348604 | 24.9% |
| embedded binary .bootloader | 0 | 0 | 0 | 0 | 79312 | 0 | 79312 | 5.7% |
| Rust compiler_builtins (toolchain) | 5788 | 0 | 0 | 0 | 0 | 257 | 6045 | 0.4% |
| assembly | 3284 | 0 | 1060 | 0 | 0 | 0 | 4344 | 0.3% |
| linker fill | 0 | 4311 | 0 | 0 | 0 | 0 | 4311 | 0.3% |
| embedded binary .vendorheader | 0 | 0 | 512 | 0 | 0 | 0 | 512 | 0.0% |
| toolchain libraries (newlib, libgcc) | 298 | 0 | 0 | 0 | 0 | 0 | 298 | 0.0% |
| total |  |  |  |  |  |  | 1397248 | |

Binaries embedded in the image (the published bytes):

- `.vendorheader` at 0xc050000, 512 bytes, sha256 `85b9108d2884da3e5d0a9dcaa5a4ecd5d4c5a43a80928175680667e9dac4fd7f`; a `TRZV` image
- `.bootloader` at 0xc191928, 79312 bytes, sha256 `3528b26f51cd822175de0b556f8d7a05b93a1acd30cf6e98cb8e7c4681915ad0`; raw deflate of 131072 bytes, sha256 `92e0c8e10f1093e9be65cbb21c520d0643076ebc426cd36b67a822a84ec19db1`; a `TRZB` image version 2.1.18
