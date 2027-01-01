# trezor/t3t1 2.13.1

Verified on 2027-01-02 with cverif 0.2.11.

## Result

| | |
|---|---|
| functions | 2248 proved, 157 bounded, 1 mismatch, 44 inconclusive, 9 unsupported |
| code bytes proved | 1065848 of 1564520 (68.1%) |
| source statements and branches proved | 37603 of 43840 (85.8%) |
| initialised data | 7931 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm. Analysis: [findings.md](findings.md).

Verdicts: 1 real-difference.

- `init_linker_sections` at 0xc068dc0: binary reads 4 byte(s) of the volatile object at 0x30034eb8 (instruction at 0xc068dc8) where the source does not (**real-difference**, init-linker-canary)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/trezor-storage.ct`, `ct/trezor-se.ct` (69 marks placed; 30 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 2 bounded, 29 inconclusive, 121 proved, 259 violation.

- `mpu_reconfig`: the condition of the branch `beq 0xc0693d4` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/mpu/stm32u5/mpu.c:449) (**cverif-false-alarm**, ct-global-store)
- `mpu_restore`: not constant time (**cverif-false-alarm**, ct-global-store)
- `mpu_set_active_applet`: the condition of the branch `beq 0xc0692a6` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/mpu/stm32u5/mpu.c:333) (**cverif-false-alarm**, ct-global-store)
- `systick_us`: the condition of the branch `cbz r3, 0xc06b3ac` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/time/stm32/systick.c:147) (**cverif-false-alarm**, ct-global-store)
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
- `HAL_CRYP_Encrypt`: the condition of the branch `beq 0xc061340` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_cryp.c:1362) (**cverif-false-alarm**, ct-coarse-memory)
- `HAL_FLASHEx_Erase`: the condition of the branch `beq 0xc06276a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_flash_ex.c:190) (**cverif-false-alarm**, ct-global-store)
- `FLASH_PageErase`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_flash_ex.c:934) (**cverif-false-alarm**, ct-global-store)
- `HAL_FLASH_Program`: the condition of the branch `beq 0xc062550` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_flash.c:171) (**cverif-false-alarm**, ct-global-store)
- `FLASH_WaitForLastOperation`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_flash.c:636) (**cverif-false-alarm**, ct-global-store)
- `storage_wipe`: the condition of the branch `bne 0xc05e8e0` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:921) (**cverif-false-alarm**, ct-global-store)
- `storage_pin_fails_increase`: the condition of the branch `bne 0xc05ebcc` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:982) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_read_sec`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_random_buffer`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `optiga_pin_init`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `optiga_pin_init_time`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_pin_stretch_cmac_ecdh`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `optiga_pin_stretch_cmac_ecdh_time`: `udiv r3, r3, r2` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/embed/sec/time_estimate/stm32/time_estimate.c:30) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_pin_set`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `optiga_pin_set_time`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_pin_verify`: the condition of the branch `beq 0xc05c216` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga.c:990) (**declassified-by-design**, ct-pin-verdict)
- `bn_cmov`: the condition of the branch `beq 0xc06d280` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:308) (**timing-leak**, ct-assert-branch)
- `bn_mod`: not constant time, memzero checked separately for public argument values and this caller's memory (**timing-leak**, ct-assert-branch)
- `bn_reduce`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `sha256_Update`: the condition of the branch `beq 0xc0745da` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:854) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Final`: the condition of the branch `beq 0xc0746ce` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:913) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Raw`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-coarse-memory)
- `i2c_bus_submit`: the condition of the branch `cbnz r3, 0xc0682da` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/i2c_bus/stm32u5/i2c_bus.c:547) (**cverif-false-alarm**, ct-global-store)
- `i2c_packet_wait`: the condition of the branch `beq 0xc06826e` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/i2c_bus/stm32u5/i2c_bus.c:426) (**cverif-false-alarm**, ct-global-store)
- `flash_get_address`: the condition of the branch `bhi 0xc0689ca` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/flash/stm32u5/flash.c:92) (**cverif-false-alarm**, ct-coarse-memory)
- `flash_sector_erase`: the condition of the branch `bls 0xc068adc` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/flash/stm32u5/flash.c:132) (**cverif-false-alarm**, ct-coarse-memory)
- `flash_write_block`: the condition of the branch `bne 0xc068c18` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/flash/stm32u5/flash.c:181) (**cverif-false-alarm**, ct-coarse-memory)
- `flash_area_get_address`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/flash_area.c:66) (**cverif-false-alarm**, ct-coarse-memory)
- `flash_area_write_block`: the condition of the branch `bne 0xc068796` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/flash_area.c:129) (**cverif-false-alarm**, ct-coarse-memory)
- `flash_area_erase`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `flash_area_erase_bulk`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/flash_area.c:261) (**cverif-false-alarm**, ct-coarse-memory)
- `memzero`: argument 1 (a pointer) of the call to explicit_bzero depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/memzero.c:55) (**cverif-false-alarm**, ct-explicit-bzero)
- `optiga_parse_metadata`: the condition of the branch `bhi 0xc05a6d0` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_metadata.c:75) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_serialize_metadata`: the condition of the branch `cbz r2, 0xc05a7ce` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_metadata.c:132) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_compare_metadata`: the condition of the branch `cbnz r1, 0xc05a830` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_metadata.c:168) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_get_error_code`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_get_data_object`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_set_data_object`: the condition of the branch `bhi 0xc059cb0` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:256) (**cverif-false-alarm**, ct-coarse-memory)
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
- `optiga_clear_all_auto_states`: the condition of the branch `bge 0xc05a608` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:940) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_reset_counter`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_execute_command`: the condition of the branch `cbnz r0, 0xc05aff8` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_transport.c:678) (**cverif-false-alarm**, ct-coarse-memory)
- `hmac_sha256_Init`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha256_Update`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `hmac_sha256_Final`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha256`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `hmac_sha256_prepare`: argument 2 (a pointer) of the call to memcpy depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/hmac.c:81) (**cverif-false-alarm**, ct-explicit-bzero)
- `operation_add_time`: `udiv r4, r4, r6` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:75) (**cverif-false-alarm**, ct-coarse-memory)
- `process_output_fixedlen`: the condition of the branch `bls 0xc059984` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:101) (**cverif-false-alarm**, ct-coarse-memory)
- `process_output_varlen`: the condition of the branch `bls 0xc059984` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:101) (**cverif-false-alarm**, ct-coarse-memory)
- `write_uint16`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:160) (**cverif-false-alarm**, ct-coarse-memory)
- `write_prefixed_data`: argument 1 (a pointer) of the call to memcpy depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:170) (**cverif-false-alarm**, ct-coarse-memory)
- `aes_encrypt_key128`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:99) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt`: the condition of the branch `beq 0xc06cbd6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_ecb_encrypt`: the condition of the branch `bge 0xc06c2ee` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aes_modes.c:141) (**cverif-false-alarm**, ct-coarse-memory)
- `aes_ctr_crypt`: the condition of the branch `bge 0xc06c36a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aes_modes.c:880) (**cverif-false-alarm**, ct-coarse-memory)
- `aes_ccm_encrypt`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesccm.c:262) (**cverif-false-alarm**, ct-coarse-memory)
- `aes_ccm_decrypt`: the condition of the branch `bcc 0xc06caec` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesccm.c:286) (**cverif-false-alarm**, ct-coarse-memory)
- `calc_crc`: the condition of the branch `bne 0xc05a884` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_transport.c:189) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_i2c_write`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_send_ack`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_read`: the condition of the branch `bpl 0xc05ab3e` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_transport.c:462) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_transceive`: the condition of the branch `bne 0xc05abfe` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_transport.c:356) (**cverif-false-alarm**, ct-coarse-memory)
- `increment_seq`: the condition of the branch `cbnz r3, 0xc05a90e` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_transport.c:661) (**cverif-false-alarm**, ct-coarse-memory)
- `expand_message_xmd_sha256`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `hash_to_curve_p256`: not constant time, memzero checked separately for public argument values and this caller's memory (**timing-leak**, ct-sswu-legendre)
- `hash_to_curve_optiga`: not constant time, memzero checked separately for public argument values and this caller's memory (**timing-leak**, ct-sswu-legendre)
- `time_estimate_clock_cycles_ms`: `udiv r3, r3, r2` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/embed/sec/time_estimate/stm32/time_estimate.c:30) (**cverif-false-alarm**, ct-coarse-memory)
- `time_estimate_pbkdf2_ms`: `udiv r3, r3, r2` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/embed/sec/time_estimate/stm32/time_estimate.c:30) (**cverif-false-alarm**, ct-coarse-memory)
- `read_metadata`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `write_metadata`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_set_metadata`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_pin_stretch_common`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `systimer_set`: the condition of the branch `cbz r0, 0xc06b55c` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/time/stm32/systimer.c:83) (**cverif-false-alarm**, ct-global-store)
- `systimer_unset`: the condition of the branch `cbz r0, 0xc06b55c` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/time/stm32/systimer.c:83) (**cverif-false-alarm**, ct-global-store)
- `ECRYPT_encrypt_bytes`: `ldr r3, [sp, #16]` in an IT block is conditional on secrets and does not take the same time executed or not on the Cortex-M33 (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/chacha20poly1305/chacha_merged.c:164) (**spec-too-broad**, ct-chacha-counter)
- `ECRYPT_keystream_bytes`: not constant time (**spec-too-broad**, ct-chacha-counter)
- `poly1305_update`: the condition of the branch `cbz r3, 0xc06fea2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/chacha20poly1305/poly1305-donna.c:11) (**cverif-false-alarm**, ct-coarse-memory)
- `poly1305_finish`: the condition of the branch `cbz r3, 0xc06fcf6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/chacha20poly1305/poly1305-donna-32.h:142) (**cverif-false-alarm**, ct-coarse-memory)
- `chacha20poly1305_encrypt`: not constant time (**spec-too-broad**, ct-chacha-counter)
- `chacha_drbg_generate`: not constant time (**spec-too-broad**, ct-chacha-counter)
- `chacha_drbg_reseed`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-coarse-memory)
- `drbg_random8`: the condition of the branch `cbnz r4, 0xc05c5a0` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/random_delays/stm32/random_delays.c:90) (**declassified-by-design**, ct-randomness)
- `secure_aes_unpriv_encrypt`: the condition of the branch `beq 0xc05d1ee` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/secure_aes/stm32u5/secure_aes_unpriv.c:127) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_wipe`: the condition of the branch `cbnz r3, 0xc05d9e4` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:292) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_get`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_set`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_set_ex`: `ldr r3, [sp, #20]` in an IT block is conditional on secrets and does not take the same time executed or not on the Cortex-M33 (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:175) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_delete`: `ldr r3, [sp, #20]` in an IT block is conditional on secrets and does not take the same time executed or not on the Cortex-M33 (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:175) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_update_bytes`: `ldr r3, [sp, #20]` in an IT block is conditional on secrets and does not take the same time executed or not on the Cortex-M33 (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:175) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_ptr`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `find_item`: `ldr r3, [sp, #20]` in an IT block is conditional on secrets and does not take the same time executed or not on the Cortex-M33 (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:175) (**cverif-false-alarm**, ct-coarse-memory)
- `read_item`: the condition of the branch `bhi 0xc05d46a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow_blockwise.h:138) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_delete_item`: the condition of the branch `bcc 0xc05d78e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow_blockwise.h:191) (**cverif-false-alarm**, ct-coarse-memory)
- `find_start_offset`: the condition of the branch `bne 0xc05d3a2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:140) (**cverif-false-alarm**, ct-coarse-memory)
- `find_free_offset`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `rfc7539_init`: not constant time (**spec-too-broad**, ct-chacha-counter)
- `rfc7539_auth`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `rfc7539_finish`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `pbkdf2_hmac_sha256_Init`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `pbkdf2_hmac_sha256_Update`: the condition of the branch `bcc 0xc074196` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/pbkdf2.c:60) (**cverif-false-alarm**, ct-coarse-memory)
- `storage_set_encrypted`: the condition of the branch `beq 0xc05e4ec` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:277) (**cverif-false-alarm**, ct-coarse-memory)
- `pin_get_fails`: the condition of the branch `cbnz r4, 0xc05c5a0` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/random_delays/stm32/random_delays.c:90) (**cverif-false-alarm**, ct-coarse-memory)
- `pin_logs_init`: the condition of the branch `cbnz r4, 0xc05c5a0` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/random_delays/stm32/random_delays.c:90) (**cverif-false-alarm**, ct-coarse-memory)
- `pin_fails_increase`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `auth_update`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `is_not_wipe_code`: the condition of the branch `beq 0xc05f0ca` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:451) (**declassified-by-design**, ct-pin-verdict)
- `set_pin_time`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `unlock_time`: the condition of the branch `cbnz r4, 0xc05c5a0` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/random_delays/stm32/random_delays.c:90) (**declassified-by-design**, ct-randomness)
- `ui_progress_init`: the condition of the branch `cbz r0, 0xc05ed56` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:484) (**cverif-false-alarm**, ct-coarse-memory)
- `ui_progress`: the condition of the branch `beq 0xc05e0e6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:515) (**cverif-false-alarm**, ct-global-store)
- `ui_progress_finish`: the condition of the branch `cbz r3, 0xc05dfb0` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:561) (**cverif-false-alarm**, ct-coarse-memory)
- `mcu_pin_stretch`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `derive_kek_unlock`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `set_pin`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `CRYP_AESGCM_Process`: the condition of the branch `bne 0xc061038` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_cryp.c:3614) (**cverif-false-alarm**, ct-coarse-memory)
- `CRYP_AESCCM_Process`: the condition of the branch `bne 0xc060e44` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_cryp.c:4276) (**cverif-false-alarm**, ct-coarse-memory)
- `CRYP_AES_ProcessData`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_cryp.c:3391) (**cverif-false-alarm**, ct-coarse-memory)
- `CRYP_WaitOnCCFlag`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_cryp.c:5646) (**cverif-false-alarm**, ct-coarse-memory)
- `FLASH_Program_QuadWord`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_flash.c:702) (**cverif-false-alarm**, ct-global-store)
- `FLASH_Program_Burst`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_flash.c:742) (**cverif-false-alarm**, ct-global-store)
- `FLASH_MassErase`: `ldr r2, [r3]` in an IT block is conditional on secrets and does not take the same time executed or not on the Cortex-M33 (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_flash_ex.c:901) (**cverif-false-alarm**, ct-coarse-memory)
- `i2c_bus_ptr_valid`: the condition of the branch `bcc 0xc067b6e` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/i2c_bus/stm32u5/i2c_bus.c:210) (**cverif-false-alarm**, ct-global-store)
- `i2c_bus_head_continue`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/i2c_bus/stm32u5/i2c_bus.c:638) (**cverif-false-alarm**, ct-global-store)
- `get_sector_and_offset`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/flash_area.c:45) (**cverif-false-alarm**, ct-coarse-memory)
- `rng_get_u32`: the condition of the branch `bne 0xc0694d0` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/rng/stm32/rng.c:58) (**declassified-by-design**, ct-randomness)
- `cbc_mac_update`: the condition of the branch `bne 0xc06c6f4` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesccm.c:56) (**cverif-false-alarm**, ct-coarse-memory)
- `cbc_mac_update_zero_padding`: the condition of the branch `cbnz r3, 0xc06c7b6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesccm.c:131) (**cverif-false-alarm**, ct-coarse-memory)
- `cbc_mac_final`: the condition of the branch `cbnz r5, 0xc06c92c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesccm.c:143) (**cverif-false-alarm**, ct-coarse-memory)
- `aes_ccm_init`: the condition of the branch `bne 0xc06c806` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesccm.c:181) (**cverif-false-alarm**, ct-coarse-memory)
- `bn_multiply_reduce_step`: `umull r3, r9, r0, r3` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:650) (**cverif-false-alarm**, ct-umull-m33)
- `poly1305_blocks`: `umull r3, r12, r7, r3` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/chacha20poly1305/poly1305-donna-32.h:107) (**cverif-false-alarm**, ct-umull-m33)
- `chacha_drbg_update`: not constant time, memzero checked separately for public argument values and this caller's memory (**spec-too-broad**, ct-chacha-counter)
- `secp256k1_ec_pubkey_serialize`: the call to secp256k1_fe_impl_normalize_var may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_impl_normalize_var is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/eckey_impl.h:41) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_ec_pubkey_create`: the call to secp256k1_ge_to_bytes may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_ge_to_bytes is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:247) (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_context_randomize`: the condition of the branch `cbnz r4, 0xc0d23e2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:757) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_context_writable_randomize`: not constant time (**declassified-by-design**, ct-randomness)
- `bn_cmov`: the condition of the branch `beq 0xc0b9f58` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:308) (**timing-leak**, ct-assert-branch)
- `bn_cnegate`: the condition of the branch `beq 0xc0ba6ec` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:328) (**timing-leak**, ct-assert-branch)
- `bn_mult_k`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `bn_mod`: not constant time (**timing-leak**, ct-assert-branch)
- `bn_multiply`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:570) (**timing-leak**, ct-table-index)
- `bn_reduce`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `bn_fast_mod`: `umull r5, r8, r7, r5` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:787) (**cverif-false-alarm**, ct-umull-m33)
- `bn_addmod`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `point_add`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `point_double`: the condition of the branch `cbz r0, 0xc0be7f2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:100) (**cverif-false-alarm**, ct-coarse-memory)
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
- `ed25519_publickey_ext`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `ed25519_sign`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ed25519_sign_ext`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `curve25519_scalarmult`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `curve25519_scalarmult_basepoint`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `ed25519_cosi_sign`: the condition of the branch `cbnz r0, 0xc0c35bc` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/ed25519.c:81) (**declassified-by-design**, ct-key-validity)
- `aes_encrypt_key128`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:99) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt_key192`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:148) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt_key256`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:200) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt`: the condition of the branch `beq 0xc0b87ee` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_decrypt_key128`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:324) (**timing-leak**, ct-aes-key-expansion)
- `aes_decrypt_key192`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:410) (**timing-leak**, ct-aes-key-expansion)
- `aes_decrypt_key256`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:510) (**timing-leak**, ct-aes-key-expansion)
- `aes_decrypt`: the condition of the branch `beq 0xc0b8ae0` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aescrypt.c:239) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_cbc_encrypt`: argument 3 of the call to aes_encrypt points to secret memory, and aes_encrypt is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aes_modes.c:336) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_cbc_decrypt`: argument 3 of the call to aes_decrypt points to secret memory, and aes_decrypt is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aes_modes.c:432) (**spec-too-broad**, ct-aes-encrypt-length)
- `bn_multiply_reduce_step`: `umull r3, r9, r0, r3` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:650) (**cverif-false-alarm**, ct-umull-m33)
- `ed25519_publickey_keccak`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ed25519_sign_keccak`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `zkp_ecdsa_get_public_key33`: not constant time (**declassified-by-design**, ct-key-validity)
- `zkp_ecdsa_get_public_key65`: not constant time (**declassified-by-design**, ct-key-validity)
- `zkp_ecdsa_sign_digest`: argument 1 of the call to <indirect call> depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_ecdsa.c:255) (**cverif-false-alarm**, ct-indirect-callback)
- `zkp_ecdh_multiply`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_k_random`: the condition of the branch `bne 0xc0be688` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:184) (**declassified-by-design**, ct-randomness)
- `curve_to_jacobian`: not constant time (**timing-leak**, ct-table-index)
- `jacobian_to_curve`: not constant time (**timing-leak**, ct-table-index)
- `point_jacobian_add`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `point_jacobian_double`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `tc_ecdh_multiply`: the condition of the branch `cbz r0, 0xc0bfa7e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:647) (**declassified-by-design**, ct-key-validity)
- `tc_ecdsa_sign_digest`: the condition of the branch `bne 0xc0bf4f6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:698) (**declassified-by-design**, ct-key-validity)
- `tc_ecdsa_get_public_key33`: the condition of the branch `cbz r0, 0xc0bf566` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:796) (**declassified-by-design**, ct-key-validity)
- `tc_ecdsa_get_public_key65`: the condition of the branch `cbz r0, 0xc0bf61e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:822) (**declassified-by-design**, ct-key-validity)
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
- `secp256k1_ecdsa_sign_recoverable`: the condition of the branch `cbnz r7, 0xc0d2660` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/recovery/main_impl.h:127) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_xonly_pubkey_serialize`: the call to secp256k1_fe_impl_get_b32 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_impl_get_b32 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:55) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_xonly_pubkey_from_pubkey`: the call to secp256k1_ge_to_bytes may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_ge_to_bytes is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:247) (**cverif-false-alarm**, ct-path-constant)
- `secp256k1_keypair_create`: the call to secp256k1_scalar_get_b32 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_scalar_get_b32 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:157) (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_keypair_sec`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_keypair_xonly_pub`: the call to secp256k1_ge_to_bytes may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_ge_to_bytes is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:247) (**cverif-false-alarm**, ct-path-constant)
- `secp256k1_keypair_xonly_tweak_add`: the call to secp256k1_scalar_negate may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_scalar_negate is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:270) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_extrakeys_ge_even_y`: the condition of the branch `beq 0xc0d003e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:92) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_keypair_load`: argument 2 of the call to secp256k1_scalar_set_b32_seckey points to secret memory, and secp256k1_scalar_set_b32_seckey is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:165) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_schnorrsig_sign32`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `nonce_function_bip340`: the condition of the branch `bne 0xc0cae06` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:275) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_schnorrsig_challenge`: the call to secp256k1_scalar_set_b32 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_scalar_set_b32 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/schnorrsig/main_impl.h:132) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_schnorrsig_sign_internal`: the condition of the branch `cbnz r3, 0xc0d1b62` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/schnorrsig/main_impl.h:148) (**cverif-false-alarm**, ct-coarse-memory)
- `zkp_bip340_get_public_key`: not constant time (**declassified-by-design**, ct-key-validity)
- `zkp_bip340_sign_digest`: not constant time (**declassified-by-design**, ct-key-validity)
- `zkp_bip340_tweak_private_key`: not constant time (**declassified-by-design**, ct-key-validity)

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
| verify | cverif on the published bytes, 2 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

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
