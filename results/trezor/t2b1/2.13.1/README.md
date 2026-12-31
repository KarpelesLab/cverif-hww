# trezor/t2b1 2.13.1

Verified on 2026-12-31 with cverif 0.2.10.

## Result

| | |
|---|---|
| functions | 2037 proved, 150 bounded, 2 mismatch, 71 inconclusive, 7 unsupported |
| code bytes proved | 315307 of 611965 (51.5%) |
| source statements and branches proved | 31198 of 37066 (84.2%) |
| initialised data | 7796 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 1 cverif-false-alarm, 1 real-difference.

- `init_linker_sections` at 0x80508f0: binary reads 4 byte(s) of the volatile object at 0x1000e6a8 (instruction at 0x80508f6) where the source does not (**real-difference**, init-linker-canary)
- `mod_trezorcrypto_shamir_interpolate` at 0x80ab100: binary traps (the access at 0x80b72b0 is at an address that is not a multiple of 4, which faults on every M-profile core) where the source is calling nlr_jump (**cverif-false-alarm**, shamir-malloc-alignment)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/trezor-storage.ct`, `ct/trezor-se.ct` (67 marks placed; 32 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 5 bounded, 65 inconclusive, 91 proved, 124 violation.

- `systick_us`: the condition of the branch `cbz r3, 0x8052b68` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/time/stm32/systick.c:147) (**cverif-false-alarm**, ct-global-store)
- `systick_delay_ms`: not constant time (**cverif-false-alarm**, ct-global-store)
- `systick_delay_us`: the condition of the branch `bge 0x8052c40` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/time/stm32/systick.c:197) (**cverif-false-alarm**, ct-global-store)
- `optiga_pin_stretch_cmac_ecdh`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-cross-group)
- `optiga_pin_set`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-cross-group)
- `optiga_pin_verify`: the condition of the branch `beq 0x8048d0a` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga.c:990) (**declassified-by-design**, ct-pin-verdict)
- `bn_cmov`: the condition of the branch `beq 0x8054880` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:308) (**timing-leak**, ct-assert-branch)
- `bn_mod`: not constant time, memzero checked separately for public argument values and this caller's memory (**timing-leak**, ct-assert-branch)
- `sha256_Update`: the condition of the branch `beq 0x805bc1a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:854) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Final`: the condition of the branch `beq 0x805bd0e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:913) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Raw`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-coarse-memory)
- `memzero`: argument 1 (a pointer) of the call to explicit_bzero depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/memzero.c:55) (**cverif-false-alarm**, ct-explicit-bzero)
- `optiga_get_error_code`: not constant time (**cverif-false-alarm**, ct-global-store)
- `optiga_get_data_object`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_set_data_object`: argument 1 (a pointer) of the call to memcpy depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:269) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_encrypt_sym`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:379) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_set_auto_state`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:427) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_clear_auto_state`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:489) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_calc_ssec`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:711) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_clear_all_auto_states`: the condition of the branch `bge 0x80470fc` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:940) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_reset_counter`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_execute_command`: the condition of the branch `cbnz r0, 0x8047aec` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_transport.c:678) (**cverif-false-alarm**, ct-coarse-memory)
- `hmac_sha256_Init`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha256_Update`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `hmac_sha256_Final`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha256`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `process_output_fixedlen`: the condition of the branch `bls 0x8046478` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:101) (**cverif-false-alarm**, ct-coarse-memory)
- `process_output_varlen`: the condition of the branch `bls 0x8046478` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:101) (**cverif-false-alarm**, ct-coarse-memory)
- `write_uint16`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:160) (**cverif-false-alarm**, ct-coarse-memory)
- `write_prefixed_data`: argument 1 (a pointer) of the call to memcpy depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_commands.c:170) (**cverif-false-alarm**, ct-coarse-memory)
- `i2c_bus_submit`: the condition of the branch `cbnz r3, 0x804fd1e` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/i2c_bus/stm32f4/i2c_bus.c:457) (**cverif-false-alarm**, ct-global-store)
- `i2c_packet_wait`: the condition of the branch `beq 0x804fcb2` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/i2c_bus/stm32f4/i2c_bus.c:382) (**cverif-false-alarm**, ct-global-store)
- `aes_encrypt_key128`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:99) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt`: the condition of the branch `beq 0x80541ce` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_ecb_encrypt`: the condition of the branch `bge 0x80538e6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aes_modes.c:141) (**spec-too-broad**, ct-aes-ccm-lengths)
- `aes_ctr_crypt`: the condition of the branch `bge 0x8053962` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aes_modes.c:880) (**spec-too-broad**, ct-aes-ccm-lengths)
- `aes_ccm_encrypt`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesccm.c:262) (**spec-too-broad**, ct-aes-ccm-lengths)
- `aes_ccm_decrypt`: the condition of the branch `bcc 0x80540e4` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesccm.c:286) (**spec-too-broad**, ct-aes-ccm-lengths)
- `calc_crc`: the condition of the branch `bne 0x8047378` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_transport.c:189) (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_i2c_write`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_send_ack`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `optiga_read`: the condition of the branch `bpl 0x8047632` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_transport.c:462) (**cverif-false-alarm**, ct-cross-group)
- `optiga_transceive`: the condition of the branch `bne 0x80476f2` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_transport.c:356) (**cverif-false-alarm**, ct-cross-group)
- `increment_seq`: the condition of the branch `cbnz r3, 0x8047402` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/optiga/optiga_transport.c:661) (**cverif-false-alarm**, ct-coarse-memory)
- `expand_message_xmd_sha256`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `hash_to_curve_p256`: not constant time, memzero checked separately for public argument values and this caller's memory (**timing-leak**, ct-sswu-legendre)
- `hash_to_curve_optiga`: not constant time, memzero checked separately for public argument values and this caller's memory (**timing-leak**, ct-sswu-legendre)
- `optiga_pin_stretch_common`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-cross-group)
- `systimer_set`: the condition of the branch `cbz r0, 0x8052d18` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/time/stm32/systimer.c:83) (**cverif-false-alarm**, ct-global-store)
- `systimer_unset`: the condition of the branch `cbz r0, 0x8052d18` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/time/stm32/systimer.c:83) (**cverif-false-alarm**, ct-global-store)
- `i2c_bus_ptr_valid`: the condition of the branch `bcc 0x804f686` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/i2c_bus/stm32f4/i2c_bus.c:172) (**cverif-false-alarm**, ct-global-store)
- `i2c_bus_head_continue`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/embed/sys/i2c_bus/stm32f4/i2c_bus.c:542) (**cverif-false-alarm**, ct-global-store)
- `cbc_mac_update`: the condition of the branch `bne 0x8053cec` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesccm.c:56) (**spec-too-broad**, ct-aes-ccm-lengths)
- `cbc_mac_update_zero_padding`: the condition of the branch `cbnz r3, 0x8053dae` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesccm.c:131) (**spec-too-broad**, ct-aes-ccm-lengths)
- `cbc_mac_final`: the condition of the branch `cbnz r5, 0x8053f24` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesccm.c:143) (**spec-too-broad**, ct-aes-ccm-lengths)
- `aes_ccm_init`: the condition of the branch `bne 0x8053dfe` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aesccm.c:181) (**spec-too-broad**, ct-aes-ccm-lengths)
- `secp256k1_ec_pubkey_serialize`: the call to secp256k1_fe_impl_normalize_var may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_impl_normalize_var is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/eckey_impl.h:41) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_ec_pubkey_create`: the call to secp256k1_ge_to_bytes may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_ge_to_bytes is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:247) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_context_randomize`: the condition of the branch `cbnz r4, 0x80a396e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:757) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_context_writable_randomize`: not constant time (**declassified-by-design**, ct-randomness)
- `bn_cmov`: the condition of the branch `beq 0x808b66c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:308) (**timing-leak**, ct-assert-branch)
- `bn_cnegate`: the condition of the branch `beq 0x808bdfc` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:328) (**timing-leak**, ct-assert-branch)
- `bn_mod`: not constant time (**timing-leak**, ct-assert-branch)
- `bn_multiply`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:570) (**timing-leak**, ct-table-index)
- `point_add`: not constant time (**timing-leak**, ct-table-index)
- `point_double`: the condition of the branch `cbz r0, 0x808fef6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:100) (**cverif-false-alarm**, ct-coarse-memory)
- `point_multiply`: the condition of the branch `beq 0x80908a6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:416) (**declassified-by-design**, ct-key-validity)
- `point_is_infinity`: the condition of the branch `cbz r0, 0x808fe7a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:147) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_equal`: the condition of the branch `cbz r0, 0x8090068` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:152) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_negative_of`: the condition of the branch `cbnz r0, 0x80900ae` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:159) (**cverif-false-alarm**, ct-coarse-memory)
- `scalar_multiply`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdh_multiply`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdsa_sign_digest`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdsa_get_public_key33`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdsa_get_public_key65`: not constant time (**declassified-by-design**, ct-key-validity)
- `ed25519_cosi_sign`: the condition of the branch `cbnz r0, 0x8094cb4` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/ed25519.c:81) (**declassified-by-design**, ct-key-validity)
- `aes_encrypt_key128`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:99) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt_key192`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:148) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt_key256`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:200) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt`: the condition of the branch `beq 0x8089f0a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_decrypt_key128`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:324) (**timing-leak**, ct-aes-key-expansion)
- `aes_decrypt_key192`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:410) (**timing-leak**, ct-aes-key-expansion)
- `aes_decrypt_key256`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:510) (**timing-leak**, ct-aes-key-expansion)
- `aes_decrypt`: the condition of the branch `beq 0x808a1fc` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aescrypt.c:239) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_cbc_encrypt`: argument 3 of the call to aes_encrypt points to secret memory, and aes_encrypt is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aes_modes.c:336) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_cbc_decrypt`: argument 3 of the call to aes_decrypt points to secret memory, and aes_decrypt is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aes_modes.c:432) (**spec-too-broad**, ct-aes-encrypt-length)
- `zkp_ecdsa_get_public_key33`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `zkp_ecdsa_get_public_key65`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `zkp_ecdsa_sign_digest`: argument 1 of the call to <indirect call> depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_ecdsa.c:255) (**cverif-false-alarm**, ct-indirect-callback)
- `zkp_ecdh_multiply`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_k_random`: the condition of the branch `bne 0x808fd8c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:184) (**declassified-by-design**, ct-randomness)
- `curve_to_jacobian`: not constant time (**timing-leak**, ct-table-index)
- `jacobian_to_curve`: not constant time (**timing-leak**, ct-table-index)
- `point_jacobian_add`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `point_jacobian_double`: not constant time (**timing-leak**, ct-table-index)
- `tc_ecdh_multiply`: the condition of the branch `cbz r0, 0x8091182` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:647) (**declassified-by-design**, ct-key-validity)
- `tc_ecdsa_sign_digest`: the condition of the branch `bne 0x8090bfa` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:698) (**declassified-by-design**, ct-key-validity)
- `tc_ecdsa_get_public_key33`: the condition of the branch `cbz r0, 0x8090c6a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:796) (**declassified-by-design**, ct-key-validity)
- `tc_ecdsa_get_public_key65`: the condition of the branch `cbz r0, 0x8090d22` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:822) (**declassified-by-design**, ct-key-validity)
- `secp256k1_callback_call`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:93) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_pubkey_load`: the call to secp256k1_ge_from_storage may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_ge_from_storage is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/group_impl.h:994) (**declassified-by-design**, ct-libsecp-by-design)
- `nonce_function_rfc6979`: the call to secp256k1_scalar_set_b32 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_scalar_set_b32 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:486) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_ecdsa_sign_inner`: argument 2 of the call to secp256k1_scalar_set_b32_seckey points to secret memory, and secp256k1_scalar_set_b32_seckey is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:535) (**cverif-false-alarm**, ct-indirect-callback)
- `secp256k1_ec_pubkey_create_helper`: argument 2 of the call to secp256k1_scalar_set_b32_seckey points to secret memory, and secp256k1_scalar_set_b32_seckey is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:603) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_ec_seckey_tweak_add_helper`: argument 2 of the call to secp256k1_scalar_set_b32 points to secret memory, and secp256k1_scalar_set_b32 is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:666) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_ec_pubkey_tweak_add_helper`: argument 2 of the call to secp256k1_scalar_set_b32 points to secret memory, and secp256k1_scalar_set_b32 is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:691) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_ecdh`: argument 2 of the call to secp256k1_scalar_set_b32 points to secret memory, and secp256k1_scalar_set_b32 is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/ecdh/main_impl.h:49) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_ecdsa_recoverable_signature_serialize_compact`: the call to secp256k1_scalar_get_b32 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_scalar_get_b32 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/recovery/main_impl.h:69) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_ecdsa_sign_recoverable`: the condition of the branch `cbnz r7, 0x80a3bec` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/recovery/main_impl.h:127) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_xonly_pubkey_serialize`: the call to secp256k1_fe_impl_get_b32 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_impl_get_b32 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:55) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_xonly_pubkey_from_pubkey`: the call to secp256k1_ge_to_bytes may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_ge_to_bytes is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:247) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_keypair_create`: the call to secp256k1_scalar_get_b32 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_scalar_get_b32 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:157) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_keypair_sec`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_keypair_xonly_pub`: the call to secp256k1_ge_to_bytes may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_ge_to_bytes is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:247) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_keypair_xonly_tweak_add`: the call to secp256k1_scalar_negate may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_scalar_negate is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:270) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_extrakeys_ge_even_y`: the condition of the branch `beq 0x80a15c6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:92) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_keypair_load`: argument 2 of the call to secp256k1_scalar_set_b32_seckey points to secret memory, and secp256k1_scalar_set_b32_seckey is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:165) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_schnorrsig_sign32`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `nonce_function_bip340`: the condition of the branch `bne 0x809c382` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:275) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_schnorrsig_challenge`: the call to secp256k1_scalar_set_b32 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_scalar_set_b32 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/schnorrsig/main_impl.h:132) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_schnorrsig_sign_internal`: the condition of the branch `cbnz r3, 0x80a30ee` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/schnorrsig/main_impl.h:148) (**cverif-false-alarm**, ct-coarse-memory)
- `zkp_bip340_get_public_key`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `zkp_bip340_sign_digest`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `zkp_bip340_tweak_private_key`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)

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
| verify | cverif on the published bytes, 2 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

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
