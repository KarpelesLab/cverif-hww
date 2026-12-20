# trezor/t1b1 1.14.3

Verified on 2026-12-21 with cverif 0.2.4.

## Result

| | |
|---|---|
| functions | 985 proved, 184 bounded, 1 mismatch, 84 inconclusive, 5 unsupported |
| code bytes proved | 355877 of 497963 (71.5%) |
| source statements and branches proved | 18665 of 25853 (72.2%) |
| initialised data | 807 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 1 cverif-false-alarm.

- `b58enc` at 0x803e7e8: binary calls explicit_bzero where the source is calling memset (**cverif-false-alarm**, vla-autoinit-memzero)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/trezor-storage.ct`, `ct/trezor-se.ct` (46 marks placed; 44 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 14 bounded, 67 inconclusive, 38 proved, 29 violation.

- `ecdsa_sign_digest`: not constant time (**declassified-by-design**, ct-nonce-retry)
- `secp256k1_ec_pubkey_create`: not constant time (**timing-leak**, ct-field-asm)
- `secp256k1_fe_impl_normalize_var`: the condition of the branch `beq 0x8011900` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/field_10x26_impl.h:155) (**declassified-by-design**, ct-schnorr-r-declassified)
- `secp256k1_scalar_mul`: `umull r2, r4, r7, r0` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/scalar_8x32_impl.h:418) (**timing-leak**, ct-umull)
- `secp256k1_ge_set_gej`: the call to secp256k1_fe_sqr_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_sqr_inner is not checked as constant time for that (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/field_10x26_impl.h:1011) (**timing-leak**, ct-field-asm)
- `secp256k1_ecdsa_sign_inner`: argument 3 of the call to <indirect call> points to secret memory, and <indirect call> is not known to be constant time (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/secp256k1.c:540) (**cverif-false-alarm**, ct-indirect-callback)
- `secp256k1_ec_pubkey_create_helper`: not constant time (**timing-leak**, ct-field-asm)
- `secp256k1_ec_pubkey_tweak_add_helper`: the condition of the branch `bne 0x80178e8` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/eckey_impl.h:67) (**spec-too-broad**, ct-public-tweak)
- `secp256k1_ecdh`: the call to <indirect call> may read secrets from memory (stored there by this function, or by a call it gave secrets to), and <indirect call> is not checked as constant time for that (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/modules/ecdh/main_impl.h:63) (**cverif-false-alarm**, ct-indirect-callback)
- `secp256k1_ecdsa_sign_recoverable`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_keypair_create`: not constant time (**timing-leak**, ct-field-asm)
- `secp256k1_extrakeys_ge_even_y`: the condition of the branch `beq 0x801645a` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:92) (**declassified-by-design**, ct-xonly-parity)
- `secp256k1_keypair_load`: the condition of the branch `cbnz r0, 0x80159ee` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:169) (**declassified-by-design**, ct-secp-declassify)
- `secp256k1_schnorrsig_sign32`: not constant time (**declassified-by-design**, ct-xonly-parity)
- `secp256k1_schnorrsig_sign_internal`: the condition of the branch `bpl 0x8018016` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/modules/schnorrsig/main_impl.h:161) (**declassified-by-design**, ct-xonly-parity)
- `zkp_bip340_sign_digest`: the condition of the branch `beq 0x8019272` depends on secrets (../vendor/trezor-crypto/zkp_bip340.c:126) (**declassified-by-design**, ct-key-validity)
- `zkp_ecdsa_get_public_key33`: the condition of the branch `bne 0x8019a86` depends on secrets (../vendor/trezor-crypto/zkp_ecdsa.c:85) (**declassified-by-design**, ct-key-validity)
- `zkp_ecdsa_get_public_key65`: the condition of the branch `bne 0x8019b48` depends on secrets (../vendor/trezor-crypto/zkp_ecdsa.c:142) (**declassified-by-design**, ct-key-validity)
- `zkp_ecdsa_sign_digest`: not constant time (**declassified-by-design**, ct-key-validity)
- `zkp_ecdh_multiply`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `aes_encrypt_key256`: the address of a 1-byte load depends on secrets (../vendor/trezor-crypto/aes/aeskey.c:200) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt`: the condition of the branch `beq 0x8043e42` depends on secrets (../vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-cbc-status)
- `aes_decrypt_key256`: the address of a 1-byte load depends on secrets (../vendor/trezor-crypto/aes/aeskey.c:510) (**timing-leak**, ct-aes-key-expansion)
- `aes_decrypt`: the condition of the branch `beq 0x8044134` depends on secrets (../vendor/trezor-crypto/aes/aescrypt.c:239) (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_encrypt`: argument 3 of the call to aes_encrypt points to secret memory, and aes_encrypt is not known to be constant time (../vendor/trezor-crypto/aes/aes_modes.c:336) (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_decrypt`: not constant time (**spec-too-broad**, ct-aes-cbc-status)
- `barrett_reduce256_modm`: `umull r3, r6, r3, r9` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (../vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:76) (**timing-leak**, ct-umull)
- `mul256_modm`: `umull r6, r7, r8, lr` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (../vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:200) (**timing-leak**, ct-umull)
- `expand256_modm`: not constant time (**timing-leak**, ct-umull)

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
