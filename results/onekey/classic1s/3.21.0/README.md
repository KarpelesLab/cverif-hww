# onekey/classic1s 3.21.0

Verified on 2027-01-02 with cverif 0.2.11.

## Result

| | |
|---|---|
| functions | 2015 proved, 325 bounded, 3 mismatch, 64 inconclusive, 15 unsupported |
| code bytes proved | 1399596 of 1553502 (90.1%) |
| source statements and branches proved | 43634 of 57635 (75.7%) |
| initialised data | 1977 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 3 cverif-false-alarm.

- `fil_parser_getItem` at 0x805ed98: argument 1 of call #9 to sniprintf: source passes the address of local parser_printBigIntFixedPoint.overlapped#6@8, binary passes (SP0 - 364) instead of (SP0 - ret7:strlen - 184) (**cverif-false-alarm**, full-run-only)
- `_toStringCompactInt` at 0x8062d80: argument 1 of call #4 to explicit_bzero: source passes the address of local _toStringCompactInt.bufferUI#9@1, binary passes (SP0 + ret2:strlen - 240) instead of (SP0 - 40) (**cverif-false-alarm**, strlen-array-bound)
- `decode_output` at 0x8069728: memory at return: 1-byte value stored at (r2 + 64): source gives 0x0, binary gives 0x1 for r0=0xd60ef61b r1=0x84 r2=0x64600378 r3=0xd5faf890 ret0:sniprintf=0x883ee00 ret1:strncpy=0x64600378 mem[0x200015a4]=0xff mem[0x200015a5]=0xff mem[0x200015a6]=0xff mem[0x200015a7]=0xff mem[0x20001768]=0x00 mem[0x20002a6c]=0x00 mem[0x20002a7c]=0x00 mem[0x20003708]=0x00 (**cverif-false-alarm**, output-over-local)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/onekey-legacy.ct` (42 marks placed; 38 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 17 bounded, 38 inconclusive, 83 proved, 60 violation.

- `bMI2CDRV_SendDataRaw`: the condition of the branch `bhi 0x808c4c6` depends on secrets (mi2c.c:329) (**declassified-by-design**, ct-se-wire)
- `random32`: the condition of the branch `beq 0x808b0d4` depends on secrets (rng.c:27) (**declassified-by-design**, ct-random-z)
- `random_buffer`: not constant time (**declassified-by-design**, ct-random-z)
- `bn_multiply`: not constant time (**timing-leak**, ct-table-index)
- `bn_power_mod`: the condition of the branch `bpl 0x806f040` depends on secrets (../vendor/trezor-crypto/bignum.c:826) (**cverif-false-alarm**, ct-coarse-memory)
- `bn_sqrt`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `point_add`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `point_double`: the condition of the branch `cbz r0, 0x806f832` depends on secrets (../vendor/trezor-crypto/ecdsa.c:97) (**cverif-false-alarm**, ct-coarse-memory)
- `point_multiply`: the condition of the branch `cbz r0, 0x8070040` depends on secrets (../vendor/trezor-crypto/ecdsa.c:413) (**declassified-by-design**, ct-key-validity)
- `point_is_infinity`: the condition of the branch `cbz r0, 0x806f7e8` depends on secrets (../vendor/trezor-crypto/ecdsa.c:144) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_equal`: the condition of the branch `cbz r0, 0x806f992` depends on secrets (../vendor/trezor-crypto/ecdsa.c:149) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_negative_of`: the condition of the branch `cbnz r0, 0x806f9a4` depends on secrets (../vendor/trezor-crypto/ecdsa.c:156) (**cverif-false-alarm**, ct-coarse-memory)
- `scalar_multiply`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdh_multiply`: the condition of the branch `cbz r0, 0x80707c0` depends on secrets (../vendor/trezor-crypto/ecdsa.c:644) (**declassified-by-design**, ct-key-validity)
- `uncompress_coords`: the condition of the branch `bpl 0x8070640` depends on secrets (../vendor/trezor-crypto/ecdsa.c:941) (**cverif-false-alarm**, ct-coarse-memory)
- `ecdsa_sign_digest`: the condition of the branch `bne 0x8070342` depends on secrets (../vendor/trezor-crypto/ecdsa.c:694) (**declassified-by-design**, ct-key-validity)
- `ecdsa_get_public_key33`: the condition of the branch `cbz r0, 0x8070386` depends on secrets (../vendor/trezor-crypto/ecdsa.c:791) (**declassified-by-design**, ct-key-validity)
- `ecdsa_get_public_key65`: the condition of the branch `cbz r0, 0x8070416` depends on secrets (../vendor/trezor-crypto/ecdsa.c:816) (**declassified-by-design**, ct-key-validity)
- `ecdsa_read_pubkey`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `ecdsa_validate_pubkey`: the condition of the branch `beq 0x8070668` depends on secrets (../vendor/trezor-crypto/ecdsa.c:978) (**cverif-false-alarm**, ct-coarse-memory)
- `ed25519_cosi_sign`: the condition of the branch `cbz r0, 0x8074140` depends on secrets (../vendor/trezor-crypto/ed25519-donna/ed25519.c:80) (**declassified-by-design**, ct-key-validity)
- `thd89_transmit_raw`: not constant time (**declassified-by-design**, ct-se-wire)
- `secp256k1_context_randomize`: the condition of the branch `cbnz r4, 0x8016ee2` depends on secrets (/tmp/trezor-firmware/legacy/vendor/secp256k1-zkp/src/secp256k1.c:752) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_callback_call`: the address of a 4-byte load depends on secrets (/tmp/trezor-firmware/legacy/vendor/secp256k1-zkp/src/util.h:26) (**cverif-false-alarm**, ct-coarse-memory)
- `nonce_function_rfc6979`: the call to secp256k1_scalar_set_b32 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_scalar_set_b32 is not checked as constant time for that (/tmp/trezor-firmware/legacy/vendor/secp256k1-zkp/src/secp256k1.c:472) (**declassified-by-design**, ct-rfc6979-retry)
- `secp256k1_ecdsa_sign_inner`: argument 2 of the call to secp256k1_scalar_set_b32_seckey points to secret memory, and secp256k1_scalar_set_b32_seckey is not known to be constant time (/tmp/trezor-firmware/legacy/vendor/secp256k1-zkp/src/secp256k1.c:519) (**cverif-false-alarm**, ct-indirect-callback)
- `secp256k1_ecdsa_recoverable_signature_serialize_compact`: the call to secp256k1_scalar_get_b32 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_scalar_get_b32 is not checked as constant time for that (/tmp/trezor-firmware/legacy/vendor/secp256k1-zkp/src/modules/recovery/main_impl.h:69) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_ecdsa_sign_recoverable`: the condition of the branch `cbnz r1, 0x8016f86` depends on secrets (/tmp/trezor-firmware/legacy/vendor/secp256k1-zkp/src/modules/recovery/main_impl.h:127) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_context_writable_randomize`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `zkp_ecdsa_sign_digest`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `se_transmit_mac`: not constant time (**declassified-by-design**, ct-se-wire)
- `se_transmit_mac_with_status`: not constant time (**declassified-by-design**, ct-se-wire)
- `se_setPin`: argument 1 of the call to strnlen points to secret memory, and strnlen reads the string up to its terminator or its length: its time depends on the bytes there (se_chip.c:150) (**declassified-by-design**, ct-se-wire)
- `se_verifyPin`: argument 1 of the call to strnlen points to secret memory, and strnlen reads the string up to its terminator or its length: its time depends on the bytes there (se_chip.c:150) (**declassified-by-design**, ct-se-wire)
- `se_changePin`: argument 1 of the call to strnlen points to secret memory, and strnlen reads the string up to its terminator or its length: its time depends on the bytes there (se_chip.c:150) (**declassified-by-design**, ct-se-wire)
- `se_set_mnemonic`: not constant time (**declassified-by-design**, ct-se-wire)
- `gettextX`: `ldr r2, [0x80199bc]` in an IT block is conditional on secrets and does not take the same time executed or not on the Cortex-M4 (gettext.c:17) (**cverif-false-alarm**, ct-global-store)
- `aes_encrypt_key128`: the address of a 4-byte load depends on secrets (../vendor/trezor-crypto/aes/aeskey.c:91) (**timing-leak**, ct-table-index)
- `aes_encrypt_key256`: the address of a 4-byte load depends on secrets (../vendor/trezor-crypto/aes/aeskey.c:194) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt`: the condition of the branch `beq 0x807edf6` depends on secrets (../vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-cbc-status)
- `aes_decrypt_key128`: the address of a 4-byte load depends on secrets (../vendor/trezor-crypto/aes/aeskey.c:316) (**timing-leak**, ct-table-index)
- `aes_decrypt_key256`: the address of a 4-byte load depends on secrets (../vendor/trezor-crypto/aes/aeskey.c:494) (**timing-leak**, ct-aes-key-expansion)
- `aes_decrypt`: the condition of the branch `beq 0x807faf8` depends on secrets (../vendor/trezor-crypto/aes/aescrypt.c:239) (**spec-too-broad**, ct-aes-cbc-status)
- `aes_ecb_encrypt`: not constant time (**spec-too-broad**, ct-aes-cbc-status)
- `aes_ecb_decrypt`: not constant time (**declassified-by-design**, ct-se-wire)
- `aes_cbc_encrypt`: the condition of the branch `beq 0x80821ba` depends on secrets (../vendor/trezor-crypto/aes/aes_modes.c:265) (**declassified-by-design**, ct-se-wire)
- `aes_cbc_decrypt`: not constant time (**declassified-by-design**, ct-se-wire)
- `thd89_v2_calculate_request_mac`: the condition of the branch `cbnz r7, 0x803d6c8` depends on secrets (se_thd89_v2.c:97) (**declassified-by-design**, ct-se-wire)
- `thd89_v2_calculate_response_mac`: not constant time (**declassified-by-design**, ct-se-wire)
- `thd89_v2_unpad_iso7816_4`: the condition of the branch `bne 0x803d8cc` depends on secrets (se_thd89_v2.c:219) (**declassified-by-design**, ct-se-wire)
- `se_secure_exchange_with_response`: the condition of the branch `beq 0x803a39a` depends on secrets (se_chip.c:304) (**declassified-by-design**, ct-se-wire)
- `se_secure_exchange`: not constant time (**declassified-by-design**, ct-se-wire)
- `session_generate_master_seed`: argument 1 of the call to strnlen points to secret memory, and strnlen reads the string up to its terminator or its length: its time depends on the bytes there (se_chip.c:150) (**declassified-by-design**, ct-se-wire)
- `cbc_mac_block`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `bn_multiply_long`: the address of a 4-byte load depends on secrets (../vendor/trezor-crypto/bignum.c:538) (**timing-leak**, ct-table-index)
- `generate_k_random`: the condition of the branch `bne 0x806f778` depends on secrets (../vendor/trezor-crypto/ecdsa.c:181) (**declassified-by-design**, ct-random-z)
- `curve_to_jacobian`: not constant time (**declassified-by-design**, ct-random-z)
- `jacobian_to_curve`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `point_jacobian_add`: the condition of the branch `beq 0x806fcc4` depends on secrets (../vendor/trezor-crypto/ecdsa.c:266) (**cverif-false-alarm**, ct-coarse-memory)
- `point_jacobian_double`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://github.com/OneKeyHQ/firmware-classic1s/releases/download/v3.21.0/classic1s.3.21.0-Stable-be08c78.signed.bin`, sha256 `91a6c206db5d8565557761027606f9bae7cb4a2451fe26014d4b640f9f8b1dbd` |
| header | the signed header's code hashes match the code |
| source | https://github.com/OneKeyHQ/firmware-classic1s.git, tag `v3.21.0`, commit `be08c78d2230f11028bca55ae65469e64ad45e4a` (the commit the vendor's release metadata names) |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `baf281ff823848b0c4eccf712bec62ecb98610ffbe0b66a8d07da551c5ef6d1e`) |
| bundle | 270 translation units linked into the firmware; relink with a map identical; 113 linked inputs without source (toolchain libraries) |
| toolchain | arm-none-eabi-gcc (Arm GNU Toolchain 12.2.Rel1 (Build arm-12.24)) 12.2.1 20221205 |
| extract | code at 0x8010400, 1558488 bytes; every published byte is in a section of the ELF verified |
| verify | cverif on the published bytes, 1 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).
