# trezor/t1b1 1.14.3

Verified on 2026-12-06 with cverif 0.1.5.

## Result

| | |
|---|---|
| functions | 946 proved, 195 bounded, 16 mismatch, 14 inconclusive, 7 unsupported |
| code bytes proved | 326503 of 498909 (65.4%) |
| source statements and branches proved | 15962 of 25791 (61.9%) |
| initialised data | 700 objects compared, 1 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 14 cverif-false-alarm, 2 unspecified-behaviour.

- `msg_read_common` at 0x801aa7c: binary returns without calling explicit_bzero (**cverif-false-alarm**, static-not-escaped)
- `tx_input_verify_nonownership` at 0x8022cd8: binary calls memcmp, which the source does not call at this point (**cverif-false-alarm**, strlen-reused)
- `render_address_dialog` at 0x8024058: argument 2 of call #2 to strncmp: source gives 0x0, binary gives 0x80000000 for r0=0x808ff68 r1=0xa0000006 r2=0xc0000006 r3=0xe0000006 ret0:strlen=0x34 ret1:strncmp=0x800000 ret2:strlen=0x29 ret3:split_message=0x5a418 stk0=0x80000000 mem[0x5a424]=0x60 mem[0x5a425]=0xd8 mem[0x5a426]=0x07 mem[0x5a427]=0x00 mem[0x7d860]=0x02 mem[0x808ffac]=0x00 mem[0x808ffad]=0x00 mem[0x808ffae]=0x00 (**cverif-false-alarm**, strlen-reused)
- `nem_mosaicCompare` at 0x80306bc: binary calls strlen where the source is calling strncmp (**cverif-false-alarm**, pure-call-folded)
- `ed25519_sign_ext` at 0x803adb0: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 833)[31:4]) + 160): source gives 0x61010100, binary gives 0x0 for r0=0x45900426 r2=0x47908c07 r3=0x67900c06 stk0=0xf7f80e07 mem[0x827ef50]=0x00 mem[0x827ef51]=0x01 mem[0x827ef52]=0x01 mem[0x827ef53]=0x61 mem[0x20002678]=0x01 mem[0x20002679]=0x1b mem[0x2000267a]=0x01 mem[0x2000267b]=0x01 (**cverif-false-alarm**, auto-var-init-memset)
- `curve25519_scalarmult_basepoint` at 0x803b1c4: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 337)[31:4]) + 208): source gives 0x5844c53c, binary gives 0x0 for r0=0xdecfe16a r1=0xa1ff6b0 mem[0x20002678]=0x5c mem[0x20002679]=0x48 mem[0x2000267a]=0x50 mem[0x2000267b]=0x30 mem[0x200026f0]=0x54 mem[0x200026f1]=0xce mem[0x200026f2]=0x46 mem[0x200026f3]=0x45 (**cverif-false-alarm**, auto-var-init-memset)
- `ed25519_sign_ext_sha3` at 0x803b638: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 1025)[31:4]) + 160): source gives 0x1f0000, binary gives 0x0 for r0=0x4540b017 r2=0xc3c8000c r3=0xcfcf7f7e stk0=0x7fdfff6f mem[0x20002678]=0x1f mem[0x20002679]=0x1f mem[0x2000267a]=0x1a mem[0x2000267b]=0x1f mem[0x200026f0]=0x1f mem[0x200026f1]=0x1f mem[0x200026f2]=0x1f mem[0x200026f3]=0x1f (**cverif-false-alarm**, auto-var-init-memset)
- `ed25519_sign_ext_keccak` at 0x803b8e0: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 1025)[31:4]) + 160): source gives 0x1f0000, binary gives 0x0 for r0=0x4540b017 r2=0xc3c8000c r3=0xcfcf7f7e stk0=0x7fdfff6f mem[0x20002678]=0x1f mem[0x20002679]=0x1f mem[0x2000267a]=0x1a mem[0x2000267b]=0x1f mem[0x200026f0]=0x1f mem[0x200026f1]=0x1f mem[0x200026f2]=0x1f mem[0x200026f3]=0x1f (**cverif-false-alarm**, auto-var-init-memset)
- `ed25519_scalarmult_keccak` at 0x803ba80: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 441)[31:4]) + 160): source gives 0xb0000, binary gives 0x0 for r0=0x80000001 r1=0x80000002 r2=0x80000002 ret5:ge25519_unpack_negative_vartime=0x0 mem[0x20002678]=0x0b mem[0x20002679]=0x0b mem[0x2000267a]=0x0b mem[0x2000267b]=0x0b mem[0x200026f0]=0x1b mem[0x200026f1]=0x0b mem[0x200026f2]=0x1b mem[0x200026f3]=0x0b (**cverif-false-alarm**, auto-var-init-memset)
- `hdnode_from_xpub` at 0x803bfa0: binary returns without calling strcmp (**cverif-false-alarm**, strlen-reused)
- `flash_write_byte` at 0x804cf60: binary reads 1 byte(s) of the volatile object at (r1 + mem0.32[(4*zext32(r0:16) + 134754284)]) (instruction at 0x804cf88) where the source does not (**cverif-false-alarm**, flash-readback)
- `flash_write_word` at 0x804cfc0: binary reads 4 byte(s) of the volatile object at (r1 + mem0.32[(4*zext32(r0:16) + 134754284)]) (instruction at 0x804cfee) where the source does not (**cverif-false-alarm**, flash-readback)
- `flash_write_block` at 0x804d024: binary reads 4 byte(s) of the volatile object at (r1 + mem0.32[(4*zext32(r0:16) + 134754284)]) (instruction at 0x804d054) where the source does not (**cverif-false-alarm**, flash-readback)
- `usb_standard_get_descriptor` at 0x804f098: argument 2 of call #1 to memcpy: source gives 0x2001753e, binary gives 0x200175b3 for r0=0x202195a8 r1=0x1901022c r2=0x202195ac r3=0x80040308 ret0:memcpy=0x2001730f mem[0x1901022e]=0x2b mem[0x1901022f]=0x02 mem[0x200171a9]=0x00 mem[0x2001753e]=0x11 mem[0x20017542]=0x00 mem[0x200175ac]=0x90 mem[0x200175ad]=0x86 mem[0x200175ae]=0x4f (**unspecified-behaviour**, usb-buf-alias)
- `webusb_control_vendor_request` at 0x804f624: argument 2 of call #2 to memcpy: source gives 0x8004, binary gives 0xa0080 for r0=0xbdbf860 r1=0x394 r2=0x3fc r3=0x40049b7c ret0:strlen=0x2 ret1:memcpy=0x12 stk0=0x941fff7f mem[0xf]=0x80 mem[0x395]=0x01 mem[0x396]=0x01 mem[0x397]=0x00 mem[0x398]=0x02 mem[0x399]=0x00 mem[0x3fc]=0x0f mem[0x3fd]=0x00 (**cverif-false-alarm**, strlen-reused)
- `flash_area_erase` at 0x804faa8: argument 2 of call #1 to <indirect call>: source gives 0x97b5, binary gives 0x9080 for r0=0x46 r1=0x80000000 mem[0x48]=0x00 mem[0x49]=0x00 mem[0x4c]=0x00 mem[0x4d]=0x20 mem[0x50]=0x00 mem[0x51]=0x10 mem[0x54]=0x80 mem[0x55]=0x60 (**unspecified-behaviour**, flash-area-oob)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/trezor-storage.ct` (46 marks placed; 19 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 10 bounded, 5 inconclusive, 57 proved, 88 violation.

- `memzero`: argument 1 of the call to explicit_bzero depends on secrets (../vendor/trezor-crypto/memzero.c:55) (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Init_ex`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Update`: the condition of the branch `beq 0x803f8a6` depends on secrets (../vendor/trezor-crypto/sha2.c:860) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Final`: the address of a 1-byte store depends on secrets (../vendor/trezor-crypto/sha2.c:916) (**cverif-false-alarm**, ct-explicit-bzero)
- `sha512_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha512_Update`: the condition of the branch `beq 0x8040384` depends on secrets (../vendor/trezor-crypto/sha2.c:1174) (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Final`: the address of a 1-byte store depends on secrets (../vendor/trezor-crypto/sha2.c:1228) (**cverif-false-alarm**, ct-explicit-bzero)
- `sha512_Raw`: the condition of the branch `bcs 0x80404d0` depends on secrets (../vendor/trezor-crypto/sha2.c:1210) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_context_writable_randomize`: the call to random_buffer may read secrets from memory (stored there by this function, or by a call it gave secrets to), and random_buffer is not checked as constant time for that (../vendor/trezor-crypto/zkp_context.c:46) (**cverif-false-alarm**, ct-random-buffer)
- `zkp_bip340_sign_digest`: the condition of the branch `beq 0x8019272` depends on secrets (../vendor/trezor-crypto/zkp_bip340.c:126) (**cverif-false-alarm**, ct-cross-group)
- `zkp_bip340_tweak_private_key`: the condition of the branch `bne 0x801965e` depends on secrets (../vendor/trezor-crypto/zkp_bip340.c:312) (**cverif-false-alarm**, ct-cross-group)
- `bn_mod`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `bn_multiply`: `umlal r3, r5, lr, r12` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (../vendor/trezor-crypto/bignum.c:570) (**timing-leak**, ct-umull)
- `bn_reduce`: not constant time (**timing-leak**, ct-umull)
- `sha3_Update`: not constant time (**cverif-false-alarm**, ct-canary-call)
- `keccak_Final`: the condition of the branch `blt 0x8041134` depends on secrets (../vendor/trezor-crypto/sha3.c:380) (**cverif-false-alarm**, ct-coarse-memory)
- `keccak_512`: not constant time (**cverif-false-alarm**, ct-canary-call)
- `point_multiply`: the condition of the branch `beq 0x8035f98` depends on secrets (../vendor/trezor-crypto/ecdsa.c:416) (**declassified-by-design**, ct-key-validity)
- `ecdh_multiply`: the condition of the branch `cbnz r0, 0x8037266` depends on secrets (../vendor/trezor-crypto/ecdsa.c:647) (**declassified-by-design**, ct-key-validity)
- `ecdsa_sign_digest`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `ecdsa_get_public_key33`: the condition of the branch `cbnz r0, 0x8036d9a` depends on secrets (../vendor/trezor-crypto/ecdsa.c:796) (**declassified-by-design**, ct-key-validity)
- `ecdsa_get_public_key65`: the condition of the branch `cbnz r0, 0x8036e76` depends on secrets (../vendor/trezor-crypto/ecdsa.c:822) (**declassified-by-design**, ct-key-validity)
- `ed25519_publickey`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ed25519_sign`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `curve25519_scalarmult`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `zkp_ecdsa_get_public_key33`: the condition of the branch `bne 0x8019a86` depends on secrets (../vendor/trezor-crypto/zkp_ecdsa.c:85) (**cverif-false-alarm**, ct-cross-group)
- `zkp_ecdsa_get_public_key65`: the condition of the branch `bne 0x8019b48` depends on secrets (../vendor/trezor-crypto/zkp_ecdsa.c:142) (**cverif-false-alarm**, ct-cross-group)
- `zkp_ecdh_multiply`: not constant time (**cverif-false-alarm**, ct-cross-group)
- `aes_encrypt`: the condition of the branch `beq 0x8043e42` depends on secrets (../vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_encrypt`: the condition of the branch `bne 0x80447c4` depends on secrets (../vendor/trezor-crypto/aes/aes_modes.c:354) (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_decrypt`: the condition of the branch `bne 0x8044942` depends on secrets (../vendor/trezor-crypto/aes/aes_modes.c:447) (**spec-too-broad**, ct-aes-cbc-status)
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
- `tc_ecdsa_sign_digest`: the condition of the branch `bne 0x8036284` depends on secrets (../vendor/trezor-crypto/ecdsa.c:698) (**cverif-false-alarm**, ct-coarse-memory)
- `update_k`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `curve25519_scalar_product`: `umull r3, r5, r2, r3` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (../vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:98) (**timing-leak**, ct-umull)
- `curve25519_mul`: `umull r1, r4, r2, r10` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (../vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:192) (**timing-leak**, ct-umull)
- `curve25519_square`: `umull r2, r1, r3, r10` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (../vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:285) (**timing-leak**, ct-umull)
- `curve25519_scalarmult_donna`: not constant time (**timing-leak**, ct-umull)
- `ed25519_publickey_keccak`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ed25519_sign_keccak`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha3_process_block`: the condition of the branch `bls 0x8040a74` depends on secrets (../vendor/trezor-crypto/sha3.c:256) (**cverif-false-alarm**, ct-coarse-memory)
- `ECRYPT_encrypt_bytes`: `ldr r3, [sp, #16]` in an IT block is conditional on secrets and does not take the same time executed or not on the Cortex-M3 (../vendor/trezor-crypto/chacha20poly1305/chacha_merged.c:164) (**spec-too-broad**, ct-chacha-counter)
- `rfc7539_init`: not constant time (**spec-too-broad**, ct-chacha-counter)
- `secp256k1_callback_call`: the target of a computed jump or call depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/util.h:93) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_ec_pubkey_create`: not constant time (**timing-leak**, ct-field-asm)
- `secp256k1_fe_impl_normalize_var`: the condition of the branch `beq 0x8011900` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/field_10x26_impl.h:155) (**declassified-by-design**, ct-schnorr-r-declassified)
- `secp256k1_scalar_mul`: `umull r2, lr, r2, r1` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/scalar_8x32_impl.h:426) (**timing-leak**, ct-umull)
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
- `secp256k1_keypair_xonly_tweak_add`: the condition of the branch `bne 0x80190a6` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:269) (**declassified-by-design**, ct-xonly-parity)
- `secp256k1_extrakeys_ge_even_y`: the condition of the branch `beq 0x801645a` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:92) (**declassified-by-design**, ct-xonly-parity)
- `secp256k1_keypair_load`: the condition of the branch `cbz r0, 0x80159ba` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:185) (**spec-too-broad**, ct-keypair-public)
- `secp256k1_schnorrsig_sign32`: not constant time (**declassified-by-design**, ct-xonly-parity)
- `nonce_function_bip340`: the condition of the branch `bne 0x80174e0` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/modules/schnorrsig/main_impl.h:85) (**cverif-false-alarm**, ct-coarse-memory)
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
