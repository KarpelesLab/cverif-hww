# trezor/t1b1 1.14.3

Verified on 2026-12-29 with cverif 0.2.9.

## Result

| | |
|---|---|
| functions | 981 proved, 124 bounded, 3 mismatch, 84 inconclusive, 2 unsupported |
| code bytes proved | 363344 of 497957 (73.0%) |
| source statements and branches proved | 19916 of 25854 (77.0%) |
| initialised data | 807 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 3 cverif-false-alarm.

- `secp256k1_ec_pubkey_parse` at 0x80182d4: binary calls secp256k1_fe_impl_negate_unchecked, which the source does not call at this point (**cverif-false-alarm**, pubkey-parse-callee-clobber)
- `fsm_msgRebootToBootloader` at 0x801cff8: binary calls __stack_chk_fail where the source is calling explicit_bzero (**cverif-false-alarm**, stack-guard-oled)
- `protectPinUiCallback` at 0x8023070: binary omits the source's 4-byte write to the volatile object at 0x40020418 (**cverif-false-alarm**, stack-guard-oled)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/trezor-storage.ct`, `ct/trezor-se.ct` (46 marks placed; 44 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 9 bounded, 31 inconclusive, 85 proved, 91 violation.

- `random_buffer`: the condition of the branch `bne 0x804e9ea` depends on secrets (rng.c:29) (**declassified-by-design**, ct-random-z)
- `bn_mult_k`: not constant time (**timing-leak**, ct-umull)
- `bn_multiply`: the address of a 4-byte load depends on secrets (../vendor/trezor-crypto/bignum.c:570) (**timing-leak**, ct-table-index)
- `bn_reduce`: not constant time (**timing-leak**, ct-umull)
- `bn_fast_mod`: `umull r5, r8, r7, r5` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (../vendor/trezor-crypto/bignum.c:787) (**timing-leak**, ct-umull)
- `bn_addmod`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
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
- `memzero`: argument 1 (a pointer) of the call to explicit_bzero depends on secrets (../vendor/trezor-crypto/memzero.c:55) (**cverif-false-alarm**, ct-explicit-bzero)
- `ed25519_publickey`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `ed25519_publickey_ext`: not constant time, memzero checked separately for public argument values and this caller's memory (**timing-leak**, ct-umull)
- `ed25519_sign`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `ed25519_sign_ext`: not constant time, memzero checked separately for public argument values and this caller's memory (**timing-leak**, ct-umull)
- `curve25519_scalarmult`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `curve25519_scalarmult_basepoint`: not constant time, memzero checked separately for public argument values and this caller's memory (**timing-leak**, ct-umull)
- `secp256k1_ec_pubkey_serialize`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_ec_pubkey_create`: not constant time (**timing-leak**, ct-field-asm)
- `secp256k1_callback_call`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/util.h:93) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_fe_impl_normalize_var`: the condition of the branch `beq 0x8011900` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/field_10x26_impl.h:155) (**declassified-by-design**, ct-schnorr-r-declassified)
- `secp256k1_scalar_mul`: `umull r2, r4, r7, r0` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/scalar_8x32_impl.h:418) (**timing-leak**, ct-umull)
- `secp256k1_scalar_split_lambda`: `umull r2, r4, r7, r0` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/scalar_8x32_impl.h:418) (**timing-leak**, ct-umull)
- `secp256k1_scalar_mul_512`: `umull r3, r4, r3, r4` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/scalar_8x32_impl.h:553) (**timing-leak**, ct-umull)
- `secp256k1_ge_set_gej`: the call to secp256k1_fe_sqr_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_sqr_inner is not checked as constant time for that (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/field_10x26_impl.h:1011) (**timing-leak**, ct-field-asm)
- `secp256k1_gej_double`: the call to secp256k1_fe_mul_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_mul_inner is not checked as constant time for that (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/field_10x26_impl.h:1007) (**timing-leak**, ct-field-asm)
- `secp256k1_gej_add_ge`: the call to secp256k1_fe_sqr_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_sqr_inner is not checked as constant time for that (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/field_10x26_impl.h:1011) (**timing-leak**, ct-field-asm)
- `secp256k1_gej_rescale`: the call to secp256k1_fe_sqr_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_sqr_inner is not checked as constant time for that (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/field_10x26_impl.h:1011) (**timing-leak**, ct-field-asm)
- `secp256k1_ecmult`: the condition of the branch `cbnz r0, 0x8017628` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/ecmult_impl.h:270) (**spec-too-broad**, ct-public-tweak)
- `secp256k1_ecmult_const`: the call to secp256k1_fe_sqr_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_sqr_inner is not checked as constant time for that (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/field_10x26_impl.h:1011) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_ecmult_gen`: not constant time (**timing-leak**, ct-field-asm)
- `secp256k1_pubkey_load`: the condition of the branch `bne 0x8015972` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/secp256k1.c:242) (**spec-too-broad**, ct-keypair-public)
- `secp256k1_ecdsa_sign_inner`: the condition of the branch `cbnz r0, 0x8017d0c` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/secp256k1.c:547) (**cverif-false-alarm**, ct-indirect-callback)
- `secp256k1_ec_pubkey_create_helper`: not constant time (**timing-leak**, ct-field-asm)
- `secp256k1_ec_pubkey_tweak_add_helper`: the condition of the branch `cbz r3, 0x80178fc` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/secp256k1.c:692) (**spec-too-broad**, ct-public-tweak)
- `secp256k1_ecdh`: the call to <indirect call> may read secrets from memory (stored there by this function, or by a call it gave secrets to), and <indirect call> is not checked as constant time for that (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/modules/ecdh/main_impl.h:63) (**cverif-false-alarm**, ct-indirect-callback)
- `secp256k1_ecdsa_recoverable_signature_serialize_compact`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_ecdsa_sign_recoverable`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_xonly_pubkey_serialize`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_keypair_create`: not constant time (**timing-leak**, ct-field-asm)
- `secp256k1_keypair_sec`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_keypair_xonly_pub`: not constant time (**cverif-false-alarm**, ct-path-constant)
- `secp256k1_keypair_xonly_tweak_add`: not constant time (**declassified-by-design**, ct-secp-declassify)
- `secp256k1_extrakeys_ge_even_y`: the condition of the branch `beq 0x801645a` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:92) (**declassified-by-design**, ct-xonly-parity)
- `secp256k1_keypair_load`: the condition of the branch `cbnz r0, 0x80159ee` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:169) (**declassified-by-design**, ct-secp-declassify)
- `secp256k1_schnorrsig_sign32`: not constant time (**declassified-by-design**, ct-xonly-parity)
- `secp256k1_schnorrsig_sign_internal`: the condition of the branch `bpl 0x8018016` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/modules/schnorrsig/main_impl.h:161) (**declassified-by-design**, ct-xonly-parity)
- `zkp_bip340_sign_digest`: the condition of the branch `beq 0x8019272` depends on secrets (../vendor/trezor-crypto/zkp_bip340.c:126) (**declassified-by-design**, ct-key-validity)
- `zkp_bip340_tweak_private_key`: the condition of the branch `bne 0x801965e` depends on secrets (../vendor/trezor-crypto/zkp_bip340.c:312) (**declassified-by-design**, ct-key-validity)
- `zkp_ecdsa_get_public_key33`: the condition of the branch `bne 0x8019a86` depends on secrets (../vendor/trezor-crypto/zkp_ecdsa.c:85) (**declassified-by-design**, ct-key-validity)
- `zkp_ecdsa_get_public_key65`: the condition of the branch `bne 0x8019b48` depends on secrets (../vendor/trezor-crypto/zkp_ecdsa.c:142) (**declassified-by-design**, ct-key-validity)
- `zkp_ecdsa_sign_digest`: argument 1 of the call to <indirect call> depends on secrets (../vendor/trezor-crypto/zkp_ecdsa.c:255) (**declassified-by-design**, ct-key-validity)
- `zkp_ecdh_multiply`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `aes_encrypt_key256`: the address of a 1-byte load depends on secrets (../vendor/trezor-crypto/aes/aeskey.c:200) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt`: the condition of the branch `beq 0x8043e42` depends on secrets (../vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-cbc-status)
- `aes_decrypt_key256`: the address of a 1-byte load depends on secrets (../vendor/trezor-crypto/aes/aeskey.c:510) (**timing-leak**, ct-aes-key-expansion)
- `aes_decrypt`: the condition of the branch `beq 0x8044134` depends on secrets (../vendor/trezor-crypto/aes/aescrypt.c:239) (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_encrypt`: argument 3 of the call to aes_encrypt points to secret memory, and aes_encrypt is not known to be constant time (../vendor/trezor-crypto/aes/aes_modes.c:336) (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_decrypt`: not constant time (**spec-too-broad**, ct-aes-cbc-status)
- `bn_multiply_reduce_step`: `umull r3, r9, r0, r3` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (../vendor/trezor-crypto/bignum.c:650) (**timing-leak**, ct-umull)
- `curve_to_jacobian`: the condition of the branch `bne 0x8035a1c` depends on secrets (../vendor/trezor-crypto/ecdsa.c:184) (**declassified-by-design**, ct-random-z)
- `tc_ecdsa_sign_digest`: the condition of the branch `bne 0x8036284` depends on secrets (../vendor/trezor-crypto/ecdsa.c:698) (**declassified-by-design**, ct-nonce-retry)
- `curve25519_scalar_product`: `umull r3, r5, r2, r3` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (../vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:98) (**timing-leak**, ct-umull)
- `curve25519_mul`: `umull r1, r4, r2, r10` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (../vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:192) (**timing-leak**, ct-umull)
- `curve25519_square`: `umull r2, r1, r3, r10` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (../vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:285) (**timing-leak**, ct-umull)
- `curve25519_recip`: `umull r2, r1, r3, r9` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (../vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:359) (**timing-leak**, ct-umull)
- `barrett_reduce256_modm`: `umull r3, r6, r3, r9` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (../vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:76) (**timing-leak**, ct-umull)
- `mul256_modm`: `umull r6, r7, r8, lr` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (../vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:200) (**timing-leak**, ct-umull)
- `expand256_modm`: not constant time (**timing-leak**, ct-umull)
- `ge25519_p1p1_to_partial`: not constant time (**timing-leak**, ct-umull)
- `ge25519_p1p1_to_full`: not constant time (**timing-leak**, ct-umull)
- `ge25519_full_to_pniels`: not constant time (**timing-leak**, ct-umull)
- `ge25519_double_p1p1`: not constant time (**timing-leak**, ct-umull)
- `ge25519_pnielsadd_p1p1`: not constant time (**timing-leak**, ct-umull)
- `ge25519_double_partial`: not constant time (**timing-leak**, ct-umull)
- `ge25519_double`: not constant time (**timing-leak**, ct-umull)
- `ge25519_pnielsadd`: not constant time (**timing-leak**, ct-umull)
- `ge25519_pack`: not constant time (**timing-leak**, ct-umull)
- `ge25519_scalarmult`: not constant time, memzero checked separately for public argument values and this caller's memory (**timing-leak**, ct-umull)
- `ge25519_scalarmult_base_wrapper`: not constant time (**timing-leak**, ct-umull)
- `curve25519_scalarmult_donna`: not constant time (**timing-leak**, ct-umull)
- `ed25519_publickey_keccak`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `ed25519_sign_keccak`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `ed25519_sign_ext_keccak`: not constant time, memzero checked separately for public argument values and this caller's memory (**timing-leak**, ct-umull)
- `sha3_process_block`: the address of a 4-byte load depends on secrets (../vendor/trezor-crypto/sha3.c:246) (**cverif-false-alarm**, ct-explicit-bzero)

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
| verify | cverif on the published bytes, 1 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).
