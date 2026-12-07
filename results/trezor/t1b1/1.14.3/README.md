# trezor/t1b1 1.14.3

Verified on 2026-12-08 with cverif 0.1.8.

## Result

| | |
|---|---|
| functions | 975 proved, 150 bounded, 7 mismatch, 10 inconclusive, 6 unsupported |
| code bytes proved | 354171 of 498911 (71.0%) |
| source statements and branches proved | 18206 of 25774 (70.6%) |
| initialised data | 700 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 5 cverif-false-alarm, 2 unspecified-behaviour.

- `secp256k1_ec_pubkey_parse` at 0x80182d4: memory at return: 1-byte value stored at 0x805cb82: source gives 0x1, binary gives 0x70 for r0=0x800000fc r1=0x0 r2=0x80000002 mem[0x805cbf0]=0x4f mem[0x805cbf1]=0x52 mem[0x805cbf3]=0x54 mem[0x8000019c]=0xd1 mem[0x8000019d]=0x1c mem[0x8000019e]=0x01 mem[0x8000019f]=0x08 mem[0x800001a0]=0xcc (**cverif-false-alarm**, literal-callback-write)
- `flash_write_byte` at 0x804cf60: binary reads 1 byte(s) of the volatile object at (r1 + mem0.32[(4*zext32(r0:16) + 134754284)]) (instruction at 0x804cf88) where the source does not (**cverif-false-alarm**, flash-readback)
- `flash_write_word` at 0x804cfc0: binary reads 4 byte(s) of the volatile object at (r1 + mem0.32[(4*zext32(r0:16) + 134754284)]) (instruction at 0x804cfee) where the source does not (**cverif-false-alarm**, flash-readback)
- `flash_write_block` at 0x804d024: binary reads 4 byte(s) of the volatile object at (r1 + mem0.32[(4*zext32(r0:16) + 134754284)]) (instruction at 0x804d054) where the source does not (**cverif-false-alarm**, flash-readback)
- `usb_standard_get_descriptor` at 0x804f098: argument 2 of call #1 to memcpy: source gives 0xa0012db3, binary gives 0x200175b4 for r0=0xf1e603a8 r1=0xbde5fde6 r2=0xf1e603ac r3=0x80384300 ret0:memcpy=0xa0012d8c mem[0x200171a9]=0x00 mem[0x200175ac]=0x00 mem[0x200175ad]=0x17 mem[0x200175ae]=0x20 mem[0x200175af]=0x40 mem[0x200175b0]=0x01 mem[0x200175b1]=0x17 mem[0x200175b2]=0x20 (**unspecified-behaviour**, usb-buf-alias)
- `webusb_control_vendor_request` at 0x804f624: memory at return: 2-byte value stored at r3: source gives 0xf4, binary gives 0xf1 for r0=0x4bfff860 r1=0x44a6cb86 r2=0x7c r3=0x8007f57c ret0:strlen=0x7000ffee ret1:memcpy=0x80000023 stk0=0x41fff7f mem[0x7c]=0x20 mem[0x7d]=0x00 mem[0x7e]=0x00 mem[0x7f]=0x80 mem[0x200171a9]=0x00 mem[0x20017591]=0x04 mem[0x200175ac]=0x3c mem[0x200175ad]=0x10 (**cverif-false-alarm**, store-before-copy)
- `flash_area_erase` at 0x804faa8: argument 2 of call #1 to <indirect call>: source gives 0xe639, binary gives 0x600 for r0=0x62 r1=0x1 mem[0x64]=0x00 mem[0x65]=0x00 mem[0x68]=0x00 mem[0x69]=0x04 mem[0x6c]=0x00 mem[0x6d]=0x02 mem[0x70]=0x00 mem[0x71]=0x00 (**unspecified-behaviour**, flash-area-oob)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/trezor-storage.ct` (46 marks placed; 19 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 9 bounded, 2 inconclusive, 72 proved, 122 violation.

- `memzero`: argument 1 (a pointer) of the call to explicit_bzero depends on secrets (../vendor/trezor-crypto/memzero.c:55) (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Init_ex`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Update`: the condition of the branch `beq 0x803f8a6` depends on secrets (../vendor/trezor-crypto/sha2.c:860) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Final`: the address of a 1-byte store depends on secrets (../vendor/trezor-crypto/sha2.c:916) (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha512_Update`: the condition of the branch `beq 0x8040384` depends on secrets (../vendor/trezor-crypto/sha2.c:1174) (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Final`: the address of a 1-byte store depends on secrets (../vendor/trezor-crypto/sha2.c:1228) (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Raw`: the condition of the branch `bcs 0x80404d0` depends on secrets (../vendor/trezor-crypto/sha2.c:1210) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_context_writable_randomize`: the call to random_buffer may read secrets from memory (stored there by this function, or by a call it gave secrets to), and random_buffer is not checked as constant time for that (../vendor/trezor-crypto/zkp_context.c:46) (**cverif-false-alarm**, ct-random-buffer)
- `zkp_bip340_sign_digest`: the condition of the branch `beq 0x8019272` depends on secrets (../vendor/trezor-crypto/zkp_bip340.c:126) (**declassified-by-design**, ct-key-validity)
- `zkp_bip340_tweak_private_key`: the condition of the branch `bne 0x801965e` depends on secrets (../vendor/trezor-crypto/zkp_bip340.c:312) (**declassified-by-design**, ct-key-validity)
- `bn_cnegate`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `bn_mult_k`: not constant time (**timing-leak**, ct-umull)
- `bn_mod`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `bn_multiply`: the address of a 4-byte load depends on secrets (../vendor/trezor-crypto/bignum.c:570) (**timing-leak**, ct-table-index)
- `bn_reduce`: not constant time (**timing-leak**, ct-umull)
- `bn_fast_mod`: `umull r5, r8, r7, r5` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (../vendor/trezor-crypto/bignum.c:787) (**timing-leak**, ct-umull)
- `bn_addmod`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `sha3_512_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha3_Update`: the condition of the branch `blt 0x804104a` depends on secrets (../vendor/trezor-crypto/sha3.c:306) (**cverif-false-alarm**, ct-coarse-memory)
- `keccak_Final`: the condition of the branch `blt 0x8041134` depends on secrets (../vendor/trezor-crypto/sha3.c:380) (**cverif-false-alarm**, ct-coarse-memory)
- `keccak_512`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `point_add`: the condition of the branch `bne 0x8035986` depends on secrets (../vendor/trezor-crypto/ecdsa.c:147) (**cverif-false-alarm**, ct-coarse-memory)
- `point_double`: the condition of the branch `bne 0x80357e0` depends on secrets (../vendor/trezor-crypto/ecdsa.c:147) (**cverif-false-alarm**, ct-coarse-memory)
- `point_multiply`: the condition of the branch `beq 0x8035f98` depends on secrets (../vendor/trezor-crypto/ecdsa.c:416) (**declassified-by-design**, ct-key-validity)
- `ecdh_multiply`: the condition of the branch `cbnz r0, 0x8037266` depends on secrets (../vendor/trezor-crypto/ecdsa.c:647) (**declassified-by-design**, ct-key-validity)
- `ecdsa_sign_digest`: not constant time (**declassified-by-design**, ct-nonce-retry)
- `ecdsa_get_public_key33`: the condition of the branch `cbnz r0, 0x8036d9a` depends on secrets (../vendor/trezor-crypto/ecdsa.c:796) (**declassified-by-design**, ct-key-validity)
- `ecdsa_get_public_key65`: the condition of the branch `cbnz r0, 0x8036e76` depends on secrets (../vendor/trezor-crypto/ecdsa.c:822) (**declassified-by-design**, ct-key-validity)
- `ed25519_publickey`: not constant time (**timing-leak**, ct-umull)
- `ed25519_sign`: not constant time (**timing-leak**, ct-umull)
- `ed25519_sign_ext`: not constant time (**timing-leak**, ct-umull)
- `curve25519_scalarmult`: not constant time (**timing-leak**, ct-umull)
- `curve25519_scalarmult_basepoint`: not constant time (**timing-leak**, ct-umull)
- `zkp_ecdsa_get_public_key33`: the condition of the branch `bne 0x8019a86` depends on secrets (../vendor/trezor-crypto/zkp_ecdsa.c:85) (**declassified-by-design**, ct-key-validity)
- `zkp_ecdsa_get_public_key65`: the condition of the branch `bne 0x8019b48` depends on secrets (../vendor/trezor-crypto/zkp_ecdsa.c:142) (**declassified-by-design**, ct-key-validity)
- `zkp_ecdsa_sign_digest`: the condition of the branch `beq 0x8019c54` depends on secrets (../vendor/trezor-crypto/zkp_ecdsa.c:229) (**declassified-by-design**, ct-key-validity)
- `zkp_ecdh_multiply`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `aes_encrypt`: the condition of the branch `beq 0x8043e42` depends on secrets (../vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-cbc-status)
- `aes_decrypt`: the condition of the branch `beq 0x8044134` depends on secrets (../vendor/trezor-crypto/aes/aescrypt.c:239) (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_encrypt`: not constant time (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_decrypt`: not constant time (**spec-too-broad**, ct-aes-cbc-status)
- `hmac_sha256_Final`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha256`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `hmac_sha512_Final`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha512`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `bn_multiply_reduce_step`: `umull r3, r9, r0, r3` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (../vendor/trezor-crypto/bignum.c:650) (**timing-leak**, ct-umull)
- `hmac_drbg_init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_drbg_reseed`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_drbg_generate`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `init_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_k_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `curve_to_jacobian`: the call to random_buffer may read secrets from memory (stored there by this function, or by a call it gave secrets to), and random_buffer is not checked as constant time for that (../vendor/trezor-crypto/rand.h:38) (**cverif-false-alarm**, ct-random-buffer)
- `point_jacobian_add`: the condition of the branch `bne 0x8035d0e` depends on secrets (../vendor/trezor-crypto/ecdsa.c:269) (**cverif-false-alarm**, ct-coarse-memory)
- `tc_ecdsa_sign_digest`: the condition of the branch `bne 0x8036264` depends on secrets (../vendor/trezor-crypto/ecdsa.c:712) (**declassified-by-design**, ct-nonce-retry)
- `update_k`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `curve25519_scalar_product`: `umull r3, r5, r2, r3` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (../vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:98) (**timing-leak**, ct-umull)
- `curve25519_mul`: `umull r1, r4, r2, r10` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (../vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:192) (**timing-leak**, ct-umull)
- `curve25519_square`: `umull r2, r1, r3, r10` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (../vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:285) (**timing-leak**, ct-umull)
- `curve25519_recip`: `umull r2, r1, r3, r9` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (../vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:359) (**timing-leak**, ct-umull)
- `barrett_reduce256_modm`: `umull r3, r6, r3, r9` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (../vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:76) (**timing-leak**, ct-umull)
- `mul256_modm`: `umull r6, r7, r8, lr` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (../vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:200) (**timing-leak**, ct-umull)
- `expand256_modm`: the call to U8TO32_LE may read secrets from memory (stored there by this function, or by a call it gave secrets to), and U8TO32_LE is not checked as constant time for that (../vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:244) (**cverif-false-alarm**, ct-header-static)
- `expand_raw256_modm`: the call to U8TO32_LE may read secrets from memory (stored there by this function, or by a call it gave secrets to), and U8TO32_LE is not checked as constant time for that (../vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:293) (**cverif-false-alarm**, ct-header-static)
- `contract256_modm`: argument 2 of the call to U32TO8_LE depends on secrets (../vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:326) (**cverif-false-alarm**, ct-header-static)
- `ge25519_p1p1_to_partial`: not constant time (**timing-leak**, ct-umull)
- `ge25519_p1p1_to_full`: not constant time (**timing-leak**, ct-umull)
- `ge25519_full_to_pniels`: not constant time (**timing-leak**, ct-umull)
- `ge25519_double_p1p1`: not constant time (**timing-leak**, ct-umull)
- `ge25519_pnielsadd_p1p1`: not constant time (**timing-leak**, ct-umull)
- `ge25519_double_partial`: not constant time (**timing-leak**, ct-umull)
- `ge25519_double`: not constant time (**timing-leak**, ct-umull)
- `ge25519_pnielsadd`: not constant time (**timing-leak**, ct-umull)
- `ge25519_pack`: not constant time (**timing-leak**, ct-umull)
- `ge25519_set_neutral`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ge25519_scalarmult`: not constant time (**timing-leak**, ct-umull)
- `ge25519_scalarmult_base_wrapper`: not constant time (**timing-leak**, ct-umull)
- `curve25519_scalarmult_donna`: not constant time (**timing-leak**, ct-umull)
- `ed25519_publickey_keccak`: not constant time (**timing-leak**, ct-umull)
- `ed25519_sign_keccak`: not constant time (**timing-leak**, ct-umull)
- `ed25519_sign_ext_keccak`: not constant time (**timing-leak**, ct-umull)
- `sha3_process_block`: the address of a 4-byte load depends on secrets (../vendor/trezor-crypto/sha3.c:246) (**cverif-false-alarm**, ct-explicit-bzero)
- `ECRYPT_encrypt_bytes`: `ldr r3, [sp, #16]` in an IT block is conditional on secrets and does not take the same time executed or not on the Cortex-M3 (../vendor/trezor-crypto/chacha20poly1305/chacha_merged.c:164) (**spec-too-broad**, ct-chacha-counter)
- `rfc7539_init`: not constant time (**spec-too-broad**, ct-chacha-counter)
- `secp256k1_ec_pubkey_create`: not constant time (**timing-leak**, ct-field-asm)
- `secp256k1_callback_call`: the target of a computed jump or call depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/util.h:93) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_fe_impl_normalize_var`: the condition of the branch `beq 0x8011900` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/field_10x26_impl.h:155) (**declassified-by-design**, ct-schnorr-r-declassified)
- `secp256k1_modinv32`: `smull r1, r0, r7, r9` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/modinv32_impl.h:475) (**timing-leak**, ct-umull)
- `secp256k1_modinv32_update_de_30`: `smull r4, r7, lr, r2` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/modinv32_impl.h:429) (**timing-leak**, ct-umull)
- `secp256k1_scalar_mul`: `umull r2, r4, r7, r0` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/scalar_8x32_impl.h:418) (**timing-leak**, ct-umull)
- `secp256k1_scalar_split_lambda`: not constant time (**timing-leak**, ct-umull)
- `secp256k1_scalar_mul_512`: `umull r3, r4, r3, r4` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/scalar_8x32_impl.h:553) (**timing-leak**, ct-umull)
- `secp256k1_ge_set_gej`: the call to secp256k1_fe_sqr_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_sqr_inner is not checked as constant time for that (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/field_10x26_impl.h:1011) (**timing-leak**, ct-field-asm)
- `secp256k1_gej_double`: the call to secp256k1_fe_mul_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_mul_inner is not checked as constant time for that (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/field_10x26_impl.h:1007) (**timing-leak**, ct-field-asm)
- `secp256k1_gej_add_ge`: the call to secp256k1_fe_sqr_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_sqr_inner is not checked as constant time for that (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/field_10x26_impl.h:1011) (**timing-leak**, ct-field-asm)
- `secp256k1_gej_rescale`: the call to secp256k1_fe_sqr_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_sqr_inner is not checked as constant time for that (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/field_10x26_impl.h:1011) (**timing-leak**, ct-field-asm)
- `secp256k1_ecmult`: the condition of the branch `cbnz r0, 0x8017628` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/ecmult_impl.h:270) (**spec-too-broad**, ct-public-tweak)
- `secp256k1_ecmult_const`: the condition of the branch `cbz r4, 0x801701e` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/ecmult_const_impl.h:200) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_ecmult_gen`: not constant time (**timing-leak**, ct-field-asm)
- `secp256k1_sha256_write`: the condition of the branch `bls 0x8013890` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/hash_impl.h:130) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_sha256_finalize`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_hmac_sha256_finalize`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_rfc6979_hmac_sha256_initialize`: argument 1 (a pointer) of the call to memcpy depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/hash_impl.h:133) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_sha256_initialize_tagged`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_pubkey_load`: the condition of the branch `bne 0x8015972` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/secp256k1.c:242) (**spec-too-broad**, ct-keypair-public)
- `nonce_function_rfc6979`: the condition of the branch `cbz r3, 0x8016bcc` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/hash_impl.h:255) (**declassified-by-design**, ct-rfc6979-retry)
- `secp256k1_ecdsa_sign_inner`: argument 3 of the call to <indirect call> points to secret memory, and <indirect call> is not known to be constant time (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/secp256k1.c:540) (**cverif-false-alarm**, ct-indirect-callback)
- `secp256k1_ec_pubkey_create_helper`: not constant time (**timing-leak**, ct-field-asm)
- `secp256k1_ec_pubkey_tweak_add_helper`: the condition of the branch `cbz r3, 0x80178fc` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/secp256k1.c:692) (**spec-too-broad**, ct-public-tweak)
- `secp256k1_ecdh`: the call to <indirect call> may read secrets from memory (stored there by this function, or by a call it gave secrets to), and <indirect call> is not checked as constant time for that (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/modules/ecdh/main_impl.h:63) (**cverif-false-alarm**, ct-indirect-callback)
- `ecdh_hash_function_sha256`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_ecdsa_sign_recoverable`: not constant time (**cverif-false-alarm**, ct-indirect-callback)
- `secp256k1_keypair_create`: not constant time (**timing-leak**, ct-field-asm)
- `secp256k1_keypair_xonly_tweak_add`: the condition of the branch `beq 0x80190d0` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:277) (**declassified-by-design**, ct-secp-declassify)
- `secp256k1_extrakeys_ge_even_y`: the condition of the branch `beq 0x801645a` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:92) (**declassified-by-design**, ct-xonly-parity)
- `secp256k1_keypair_load`: the condition of the branch `cbnz r0, 0x80159ee` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:169) (**declassified-by-design**, ct-secp-declassify)
- `secp256k1_schnorrsig_sign32`: not constant time (**declassified-by-design**, ct-xonly-parity)
- `nonce_function_bip340`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_schnorrsig_challenge`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_schnorrsig_sign_internal`: the condition of the branch `bpl 0x8018016` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/modules/schnorrsig/main_impl.h:161) (**declassified-by-design**, ct-xonly-parity)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://data.trezor.io/firmware/t1b1/trezor-t1b1-1.14.3.bin`, sha256 `617f97211c1e605edc3dc2ebcf00e162f086ab13d596b37acf0932da7e3c748a` |
| header | the signed header's code hashes match the code |
| source | https://github.com/trezor/trezor-firmware.git, tag `legacy/v1.14.3`, commit `4289e23b317e98ab6a5e8237723e0cd57f44934c` (the commit the vendor's release metadata names) |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `70441570da5423051ae7e4e142ae1894748bf0b8d05356e2f9ecb59f991dede2`) |
| bundle | 139 translation units linked into the firmware; relink with a map identical; 120 linked inputs without source (toolchain libraries) |
| toolchain | arm-none-eabi-gcc (Arm GNU Toolchain 13.3.Rel1 (Build arm-13.24)) 13.3.1 20240614 |
| extract | code at 0x8010400, 504024 bytes; every published byte is in a section of the ELF verified |
| verify | cverif on the published bytes, 5 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).
