# trezor/t3w1 2.13.1

Verified on 2026-12-20 with cverif 0.2.4.

## Result

| | |
|---|---|
| functions | 3104 proved, 255 bounded, 3 mismatch, 72 inconclusive, 38 unsupported |
| code bytes proved | 1221467 of 2444474 (50.0%) |
| source statements and branches proved | 44551 of 57276 (77.8%) |
| initialised data | 8271 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 1 cverif-false-alarm, 2 real-difference.

- `init_linker_sections` at 0x80b445c: binary reads 4 byte(s) of the volatile object at 0x20269114 (instruction at 0x80b4464) where the source does not (**real-difference**, init-linker-canary)
- `b58enc` at 0x80fec6c: binary calls explicit_bzero where the source is calling memset (**cverif-false-alarm**, vla-autoinit-memzero)
- `init_linker_sections` at 0xc07279c: binary reads 4 byte(s) of the volatile object at 0x300c31d0 (instruction at 0xc0727a4) where the source does not (**real-difference**, init-linker-canary)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/trezor-storage.ct`, `ct/trezor-se.ct` (93 marks placed; 18 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 17 bounded, 55 inconclusive, 115 proved, 207 violation.

- `HAL_GPIO_Init`: the condition of the branch `bne 0xc06fb64` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_gpio.c:253) (**cverif-false-alarm**, ct-coarse-memory)
- `HAL_GPIO_WritePin`: the condition of the branch `cbz r2, 0xc06fd16` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_gpio.c:514) (**cverif-false-alarm**, ct-path-constant)
- `HAL_SPI_Init`: the condition of the branch `bhi 0xc070b5c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_spi.c:309) (**cverif-false-alarm**, ct-coarse-memory)
- `HAL_SPI_DeInit`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_spi.c:507) (**cverif-false-alarm**, ct-coarse-memory)
- `HAL_SPI_TransmitReceive`: the condition of the branch `beq 0xc070d6c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/stm32u5xx_hal_driver/Src/stm32u5xx_hal_spi.c:1274) (**cverif-false-alarm**, ct-coarse-memory)
- `systick_delay_ms`: not constant time (**cverif-false-alarm**, ct-global-store)
- `systick_delay_us`: `umull r5, r7, r4, r0` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/embed/sys/time/stm32/systick.c:135) (**cverif-false-alarm**, ct-global-store)
- `lt_init`: the condition of the branch `bls 0xc06ad26` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/libtropic.c:70) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_deinit`: not constant time (**cverif-false-alarm**, ct-global-store)
- `lt_get_tr01_mode`: the condition of the branch `bmi 0xc06a94a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/libtropic.c:153) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_get_info_riscv_fw_ver`: the condition of the branch `bne 0xc06aa1a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/libtropic.c:364) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_reboot`: the condition of the branch `cbnz r3, 0xc06ac70` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/libtropic.c:557) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_random_value_get`: the condition of the branch `bne 0xc06b448` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/libtropic.c:1144) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_mcounter_update`: the condition of the branch `bne 0xc06b688` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/libtropic.c:1378) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_mcounter_get`: not constant time (**cverif-false-alarm**, ct-tropic-channel)
- `lt_mac_and_destroy`: not constant time (**cverif-false-alarm**, ct-tropic-channel)
- `tropic_init`: the condition of the branch `cbnz r3, 0xc0688e6` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/tropic/tropic.c:1390) (**cverif-false-alarm**, ct-global-store)
- `tropic_deinit`: the condition of the branch `cbz r3, 0xc068912` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/tropic/tropic.c:1430) (**cverif-false-alarm**, ct-global-store)
- `tropic_random_buffer`: not constant time (**cverif-false-alarm**, ct-tropic-channel)
- `tropic_pin_set`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-global-store)
- `rng_fill_buffer_strong`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Update`: the condition of the branch `beq 0xc07f1e2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:854) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Final`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:916) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Raw`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_random_buffer`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `optiga_pin_stretch_cmac_ecdh`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `optiga_pin_set`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `optiga_pin_reset_hmac_counter`: not constant time (**cverif-false-alarm**, ct-global-store)
- `optiga_pin_verify`: not constant time (**declassified-by-design**, ct-pin-verdict)
- `memzero`: argument 2 of the call to explicit_bzero depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/memzero.c:55) (**cverif-false-alarm**, ct-explicit-bzero)
- `optiga_get_error_code`: not constant time (**cverif-false-alarm**, ct-global-store)
- `optiga_get_data_object`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_set_data_object`: argument 1 (a pointer) of the call to memcpy depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:269) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_get_random`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_encrypt_sym`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:379) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_set_auto_state`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_clear_auto_state`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:489) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_calc_ssec`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:711) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_clear_all_auto_states`: the condition of the branch `bge 0xc061f48` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:940) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_reset_counter`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_execute_command`: the condition of the branch `cbnz r0, 0xc062a08` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_transport.c:678) (**cverif-false-alarm**, ct-coarse-memory)
- `hmac_sha256_Init`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha256_Update`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `hmac_sha256_Final`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha256`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `process_output_fixedlen`: the condition of the branch `bls 0xc0612c4` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:101) (**cverif-false-alarm**, ct-coarse-memory)
- `process_output_varlen`: the condition of the branch `bls 0xc0612c4` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:101) (**cverif-false-alarm**, ct-coarse-memory)
- `write_uint16`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:160) (**cverif-false-alarm**, ct-coarse-memory)
- `write_prefixed_data`: argument 1 (a pointer) of the call to memcpy depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:170) (**cverif-false-alarm**, ct-coarse-memory)
- `i2c_bus_submit`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/i2c_bus/stm32u5/i2c_bus.c:496) (**cverif-false-alarm**, ct-global-store)
- `i2c_packet_wait`: the condition of the branch `beq 0xc071b42` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/i2c_bus/stm32u5/i2c_bus.c:426) (**cverif-false-alarm**, ct-global-store)
- `aes_encrypt_key128`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:99) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt_key192`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:148) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt_key`: not constant time (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt`: the condition of the branch `beq 0xc074e92` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_ecb_encrypt`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `aes_ctr_crypt`: the condition of the branch `bge 0xc074626` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aes_modes.c:880) (**cverif-false-alarm**, ct-coarse-memory)
- `aes_ccm_encrypt`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesccm.c:262) (**cverif-false-alarm**, ct-coarse-memory)
- `aes_ccm_decrypt`: the condition of the branch `bcc 0xc074da8` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesccm.c:286) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_i2c_write`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_transceive`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `increment_seq`: the condition of the branch `cbnz r3, 0xc06224e` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_transport.c:661) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_pin_stretch_common`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `systimer_unset`: the condition of the branch `cbz r0, 0xc073f04` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/time/stm32/systimer.c:83) (**cverif-false-alarm**, ct-global-store)
- `lt_port_init`: the condition of the branch `bne 0xc068300` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/tropic/stm32/tropic01.c:45) (**cverif-false-alarm**, ct-global-store)
- `lt_port_deinit`: the condition of the branch `cbz r3, 0xc068350` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/tropic/stm32/tropic01.c:142) (**cverif-false-alarm**, ct-global-store)
- `lt_port_spi_transfer`: the condition of the branch `bge 0xc06848c` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/tropic/stm32/tropic01.c:183) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_port_delay`: the condition of the branch `cbz r3, 0xc0684b6` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/tropic/stm32/tropic01.c:200) (**cverif-false-alarm**, ct-tropic-channel)
- `gcm_init_and_key`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `gcm_end`: argument 1 (a pointer) of the call to memset depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesgcm.c:489) (**cverif-false-alarm**, ct-explicit-bzero)
- `gcm_encrypt_message`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `gcm_decrypt_message`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `gcm_init_message`: argument 1 (a pointer) of the call to memset depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesgcm.c:173) (**cverif-false-alarm**, ct-explicit-bzero)
- `gcm_auth_header`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesgcm.c:213) (**cverif-false-alarm**, ct-coarse-memory)
- `gcm_encrypt`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `gcm_decrypt`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `gcm_compute_tag`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesgcm.c:391) (**cverif-false-alarm**, ct-coarse-memory)
- `gcm_auth_data`: the condition of the branch `beq 0xc080af4` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesgcm.c:272) (**cverif-false-alarm**, ct-coarse-memory)
- `gcm_crypt_data`: the condition of the branch `beq 0xc080cbe` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesgcm.c:329) (**cverif-false-alarm**, ct-coarse-memory)
- `lt_l3_encrypt_request`: not constant time (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l3_decrypt_response`: the condition of the branch `bls 0xc06d46e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/lt_l3_process.c:99) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l3_invalidate_host_session_data`: not constant time (**cverif-false-alarm**, ct-tropic-channel)
- `tropic_restart`: not constant time (**cverif-false-alarm**, ct-global-store)
- `lt_aesgcm_encrypt`: not constant time (**cverif-false-alarm**, ct-tropic-channel)
- `lt_aesgcm_decrypt`: the condition of the branch `bls 0xc06a624` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/cal/trezor_crypto/lt_trezor_crypto_aesgcm.c:105) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_aesgcm_encrypt_deinit`: not constant time (**cverif-false-alarm**, ct-tropic-channel)
- `lt_aesgcm_decrypt_deinit`: not constant time (**cverif-false-alarm**, ct-tropic-channel)
- `lt_crypto_ctx_deinit`: not constant time (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l2_send`: not constant time (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l2_resend_response`: not constant time (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l2_receive`: not constant time (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l2_transfer`: not constant time (**cverif-false-alarm**, ct-clobbered-arg)
- `lt_l2_send_encrypted_cmd`: the condition of the branch `bhi 0xc06bbb2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/libtropic_l2.c:165) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l2_recv_encrypted_res`: the condition of the branch `bhi 0xc06bc96` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/libtropic_l2.c:282) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_out__random_value_get`: the condition of the branch `bne 0xc06ca2a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/libtropic_l3.c:935) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_in__random_value_get`: the condition of the branch `bne 0xc06ca9a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/libtropic_l3.c:955) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_out__mcounter_update`: the condition of the branch `bne 0xc06cdb0` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/libtropic_l3.c:1367) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_in__mcounter_update`: the condition of the branch `bne 0xc06ce04` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/libtropic_l3.c:1387) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_out__mcounter_get`: not constant time (**cverif-false-alarm**, ct-tropic-channel)
- `lt_in__mcounter_get`: the condition of the branch `bne 0xc06ced8` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/libtropic_l3.c:1433) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_out__mac_and_destroy`: not constant time (**cverif-false-alarm**, ct-tropic-channel)
- `lt_in__mac_and_destroy`: the condition of the branch `bne 0xc06cfc4` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/libtropic_l3.c:1483) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l1_read`: not constant time (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l1_write`: not constant time (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l1_init`: not constant time (**cverif-false-alarm**, ct-global-store)
- `lt_l1_deinit`: not constant time (**cverif-false-alarm**, ct-global-store)
- `lt_l1_spi_transfer`: not constant time (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l1_delay`: not constant time (**cverif-false-alarm**, ct-tropic-channel)
- `lt_init_tr01_attrs`: the condition of the branch `bhi 0xc06d6a4` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/lt_tr01_attrs.c:41) (**cverif-false-alarm**, ct-tropic-channel)
- `crc16`: the condition of the branch `bge 0xc06d004` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/lt_crc16.c:49) (**cverif-false-alarm**, ct-tropic-channel)
- `add_crc`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/lt_crc16.c:66) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l2_frame_check`: the condition of the branch `bhi 0xc06d318` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/lt_l2_frame_check.c:26) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l3_nonce_increase`: the condition of the branch `beq 0xc06d362` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/lt_l3_process.c:33) (**cverif-false-alarm**, ct-tropic-channel)
- `i2c_bus_ptr_valid`: the condition of the branch `bcc 0xc0713a6` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/i2c_bus/stm32u5/i2c_bus.c:210) (**cverif-false-alarm**, ct-global-store)
- `i2c_bus_head_continue`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/i2c_bus/stm32u5/i2c_bus.c:638) (**cverif-false-alarm**, ct-global-store)
- `cbc_mac_update`: the condition of the branch `bne 0xc0749b0` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesccm.c:56) (**cverif-false-alarm**, ct-coarse-memory)
- `cbc_mac_update_zero_padding`: the condition of the branch `cbnz r3, 0xc074a72` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesccm.c:131) (**cverif-false-alarm**, ct-coarse-memory)
- `cbc_mac_final`: the condition of the branch `cbnz r5, 0xc074be8` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesccm.c:143) (**cverif-false-alarm**, ct-coarse-memory)
- `aes_ccm_init`: the condition of the branch `bne 0xc074ac2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesccm.c:181) (**cverif-false-alarm**, ct-coarse-memory)
- `consteq`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/consteq.c:37) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_ec_pubkey_serialize`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_ec_pubkey_create`: not constant time (**cverif-false-alarm**, ct-field-asm)
- `bn_cmov`: the condition of the branch `beq 0x80ff1cc` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:308) (**timing-leak**, ct-assert-branch)
- `bn_cnegate`: the condition of the branch `beq 0x80ff960` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:328) (**timing-leak**, ct-assert-branch)
- `bn_mult_k`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `bn_mod`: not constant time (**timing-leak**, ct-assert-branch)
- `bn_multiply`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:570) (**timing-leak**, ct-table-index)
- `bn_reduce`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `bn_fast_mod`: `umull r5, r8, r7, r5` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:787) (**cverif-false-alarm**, ct-umull-m33)
- `bn_addmod`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `point_add`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `point_double`: the condition of the branch `cbz r0, 0x8103a62` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:100) (**cverif-false-alarm**, ct-coarse-memory)
- `point_multiply`: the condition of the branch `beq 0x8104412` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:416) (**declassified-by-design**, ct-key-validity)
- `point_is_infinity`: the condition of the branch `cbz r0, 0x81039e6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:147) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_equal`: the condition of the branch `cbz r0, 0x8103bd4` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:152) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_negative_of`: the condition of the branch `cbnz r0, 0x8103c1a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:159) (**cverif-false-alarm**, ct-coarse-memory)
- `scalar_multiply`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdh_multiply`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdsa_sign_digest`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdsa_get_public_key33`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdsa_get_public_key65`: not constant time (**declassified-by-design**, ct-key-validity)
- `ed25519_sign`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ed25519_sign_ext`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `curve25519_scalarmult_basepoint`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `ed25519_cosi_sign`: the condition of the branch `cbnz r0, 0x8108860` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/ed25519.c:81) (**declassified-by-design**, ct-key-validity)
- `aes_encrypt_key128`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:99) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt_key192`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:148) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt_key256`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:200) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt_key`: not constant time (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt`: the condition of the branch `beq 0x80fd9d2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_decrypt_key128`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:324) (**timing-leak**, ct-aes-key-expansion)
- `aes_decrypt_key192`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:410) (**timing-leak**, ct-aes-key-expansion)
- `aes_decrypt_key256`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:510) (**timing-leak**, ct-aes-key-expansion)
- `aes_decrypt`: the condition of the branch `beq 0x80fdcc4` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aescrypt.c:239) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_cbc_encrypt`: argument 3 of the call to aes_encrypt points to secret memory, and aes_encrypt is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aes_modes.c:336) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_cbc_decrypt`: argument 3 of the call to aes_decrypt points to secret memory, and aes_decrypt is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aes_modes.c:432) (**spec-too-broad**, ct-aes-encrypt-length)
- `gcm_init_and_key`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `gcm_auth_header`: the condition of the branch `cbz r4, 0x810fda0` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesgcm.c:218) (**cverif-false-alarm**, ct-coarse-memory)
- `gcm_encrypt`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `gcm_decrypt`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `gcm_compute_tag`: the condition of the branch `beq 0x8110270` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesgcm.c:391) (**cverif-false-alarm**, ct-coarse-memory)
- `gcm_auth_data`: the condition of the branch `cbz r4, 0x810ff28` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesgcm.c:275) (**cverif-false-alarm**, ct-coarse-memory)
- `gcm_crypt_data`: the condition of the branch `bne 0x811018c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesgcm.c:332) (**cverif-false-alarm**, ct-coarse-memory)
- `bn_multiply_reduce_step`: `umull r3, r9, r0, r3` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:650) (**cverif-false-alarm**, ct-umull-m33)
- `ed25519_sign_keccak`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `zkp_ecdsa_get_public_key33`: the condition of the branch `bne 0x811910a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_ecdsa.c:85) (**declassified-by-design**, ct-key-validity)
- `zkp_ecdsa_get_public_key65`: the condition of the branch `bne 0x81191d4` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_ecdsa.c:142) (**declassified-by-design**, ct-key-validity)
- `zkp_ecdsa_sign_digest`: not constant time (**cverif-false-alarm**, ct-indirect-callback)
- `zkp_ecdh_multiply`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_k_random`: the condition of the branch `bne 0x81038f8` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:184) (**declassified-by-design**, ct-randomness)
- `curve_to_jacobian`: not constant time (**timing-leak**, ct-table-index)
- `point_jacobian_add`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `point_jacobian_double`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `tc_ecdh_multiply`: the condition of the branch `cbz r0, 0x8104cee` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:647) (**declassified-by-design**, ct-key-validity)
- `tc_ecdsa_sign_digest`: the condition of the branch `bne 0x8104766` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:698) (**declassified-by-design**, ct-key-validity)
- `tc_ecdsa_get_public_key33`: the condition of the branch `cbz r0, 0x81047d6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:796) (**declassified-by-design**, ct-key-validity)
- `tc_ecdsa_get_public_key65`: the condition of the branch `cbz r0, 0x810488e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:822) (**declassified-by-design**, ct-key-validity)
- `curve25519_mul`: `umull r1, r4, r2, r10` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:192) (**cverif-false-alarm**, ct-umull-m33)
- `curve25519_recip`: `umull r2, r1, r3, r9` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:359) (**cverif-false-alarm**, ct-umull-m33)
- `barrett_reduce256_modm`: `umull r3, r2, r3, r9` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:76) (**cverif-false-alarm**, ct-umull-m33)
- `mul256_modm`: `umull r6, r7, r8, lr` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:200) (**cverif-false-alarm**, ct-umull-m33)
- `expand256_modm`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `ge25519_pack`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `ed25519_sign_ext_keccak`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_fe_impl_normalize_var`: the condition of the branch `beq 0x811174e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/field_10x26_impl.h:155) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_scalar_mul`: `umull r2, r4, r7, r0` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/scalar_8x32_impl.h:418) (**cverif-false-alarm**, ct-umull-m33)
- `secp256k1_scalar_mul_512`: `umull r3, r4, r3, r4` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/scalar_8x32_impl.h:553) (**cverif-false-alarm**, ct-umull-m33)
- `secp256k1_ge_set_gej`: the call to secp256k1_fe_sqr_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_sqr_inner is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/field_10x26_impl.h:1011) (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_pubkey_load`: the condition of the branch `bne 0x8115602` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:242) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_ecdsa_sign_inner`: argument 3 of the call to <indirect call> points to secret memory, and <indirect call> is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:540) (**cverif-false-alarm**, ct-indirect-callback)
- `secp256k1_ec_pubkey_create_helper`: not constant time (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_ec_pubkey_tweak_add_helper`: the condition of the branch `cbz r3, 0x811753c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:692) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_ecdh`: the call to <indirect call> may read secrets from memory (stored there by this function, or by a call it gave secrets to), and <indirect call> is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/ecdh/main_impl.h:63) (**cverif-false-alarm**, ct-indirect-callback)
- `secp256k1_ecdsa_sign_recoverable`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_xonly_pubkey_serialize`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_xonly_pubkey_from_pubkey`: not constant time (**cverif-false-alarm**, ct-path-constant)
- `secp256k1_keypair_create`: not constant time (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_keypair_xonly_pub`: not constant time (**cverif-false-alarm**, ct-path-constant)
- `secp256k1_keypair_xonly_tweak_add`: the condition of the branch `beq 0x8118c90` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:277) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_extrakeys_ge_even_y`: the condition of the branch `beq 0x81160ea` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:92) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_keypair_load`: the condition of the branch `cbnz r0, 0x811567e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:169) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_schnorrsig_sign32`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `nonce_function_bip340`: the condition of the branch `bne 0x8117118` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/schnorrsig/main_impl.h:85) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_schnorrsig_sign_internal`: the condition of the branch `bpl 0x8117c4e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/schnorrsig/main_impl.h:161) (**cverif-false-alarm**, ct-coarse-memory)
- `zkp_bip340_get_public_key`: the condition of the branch `cbnz r4, 0x81197b8` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_bip340.c:79) (**declassified-by-design**, ct-key-validity)
- `zkp_bip340_sign_digest`: the condition of the branch `beq 0x811982e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_bip340.c:126) (**declassified-by-design**, ct-key-validity)
- `zkp_bip340_tweak_private_key`: the condition of the branch `bne 0x8119c1a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_bip340.c:312) (**declassified-by-design**, ct-key-validity)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://data.trezor.io/firmware/t3w1/trezor-t3w1-2.13.1.bin`, sha256 `43d9a49704f6fdc518393e1352ea23b7c2d9d01947c663d7d0257a20965589da` |
| fingerprint | the header's fingerprint `a1de874dc56c809dda661045f9389b661fd09f12c69e9cde45fc68d74976dbb0` is the one the vendor's release metadata gives |
| header | the signed header's code hashes match the code |
| source | https://github.com/trezor/trezor-firmware.git, tag `core/v2.13.1`, commit `4289e23b317e98ab6a5e8237723e0cd57f44934c` (the commit the vendor's release metadata names) |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `621bce83d69ff7ffa1a537cfa444d198441db504a8e4b0d7f34de67f7796c472`) |
| bundle | 436 translation units linked into the firmware (parts: secmon, kernel, firmware) (from the link map the build wrote); 22 linked inputs without C source (Rust, toolchain libraries, embedded binaries) |
| toolchain | arm-none-eabi-gcc (Arm GNU Toolchain 13.3.Rel1 (Build arm-13.24)) 13.3.1 20240614; arm-none-eabi-gcc (Arm GNU Toolchain 13.3.Rel1 (Build arm-13.24)) 13.3.1 20240614 |
| extract | code at 0x805e800, 2367488 bytes; every published byte is in a section of the ELF verified |
| verify | cverif on the published bytes, 3 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link maps. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | header | initialised data | other | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Rust | 276076 | 0 | 0 | 1029 | 0 | 494243 | 771348 | 32.6% |
| C | 540368 | 0 | 0 | 957 | 0 | 220786 | 762111 | 32.2% |
| MicroPython frozen bytecode (generated C) | 0 | 0 | 0 | 0 | 0 | 373256 | 373256 | 15.8% |
| embedded binary .bootloader | 0 | 0 | 0 | 0 | 262144 | 0 | 262144 | 11.1% |
| embedded binary .nrf_app | 0 | 0 | 0 | 0 | 174021 | 0 | 174021 | 7.3% |
| Rust compiler_builtins (toolchain) | 9900 | 0 | 0 | 0 | 0 | 544 | 10444 | 0.4% |
| linker fill | 0 | 8467 | 0 | 0 | 0 | 0 | 8467 | 0.4% |
| assembly | 3908 | 0 | 1060 | 0 | 512 | 0 | 5480 | 0.2% |
| embedded binary .vendorheader | 0 | 0 | 1024 | 0 | 0 | 0 | 1024 | 0.0% |
| toolchain libraries (newlib, libgcc) | 668 | 0 | 0 | 0 | 0 | 0 | 668 | 0.0% |
| embedded binary .secmon | 0 | 0 | 0 | 0 | 532 | 0 | 532 | 0.0% |
| linker veneers | 8 | 0 | 0 | 0 | 8 | 0 | 16 | 0.0% |
| total |  |  |  |  |  |  | 2369511 | |

Binaries embedded in the image (the published bytes):

- `.vendorheader` at 0x805e000, 1024 bytes, sha256 `7780cd1d99e6cb7c0397c1a91f969c46e14a82929932848c74dd14e0d9868367`; a `TRZV` image
- `.secmon` at 0x805e800, 532 bytes, sha256 `2b25121857c814078818103774bd651202def191f186f3666f6de65a3226b6b4`
- `.nrf_app` at 0x8235d1c, 174021 bytes, sha256 `fb25b6df847bfbf06b74ae172a2aa217374416653b4acd76888b5b63444ba862`
- `.bootloader` at 0x82604e4, 262144 bytes, sha256 `44fc92abe00b88de59da861b1b929bba131762abe07740477f09441447b94326`; a `TRZQ` image
