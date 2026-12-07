# onekey/classic1s 3.21.0

Verified on 2026-12-08 with cverif 0.1.8.

## Result

| | |
|---|---|
| functions | 1961 proved, 376 bounded, 7 mismatch, 14 inconclusive, 18 unsupported |
| code bytes proved | 1318112 of 1554552 (84.8%) |
| source statements and branches proved | 34832 of 57593 (60.5%) |
| initialised data | 1751 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 6 cverif-false-alarm, 1 unspecified-behaviour.

- `secp256k1_gej_double_var` at 0x80158a6: memory at call #1 to secp256k1_fe_mul_inner: 4-byte value stored at r2: source gives 0x400, binary gives 0x0 for r0=0x3fffffa4 r1=0x3fffffa4 r2=0x4000001c mem[0x3fffffcc]=0x1c mem[0x3fffffcd]=0xf0 mem[0x3fffffce]=0xf5 mem[0x3fffffcf]=0x2f mem[0x3fffffd0]=0x0c mem[0x3fffffd1]=0xa9 mem[0x3fffffd2]=0x00 mem[0x3fffffd3]=0x00 (**cverif-false-alarm**, impossible-placement)
- `secp256k1_ec_pubkey_parse` at 0x8016c24: memory at return: 1-byte value stored at 0x80927f6: source gives 0x0, binary gives 0x70 for r0=0x800000fc r1=0x0 r2=0x80000002 mem[0x8000019c]=0x89 mem[0x8000019d]=0x1a mem[0x8000019e]=0x01 mem[0x8000019f]=0x08 mem[0x800001a0]=0x40 mem[0x800001a1]=0x28 mem[0x800001a2]=0x09 mem[0x800001a3]=0x08 (**cverif-false-alarm**, literal-callback-write)
- `hard_fault_handler_impl` at 0x80183f0: binary executes `mrs msp` where the source is calling layoutDialogCenterAdapterEx (**cverif-false-alarm**, same-name-static)
- `mem_manage_handler_impl` at 0x8018410: binary executes `mrs msp` where the source is calling layoutDialogCenterAdapterEx (**cverif-false-alarm**, same-name-static)
- `babylon_derive_context_hash` at 0x803aa3c: local babylon_derive_context_hash.response#7@1 (offset 0) at call #4 to memcpy: source gives 0x62ddae86, binary gives 0x8ddae86 for r0=0x2000f35d r1=0x5fddfffe r2=0x35 ret2:memcpy=0x2000b34e ret3:memcpy=0x2000b3a7 ret4:se_transmit_mac=0x2aaaaaaa stk0=0x9fdf4d37 stk4=0x3a6 stk8=0xd7ca4eb7 mem[0x20001768]=0x00 mem[0x20002a6c]=0x00 mem[0x20002a7c]=0x00 mem[0x20003708]=0x00 mem[0x20003709]=0x00 mem[0x2000370a]=0x00 mem[0x2000370b]=0x00 mem[0x20003734]=0x47 (**cverif-false-alarm**, impossible-placement)
- `bitstring_write_bit` at 0x806bfa0: memory at return: 1-byte value stored at (r0 + zext32(mem0.16[(r0 + 128)][15:3])): source gives 0x81, binary gives 0x1 for r0=0x4000000e mem[0x20001768]=0x00 mem[0x20002a6c]=0x00 mem[0x20002a7c]=0x00 mem[0x20003708]=0x00 mem[0x20003709]=0x00 mem[0x2000370a]=0x00 mem[0x2000370b]=0x00 mem[0x20003734]=0xff (**unspecified-behaviour**, ton-bitstring-index)
- `webusb_control_vendor_request` at 0x808d2b8: memory at return: 2-byte value stored at r3: source gives 0xdc, binary gives 0xda for r0=0x40288046 r1=0xe0000000 r2=0x30000c r3=0x6f9febce ret0:strlen=0x14003ed7 ret1:memcpy=0xdc00003f stk0=0x3fefec mem[0x30000c]=0x3c mem[0x30000d]=0x00 mem[0x30000e]=0x00 mem[0x30000f]=0xdc mem[0x2001b964]=0x00 mem[0x2001c568]=0x00 mem[0x2001c569]=0x11 mem[0x2001c56a]=0x08 (**cverif-false-alarm**, store-before-copy)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/onekey-legacy.ct` (41 marks placed; 27 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 23 bounded, 5 inconclusive, 64 proved, 95 violation.

- `memzero`: argument 1 (a pointer) of the call to explicit_bzero depends on secrets (../vendor/trezor-crypto/memzero.c:55) (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Update`: the condition of the branch `beq 0x8077418` depends on secrets (../vendor/trezor-crypto/sha2.c:848) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Final`: the address of a 1-byte store depends on secrets (../vendor/trezor-crypto/sha2.c:904) (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha512_Update`: the condition of the branch `beq 0x8077b4a` depends on secrets (../vendor/trezor-crypto/sha2.c:1153) (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Final`: the address of a 1-byte store depends on secrets (../vendor/trezor-crypto/sha2.c:1207) (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Raw`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_context_writable_randomize`: the call to secp256k1_context_randomize may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_context_randomize is not checked as constant time for that (../vendor/trezor-crypto/zkp_context.c:41) (**cverif-false-alarm**, ct-cross-group)
- `bn_cnegate`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `bn_mod`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `bn_multiply`: not constant time (**timing-leak**, ct-table-index)
- `bn_power_mod`: the condition of the branch `bpl 0x806f040` depends on secrets (../vendor/trezor-crypto/bignum.c:826) (**cverif-false-alarm**, ct-coarse-memory)
- `bn_sqrt`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `sha3_512_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha3_Update`: the condition of the branch `blt 0x80783a0` depends on secrets (../vendor/trezor-crypto/sha3.c:291) (**cverif-false-alarm**, ct-coarse-memory)
- `keccak_Final`: the condition of the branch `blt 0x8078446` depends on secrets (../vendor/trezor-crypto/sha3.c:365) (**cverif-false-alarm**, ct-coarse-memory)
- `keccak_512`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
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
- `ed25519_publickey`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `curve25519_scalarmult_basepoint`: not constant time (**cverif-false-alarm**, ct-header-static)
- `ed25519_cosi_sign`: the condition of the branch `cbz r0, 0x8074140` depends on secrets (../vendor/trezor-crypto/ed25519-donna/ed25519.c:80) (**declassified-by-design**, ct-key-validity)
- `zkp_ecdsa_sign_digest`: the call to secp256k1_ecdsa_sign_recoverable may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_ecdsa_sign_recoverable is not checked as constant time for that (../vendor/trezor-crypto/zkp_ecdsa.c:202) (**cverif-false-alarm**, ct-cross-group)
- `se_transmit_mac`: not constant time (**declassified-by-design**, ct-se-wire)
- `se_transmit_mac_with_status`: not constant time (**declassified-by-design**, ct-se-wire)
- `se_clear_runtime_state`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `se_setPin`: argument 1 of the call to strnlen points to secret memory, and strnlen is not known to be constant time (se_chip.c:150) (**declassified-by-design**, ct-se-wire)
- `se_verifyPin`: argument 1 of the call to strnlen points to secret memory, and strnlen is not known to be constant time (se_chip.c:150) (**declassified-by-design**, ct-se-wire)
- `se_changePin`: argument 1 of the call to strnlen points to secret memory, and strnlen is not known to be constant time (se_chip.c:150) (**declassified-by-design**, ct-se-wire)
- `se_set_mnemonic`: not constant time (**declassified-by-design**, ct-se-wire)
- `hmac_sha256_Update`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `hmac_sha256_Final`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha256`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `hmac_sha512_Final`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha512`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `aes_encrypt_key128`: the address of a 4-byte load depends on secrets (../vendor/trezor-crypto/aes/aeskey.c:91) (**timing-leak**, ct-table-index)
- `aes_encrypt`: the condition of the branch `beq 0x807edf6` depends on secrets (../vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-cbc-status)
- `aes_decrypt`: the condition of the branch `beq 0x807faf8` depends on secrets (../vendor/trezor-crypto/aes/aescrypt.c:239) (**spec-too-broad**, ct-aes-cbc-status)
- `aes_ecb_encrypt`: not constant time (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_encrypt`: not constant time (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_decrypt`: not constant time (**spec-too-broad**, ct-aes-cbc-status)
- `thd89_v2_derive_session_keys`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `thd89_v2_calculate_confirmation`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `thd89_v2_calculate_request_mac`: not constant time (**timing-leak**, ct-table-index)
- `thd89_v2_calculate_response_mac`: the condition of the branch `cbz r6, 0x803d7ac` depends on secrets (se_thd89_v2.c:144) (**declassified-by-design**, ct-se-wire)
- `thd89_v2_constant_time_equal`: the condition of the branch `cbnz r1, 0x803d8fa` depends on secrets (se_thd89_v2.c:234) (**cverif-false-alarm**, ct-explicit-bzero)
- `thd89_v2_classify_response`: the condition of the branch `cbnz r0, 0x803d912` depends on secrets (se_thd89_v2.c:245) (**declassified-by-design**, ct-se-wire)
- `se_invalidate_secure_channel`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `se_secure_exchange_with_response`: the condition of the branch `beq 0x803a39a` depends on secrets (se_chip.c:304) (**declassified-by-design**, ct-se-wire)
- `se_secure_exchange`: not constant time (**declassified-by-design**, ct-se-wire)
- `session_generate_master_seed`: argument 1 of the call to strnlen points to secret memory, and strnlen is not known to be constant time (se_chip.c:150) (**declassified-by-design**, ct-se-wire)
- `derive_session_digest`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `cbc_mac_block`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `bn_multiply_long`: the address of a 4-byte load depends on secrets (../vendor/trezor-crypto/bignum.c:538) (**timing-leak**, ct-table-index)
- `hmac_drbg_init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_drbg_reseed`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_drbg_generate`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `init_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_k_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_k_random`: the call to random32 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and random32 is not checked as constant time for that (../vendor/trezor-crypto/ecdsa.c:177) (**cverif-false-alarm**, ct-random-z)
- `curve_to_jacobian`: not constant time (**cverif-false-alarm**, ct-random-z)
- `jacobian_to_curve`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `point_jacobian_add`: the condition of the branch `beq 0x806fcc4` depends on secrets (../vendor/trezor-crypto/ecdsa.c:266) (**cverif-false-alarm**, ct-coarse-memory)
- `point_jacobian_double`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `update_k`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `expand256_modm`: the call to U8TO32_LE may read secrets from memory (stored there by this function, or by a call it gave secrets to), and U8TO32_LE is not checked as constant time for that (../vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:244) (**cverif-false-alarm**, ct-header-static)
- `expand_raw256_modm`: argument 1 of the call to U8TO32_LE points to secret memory, and U8TO32_LE is not known to be constant time (../vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:293) (**cverif-false-alarm**, ct-header-static)
- `contract256_modm`: argument 2 of the call to U32TO8_LE depends on secrets (../vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:326) (**cverif-false-alarm**, ct-header-static)
- `ge25519_scalarmult_base_niels`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ed25519_publickey_keccak`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha3_process_block`: the address of a 4-byte load depends on secrets (../vendor/trezor-crypto/sha3.c:231) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_ge_set_gej`: the call to secp256k1_fe_sqr_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_sqr_inner is not checked as constant time for that (/tmp/trezor-firmware/legacy/vendor/secp256k1-zkp/src/field_10x26_impl.h:1140) (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_gej_add_ge`: the call to secp256k1_fe_sqr_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_sqr_inner is not checked as constant time for that (/tmp/trezor-firmware/legacy/vendor/secp256k1-zkp/src/field_10x26_impl.h:1140) (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_ecmult_gen`: not constant time (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_sha256_write`: the condition of the branch `bls 0x80131a0` depends on secrets (/tmp/trezor-firmware/legacy/vendor/secp256k1-zkp/src/hash_impl.h:130) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_sha256_finalize`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_hmac_sha256_finalize`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_rfc6979_hmac_sha256_initialize`: argument 1 (a pointer) of the call to memcpy depends on secrets (/tmp/trezor-firmware/legacy/vendor/secp256k1-zkp/src/hash_impl.h:133) (**cverif-false-alarm**, ct-coarse-memory)
- `nonce_function_rfc6979`: the condition of the branch `cbz r3, 0x8016966` depends on secrets (/tmp/trezor-firmware/legacy/vendor/secp256k1-zkp/src/hash_impl.h:248) (**declassified-by-design**, ct-rfc6979-retry)
- `secp256k1_ecdsa_sign_inner`: argument 3 of the call to <indirect call> points to secret memory, and <indirect call> is not known to be constant time (/tmp/trezor-firmware/legacy/vendor/secp256k1-zkp/src/secp256k1.c:524) (**cverif-false-alarm**, ct-indirect-callback)
- `secp256k1_ecdsa_sign_recoverable`: not constant time (**cverif-false-alarm**, ct-indirect-callback)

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
| verify | cverif on the published bytes, 5 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).
