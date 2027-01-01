# trezor/t3b1 2.13.1

Verified on 2027-01-02 with cverif 0.2.11.

## Result

| | |
|---|---|
| functions | 2015 proved, 132 bounded, 1 mismatch, 41 inconclusive, 9 unsupported |
| code bytes proved | 1020570 of 1381353 (73.9%) |
| source statements and branches proved | 33179 of 39151 (84.7%) |
| initialised data | 7798 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 1 real-difference.

- `init_linker_sections` at 0xc064374: binary reads 4 byte(s) of the volatile object at 0x30034ad0 (instruction at 0xc06437c) where the source does not (**real-difference**, init-linker-canary)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/trezor-storage.ct`, `ct/trezor-se.ct` (69 marks placed; 30 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 2 bounded, 29 inconclusive, 121 proved, 259 violation.

- `mpu_reconfig`: the condition of the branch `beq 0xc064988` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/mpu/stm32u5/mpu.c:449) (**cverif-false-alarm**, ct-global-store)
- `mpu_restore`: not constant time (**cverif-false-alarm**, ct-global-store)
- `mpu_set_active_applet`: the condition of the branch `beq 0xc06485a` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/mpu/stm32u5/mpu.c:333) (**cverif-false-alarm**, ct-global-store)
- `systick_us`: the condition of the branch `cbz r3, 0xc06695c` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/time/stm32/systick.c:147) (**cverif-false-alarm**, ct-global-store)
- `systick_us_to_cycles`: `umull r0, r3, r2, r0` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/embed/sys/time/stm32/systick.c:135) (**cverif-false-alarm**, ct-global-store)
- `systick_delay_ms`: not constant time (**cverif-false-alarm**, ct-global-store)
- `systick_delay_us`: `umull r5, r7, r4, r0` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/embed/sys/time/stm32/systick.c:135) (**cverif-false-alarm**, ct-global-store)
- `systask_set_mpu`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/task/stm32/systask.c:222) (**cverif-false-alarm**, ct-global-store)
- `systask_push_data`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/task/stm32/systask.c:230) (**cverif-false-alarm**, ct-global-store)
- `systask_push_call`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/task/stm32/systask.c:259) (**cverif-false-alarm**, ct-global-store)
- `systask_invoke_callback`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/task/stm32/systask.c:310) (**cverif-false-alarm**, ct-global-store)
- `wait_random`: not constant time (**declassified-by-design**, ct-randomness)
- `secure_aes_ecb_encrypt_hw`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-coarse-memory)
- `rng_fill_buffer`: not constant time (**declassified-by-design**, ct-randomness)
- `rng_fill_buffer_strong`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `HAL_CRYP_DeInit`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_cryp.c:568) (**cverif-false-alarm**, ct-coarse-memory)
- `HAL_CRYP_Encrypt`: the condition of the branch `beq 0xc05dee8` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_cryp.c:1362) (**cverif-false-alarm**, ct-coarse-memory)
- `HAL_FLASHEx_Erase`: the condition of the branch `beq 0xc05f4b6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_flash_ex.c:190) (**cverif-false-alarm**, ct-global-store)
- `FLASH_PageErase`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_flash_ex.c:934) (**cverif-false-alarm**, ct-global-store)
- `HAL_FLASH_Program`: the condition of the branch `beq 0xc05f29c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_flash.c:171) (**cverif-false-alarm**, ct-global-store)
- `FLASH_WaitForLastOperation`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_flash.c:636) (**cverif-false-alarm**, ct-global-store)
- `storage_wipe`: the condition of the branch `bne 0xc05b55c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:921) (**cverif-false-alarm**, ct-global-store)
- `storage_pin_fails_increase`: the condition of the branch `bne 0xc05b848` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:982) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_read_sec`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_random_buffer`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `optiga_pin_init`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `optiga_pin_init_time`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_pin_stretch_cmac_ecdh`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `optiga_pin_stretch_cmac_ecdh_time`: `udiv r3, r3, r2` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/embed/sec/time_estimate/stm32/time_estimate.c:30) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_pin_set`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `optiga_pin_set_time`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_pin_verify`: the condition of the branch `beq 0xc058e96` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga.c:990) (**declassified-by-design**, ct-pin-verdict)
- `bn_cmov`: the condition of the branch `beq 0xc068830` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:308) (**timing-leak**, ct-assert-branch)
- `bn_mod`: not constant time, memzero checked separately for public argument values and this caller's memory (**timing-leak**, ct-assert-branch)
- `bn_reduce`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `sha256_Update`: the condition of the branch `beq 0xc06fb8a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:854) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Final`: the condition of the branch `beq 0xc06fc7e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:913) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Raw`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-coarse-memory)
- `flash_get_address`: the condition of the branch `bhi 0xc063f7e` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/flash/stm32u5/flash.c:92) (**cverif-false-alarm**, ct-coarse-memory)
- `flash_sector_erase`: the condition of the branch `bls 0xc064090` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/flash/stm32u5/flash.c:132) (**cverif-false-alarm**, ct-coarse-memory)
- `flash_write_block`: the condition of the branch `bne 0xc0641cc` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/flash/stm32u5/flash.c:181) (**cverif-false-alarm**, ct-coarse-memory)
- `flash_area_get_address`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/flash_area.c:66) (**cverif-false-alarm**, ct-coarse-memory)
- `flash_area_write_block`: the condition of the branch `bne 0xc063d4a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/flash_area.c:129) (**cverif-false-alarm**, ct-coarse-memory)
- `flash_area_erase`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `flash_area_erase_bulk`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/flash_area.c:261) (**cverif-false-alarm**, ct-coarse-memory)
- `memzero`: argument 1 (a pointer) of the call to explicit_bzero depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/memzero.c:55) (**cverif-false-alarm**, ct-explicit-bzero)
- `optiga_parse_metadata`: the condition of the branch `bhi 0xc0574b8` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_metadata.c:75) (**cverif-false-alarm**, ct-coarse-memory)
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
- `hmac_sha256_Init`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha256_Update`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `hmac_sha256_Final`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha256`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `hmac_sha256_prepare`: argument 2 (a pointer) of the call to memcpy depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/hmac.c:81) (**cverif-false-alarm**, ct-explicit-bzero)
- `operation_add_time`: `udiv r4, r4, r6` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:75) (**cverif-false-alarm**, ct-coarse-memory)
- `process_output_fixedlen`: the condition of the branch `bls 0xc05676c` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:101) (**cverif-false-alarm**, ct-coarse-memory)
- `process_output_varlen`: the condition of the branch `bls 0xc05676c` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:101) (**cverif-false-alarm**, ct-coarse-memory)
- `write_uint16`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:160) (**cverif-false-alarm**, ct-coarse-memory)
- `write_prefixed_data`: argument 1 (a pointer) of the call to memcpy depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:170) (**cverif-false-alarm**, ct-coarse-memory)
- `i2c_bus_submit`: the condition of the branch `cbnz r3, 0xc0637fe` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/i2c_bus/stm32u5/i2c_bus.c:547) (**cverif-false-alarm**, ct-global-store)
- `i2c_packet_wait`: the condition of the branch `beq 0xc063792` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/i2c_bus/stm32u5/i2c_bus.c:426) (**cverif-false-alarm**, ct-global-store)
- `aes_encrypt_key128`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:99) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt`: the condition of the branch `beq 0xc068186` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_ecb_encrypt`: the condition of the branch `bge 0xc06789e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aes_modes.c:141) (**cverif-false-alarm**, ct-coarse-memory)
- `aes_ctr_crypt`: the condition of the branch `bge 0xc06791a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aes_modes.c:880) (**cverif-false-alarm**, ct-coarse-memory)
- `aes_ccm_encrypt`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesccm.c:262) (**cverif-false-alarm**, ct-coarse-memory)
- `aes_ccm_decrypt`: the condition of the branch `bcc 0xc06809c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesccm.c:286) (**cverif-false-alarm**, ct-coarse-memory)
- `calc_crc`: the condition of the branch `bne 0xc05766c` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_transport.c:189) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_i2c_write`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_send_ack`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_read`: the condition of the branch `bpl 0xc057926` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_transport.c:462) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_transceive`: the condition of the branch `bne 0xc0579e6` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_transport.c:356) (**cverif-false-alarm**, ct-coarse-memory)
- `increment_seq`: the condition of the branch `cbnz r3, 0xc0576f6` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_transport.c:661) (**cverif-false-alarm**, ct-coarse-memory)
- `expand_message_xmd_sha256`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `hash_to_curve_p256`: not constant time, memzero checked separately for public argument values and this caller's memory (**timing-leak**, ct-sswu-legendre)
- `hash_to_curve_optiga`: not constant time, memzero checked separately for public argument values and this caller's memory (**timing-leak**, ct-sswu-legendre)
- `time_estimate_clock_cycles_ms`: `udiv r3, r3, r2` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/embed/sec/time_estimate/stm32/time_estimate.c:30) (**cverif-false-alarm**, ct-coarse-memory)
- `time_estimate_pbkdf2_ms`: `udiv r3, r3, r2` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/embed/sec/time_estimate/stm32/time_estimate.c:30) (**cverif-false-alarm**, ct-coarse-memory)
- `read_metadata`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `write_metadata`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_set_metadata`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_pin_stretch_common`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `systimer_set`: the condition of the branch `cbz r0, 0xc066b0c` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/time/stm32/systimer.c:83) (**cverif-false-alarm**, ct-global-store)
- `systimer_unset`: the condition of the branch `cbz r0, 0xc066b0c` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/time/stm32/systimer.c:83) (**cverif-false-alarm**, ct-global-store)
- `ECRYPT_encrypt_bytes`: `ldr r3, [sp, #16]` in an IT block is conditional on secrets and does not take the same time executed or not on the Cortex-M33 (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/chacha20poly1305/chacha_merged.c:164) (**spec-too-broad**, ct-chacha-counter)
- `ECRYPT_keystream_bytes`: not constant time (**spec-too-broad**, ct-chacha-counter)
- `poly1305_update`: the condition of the branch `cbz r3, 0xc06b452` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/chacha20poly1305/poly1305-donna.c:11) (**cverif-false-alarm**, ct-coarse-memory)
- `poly1305_finish`: the condition of the branch `cbz r3, 0xc06b2a6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/chacha20poly1305/poly1305-donna-32.h:142) (**cverif-false-alarm**, ct-coarse-memory)
- `chacha20poly1305_encrypt`: not constant time (**spec-too-broad**, ct-chacha-counter)
- `chacha_drbg_generate`: not constant time (**spec-too-broad**, ct-chacha-counter)
- `chacha_drbg_reseed`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-coarse-memory)
- `drbg_random8`: the condition of the branch `cbnz r4, 0xc05921c` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/random_delays/stm32/random_delays.c:90) (**declassified-by-design**, ct-randomness)
- `secure_aes_unpriv_encrypt`: the condition of the branch `beq 0xc059e6a` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/secure_aes/stm32u5/secure_aes_unpriv.c:127) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_wipe`: the condition of the branch `cbnz r3, 0xc05a660` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:292) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_get`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_set`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_set_ex`: `ldr r3, [sp, #20]` in an IT block is conditional on secrets and does not take the same time executed or not on the Cortex-M33 (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:175) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_delete`: `ldr r3, [sp, #20]` in an IT block is conditional on secrets and does not take the same time executed or not on the Cortex-M33 (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:175) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_update_bytes`: `ldr r3, [sp, #20]` in an IT block is conditional on secrets and does not take the same time executed or not on the Cortex-M33 (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:175) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_ptr`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `find_item`: `ldr r3, [sp, #20]` in an IT block is conditional on secrets and does not take the same time executed or not on the Cortex-M33 (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:175) (**cverif-false-alarm**, ct-coarse-memory)
- `read_item`: the condition of the branch `bhi 0xc05a0e6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow_blockwise.h:138) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_delete_item`: the condition of the branch `bcc 0xc05a40a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow_blockwise.h:191) (**cverif-false-alarm**, ct-coarse-memory)
- `find_start_offset`: the condition of the branch `bne 0xc05a01e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:140) (**cverif-false-alarm**, ct-coarse-memory)
- `find_free_offset`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `rfc7539_init`: not constant time (**spec-too-broad**, ct-chacha-counter)
- `rfc7539_auth`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `rfc7539_finish`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `pbkdf2_hmac_sha256_Init`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `pbkdf2_hmac_sha256_Update`: the condition of the branch `bcc 0xc06f746` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/pbkdf2.c:60) (**cverif-false-alarm**, ct-coarse-memory)
- `storage_set_encrypted`: the condition of the branch `beq 0xc05b168` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:277) (**cverif-false-alarm**, ct-coarse-memory)
- `pin_get_fails`: the condition of the branch `cbnz r4, 0xc05921c` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/random_delays/stm32/random_delays.c:90) (**cverif-false-alarm**, ct-coarse-memory)
- `pin_logs_init`: the condition of the branch `cbnz r4, 0xc05921c` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/random_delays/stm32/random_delays.c:90) (**cverif-false-alarm**, ct-coarse-memory)
- `pin_fails_increase`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `auth_update`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `is_not_wipe_code`: the condition of the branch `beq 0xc05bd46` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:451) (**declassified-by-design**, ct-pin-verdict)
- `set_pin_time`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `unlock_time`: the condition of the branch `cbnz r4, 0xc05921c` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/random_delays/stm32/random_delays.c:90) (**declassified-by-design**, ct-randomness)
- `ui_progress_init`: the condition of the branch `cbz r0, 0xc05b9d2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:484) (**cverif-false-alarm**, ct-coarse-memory)
- `ui_progress`: the condition of the branch `beq 0xc05ad62` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:515) (**cverif-false-alarm**, ct-global-store)
- `ui_progress_finish`: the condition of the branch `cbz r3, 0xc05ac2c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:561) (**cverif-false-alarm**, ct-coarse-memory)
- `mcu_pin_stretch`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `derive_kek_unlock`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `set_pin`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `CRYP_AESGCM_Process`: the condition of the branch `bne 0xc05dbe0` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_cryp.c:3614) (**cverif-false-alarm**, ct-coarse-memory)
- `CRYP_AESCCM_Process`: the condition of the branch `bne 0xc05d9ec` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_cryp.c:4276) (**cverif-false-alarm**, ct-coarse-memory)
- `CRYP_AES_ProcessData`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_cryp.c:3391) (**cverif-false-alarm**, ct-coarse-memory)
- `CRYP_WaitOnCCFlag`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_cryp.c:5646) (**cverif-false-alarm**, ct-coarse-memory)
- `FLASH_Program_QuadWord`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_flash.c:702) (**cverif-false-alarm**, ct-global-store)
- `FLASH_Program_Burst`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_flash.c:742) (**cverif-false-alarm**, ct-global-store)
- `FLASH_MassErase`: `ldr r2, [r3]` in an IT block is conditional on secrets and does not take the same time executed or not on the Cortex-M33 (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_flash_ex.c:901) (**cverif-false-alarm**, ct-coarse-memory)
- `i2c_bus_ptr_valid`: the condition of the branch `bcc 0xc0633e6` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/i2c_bus/stm32u5/i2c_bus.c:210) (**cverif-false-alarm**, ct-global-store)
- `i2c_bus_head_continue`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/i2c_bus/stm32u5/i2c_bus.c:638) (**cverif-false-alarm**, ct-global-store)
- `get_sector_and_offset`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/flash_area.c:45) (**cverif-false-alarm**, ct-coarse-memory)
- `rng_get_u32`: the condition of the branch `bne 0xc064a84` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/rng/stm32/rng.c:58) (**declassified-by-design**, ct-randomness)
- `cbc_mac_update`: the condition of the branch `bne 0xc067ca4` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesccm.c:56) (**cverif-false-alarm**, ct-coarse-memory)
- `cbc_mac_update_zero_padding`: the condition of the branch `cbnz r3, 0xc067d66` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesccm.c:131) (**cverif-false-alarm**, ct-coarse-memory)
- `cbc_mac_final`: the condition of the branch `cbnz r5, 0xc067edc` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesccm.c:143) (**cverif-false-alarm**, ct-coarse-memory)
- `aes_ccm_init`: the condition of the branch `bne 0xc067db6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesccm.c:181) (**cverif-false-alarm**, ct-coarse-memory)
- `bn_multiply_reduce_step`: `umull r3, r9, r0, r3` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:650) (**cverif-false-alarm**, ct-umull-m33)
- `poly1305_blocks`: `umull r3, r12, r7, r3` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/chacha20poly1305/poly1305-donna-32.h:107) (**cverif-false-alarm**, ct-umull-m33)
- `chacha_drbg_update`: not constant time, memzero checked separately for public argument values and this caller's memory (**spec-too-broad**, ct-chacha-counter)
- `secp256k1_ec_pubkey_serialize`: the call to secp256k1_fe_impl_normalize_var may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_impl_normalize_var is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/eckey_impl.h:41) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_ec_pubkey_create`: the call to secp256k1_ge_to_bytes may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_ge_to_bytes is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:247) (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_context_randomize`: the condition of the branch `cbnz r4, 0xc0b82ba` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:757) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_context_writable_randomize`: not constant time (**declassified-by-design**, ct-randomness)
- `bn_cmov`: the condition of the branch `beq 0xc0a001c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:308) (**timing-leak**, ct-assert-branch)
- `bn_cnegate`: the condition of the branch `beq 0xc0a07b0` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:328) (**timing-leak**, ct-assert-branch)
- `bn_mult_k`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `bn_mod`: not constant time (**timing-leak**, ct-assert-branch)
- `bn_multiply`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:570) (**timing-leak**, ct-table-index)
- `bn_reduce`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `bn_fast_mod`: `umull r5, r8, r7, r5` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:787) (**cverif-false-alarm**, ct-umull-m33)
- `bn_addmod`: not constant time (**cverif-false-alarm**, ct-umull-m33)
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
- `ed25519_publickey_ext`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `ed25519_sign`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ed25519_sign_ext`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `curve25519_scalarmult`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `curve25519_scalarmult_basepoint`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `ed25519_cosi_sign`: the condition of the branch `cbnz r0, 0xc0a960c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/ed25519.c:81) (**declassified-by-design**, ct-key-validity)
- `aes_encrypt_key128`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:99) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt_key192`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:148) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt_key256`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:200) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt`: the condition of the branch `beq 0xc09e8b2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_decrypt_key128`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:324) (**timing-leak**, ct-aes-key-expansion)
- `aes_decrypt_key192`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:410) (**timing-leak**, ct-aes-key-expansion)
- `aes_decrypt_key256`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:510) (**timing-leak**, ct-aes-key-expansion)
- `aes_decrypt`: the condition of the branch `beq 0xc09eba4` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aescrypt.c:239) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_cbc_encrypt`: argument 3 of the call to aes_encrypt points to secret memory, and aes_encrypt is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aes_modes.c:336) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_cbc_decrypt`: argument 3 of the call to aes_decrypt points to secret memory, and aes_decrypt is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aes_modes.c:432) (**spec-too-broad**, ct-aes-encrypt-length)
- `bn_multiply_reduce_step`: `umull r3, r9, r0, r3` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:650) (**cverif-false-alarm**, ct-umull-m33)
- `ed25519_publickey_keccak`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ed25519_sign_keccak`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `zkp_ecdsa_get_public_key33`: not constant time (**declassified-by-design**, ct-key-validity)
- `zkp_ecdsa_get_public_key65`: not constant time (**declassified-by-design**, ct-key-validity)
- `zkp_ecdsa_sign_digest`: argument 1 of the call to <indirect call> depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_ecdsa.c:255) (**cverif-false-alarm**, ct-indirect-callback)
- `zkp_ecdh_multiply`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_k_random`: the condition of the branch `bne 0xc0a46d8` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:184) (**declassified-by-design**, ct-randomness)
- `curve_to_jacobian`: not constant time (**timing-leak**, ct-table-index)
- `jacobian_to_curve`: not constant time (**timing-leak**, ct-table-index)
- `point_jacobian_add`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `point_jacobian_double`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `tc_ecdh_multiply`: the condition of the branch `cbz r0, 0xc0a5ace` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:647) (**declassified-by-design**, ct-key-validity)
- `tc_ecdsa_sign_digest`: the condition of the branch `bne 0xc0a5546` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:698) (**declassified-by-design**, ct-key-validity)
- `tc_ecdsa_get_public_key33`: the condition of the branch `cbz r0, 0xc0a55b6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:796) (**declassified-by-design**, ct-key-validity)
- `tc_ecdsa_get_public_key65`: the condition of the branch `cbz r0, 0xc0a566e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:822) (**declassified-by-design**, ct-key-validity)
- `curve25519_scalar_product`: `umull r3, r5, r2, r3` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:98) (**cverif-false-alarm**, ct-umull-m33)
- `curve25519_mul`: `umull r1, r4, r2, r10` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:192) (**cverif-false-alarm**, ct-umull-m33)
- `curve25519_square`: `umull r2, r1, r3, r10` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:285) (**cverif-false-alarm**, ct-umull-m33)
- `curve25519_recip`: `umull r2, r1, r3, r9` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:359) (**cverif-false-alarm**, ct-umull-m33)
- `barrett_reduce256_modm`: `umull r3, r2, r3, r9` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:76) (**cverif-false-alarm**, ct-umull-m33)
- `mul256_modm`: `umull r6, r7, r8, lr` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:200) (**cverif-false-alarm**, ct-umull-m33)
- `expand256_modm`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `ge25519_p1p1_to_partial`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `ge25519_p1p1_to_full`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `ge25519_full_to_pniels`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `ge25519_double_p1p1`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `ge25519_pnielsadd_p1p1`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `ge25519_double_partial`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `ge25519_double`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `ge25519_pnielsadd`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `ge25519_pack`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `ge25519_scalarmult`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `ge25519_scalarmult_base_wrapper`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `curve25519_scalarmult_donna`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `ed25519_sign_ext_keccak`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_callback_call`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:93) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_pubkey_load`: the call to secp256k1_ge_from_storage may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_ge_from_storage is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/group_impl.h:994) (**declassified-by-design**, ct-libsecp-by-design)
- `nonce_function_rfc6979`: the call to secp256k1_scalar_set_b32 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_scalar_set_b32 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:486) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_ecdsa_sign_inner`: argument 2 of the call to secp256k1_scalar_set_b32_seckey points to secret memory, and secp256k1_scalar_set_b32_seckey is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:535) (**cverif-false-alarm**, ct-indirect-callback)
- `secp256k1_ec_pubkey_create_helper`: argument 2 of the call to secp256k1_scalar_set_b32_seckey points to secret memory, and secp256k1_scalar_set_b32_seckey is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:603) (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_ec_seckey_tweak_add_helper`: argument 2 of the call to secp256k1_scalar_set_b32 points to secret memory, and secp256k1_scalar_set_b32 is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:666) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_ec_pubkey_tweak_add_helper`: argument 2 of the call to secp256k1_scalar_set_b32 points to secret memory, and secp256k1_scalar_set_b32 is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:691) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_ecdh`: argument 2 of the call to secp256k1_scalar_set_b32 points to secret memory, and secp256k1_scalar_set_b32 is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/ecdh/main_impl.h:49) (**cverif-false-alarm**, ct-indirect-callback)
- `secp256k1_ecdsa_recoverable_signature_serialize_compact`: the call to secp256k1_scalar_get_b32 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_scalar_get_b32 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/recovery/main_impl.h:69) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_ecdsa_sign_recoverable`: the condition of the branch `cbnz r7, 0xc0b8538` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/recovery/main_impl.h:127) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_xonly_pubkey_serialize`: the call to secp256k1_fe_impl_get_b32 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_impl_get_b32 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:55) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_xonly_pubkey_from_pubkey`: the call to secp256k1_ge_to_bytes may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_ge_to_bytes is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:247) (**cverif-false-alarm**, ct-path-constant)
- `secp256k1_keypair_create`: the call to secp256k1_scalar_get_b32 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_scalar_get_b32 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:157) (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_keypair_sec`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_keypair_xonly_pub`: the call to secp256k1_ge_to_bytes may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_ge_to_bytes is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:247) (**cverif-false-alarm**, ct-path-constant)
- `secp256k1_keypair_xonly_tweak_add`: the call to secp256k1_scalar_negate may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_scalar_negate is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:270) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_extrakeys_ge_even_y`: the condition of the branch `beq 0xc0b5f16` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:92) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_keypair_load`: argument 2 of the call to secp256k1_scalar_set_b32_seckey points to secret memory, and secp256k1_scalar_set_b32_seckey is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:165) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_schnorrsig_sign32`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `nonce_function_bip340`: the condition of the branch `bne 0xc0b0cde` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:275) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_schnorrsig_challenge`: the call to secp256k1_scalar_set_b32 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_scalar_set_b32 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/schnorrsig/main_impl.h:132) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_schnorrsig_sign_internal`: the condition of the branch `cbnz r3, 0xc0b7a3a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/schnorrsig/main_impl.h:148) (**cverif-false-alarm**, ct-coarse-memory)
- `zkp_bip340_get_public_key`: not constant time (**declassified-by-design**, ct-key-validity)
- `zkp_bip340_sign_digest`: not constant time (**declassified-by-design**, ct-key-validity)
- `zkp_bip340_tweak_private_key`: not constant time (**declassified-by-design**, ct-key-validity)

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
| verify | cverif on the published bytes, 2 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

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
