# trezor/t2t1 2.13.1

Verified on 2026-12-31 with cverif 0.2.10.

## Result

| | |
|---|---|
| functions | 2143 proved, 168 bounded, 2 mismatch, 77 inconclusive, 6 unsupported |
| code bytes proved | 326340 of 680906 (47.9%) |
| source statements and branches proved | 33454 of 39365 (85.0%) |
| initialised data | 8254 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 1 cverif-false-alarm, 1 real-difference.

- `init_linker_sections` at 0x8053030: binary reads 4 byte(s) of the volatile object at 0x1000dc70 (instruction at 0x8053036) where the source does not (**real-difference**, init-linker-canary)
- `mod_trezorcrypto_shamir_interpolate` at 0x80b2d44: binary traps (the access at 0x80c40ec is at an address that is not a multiple of 4, which faults on every M-profile core) where the source is calling nlr_jump (**cverif-false-alarm**, shamir-malloc-alignment)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/trezor-storage.ct`, `ct/trezor-se.ct` (60 marks placed; 37 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 5 bounded, 69 inconclusive, 77 proved, 68 violation.

- `secp256k1_ec_pubkey_serialize`: the call to secp256k1_fe_impl_normalize_var may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_impl_normalize_var is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/eckey_impl.h:41) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_ec_pubkey_create`: the call to secp256k1_ge_to_bytes may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_ge_to_bytes is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:247) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_context_randomize`: the condition of the branch `cbnz r4, 0x80aca9a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:757) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_context_writable_randomize`: not constant time (**declassified-by-design**, ct-randomness)
- `bn_cmov`: the condition of the branch `beq 0x809434c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:308) (**timing-leak**, ct-assert-branch)
- `bn_cnegate`: the condition of the branch `beq 0x8094adc` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:328) (**timing-leak**, ct-assert-branch)
- `bn_mod`: not constant time (**timing-leak**, ct-assert-branch)
- `bn_multiply`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:570) (**timing-leak**, ct-table-index)
- `point_add`: not constant time (**timing-leak**, ct-table-index)
- `point_double`: the condition of the branch `cbz r0, 0x8098df6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:100) (**cverif-false-alarm**, ct-coarse-memory)
- `point_multiply`: the condition of the branch `beq 0x80997a6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:416) (**declassified-by-design**, ct-key-validity)
- `point_is_infinity`: the condition of the branch `cbz r0, 0x8098d7a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:147) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_equal`: the condition of the branch `cbz r0, 0x8098f68` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:152) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_negative_of`: the condition of the branch `cbnz r0, 0x8098fae` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:159) (**cverif-false-alarm**, ct-coarse-memory)
- `scalar_multiply`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdh_multiply`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdsa_sign_digest`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdsa_get_public_key33`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdsa_get_public_key65`: not constant time (**declassified-by-design**, ct-key-validity)
- `ed25519_cosi_sign`: the condition of the branch `cbnz r0, 0x809dc68` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/ed25519.c:81) (**declassified-by-design**, ct-key-validity)
- `aes_encrypt_key128`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:99) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt_key192`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:148) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt_key256`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:200) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt`: the condition of the branch `beq 0x8092bea` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_decrypt_key128`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:324) (**timing-leak**, ct-aes-key-expansion)
- `aes_decrypt_key192`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:410) (**timing-leak**, ct-aes-key-expansion)
- `aes_decrypt_key256`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:510) (**timing-leak**, ct-aes-key-expansion)
- `aes_decrypt`: the condition of the branch `beq 0x8092edc` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aescrypt.c:239) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_cbc_encrypt`: argument 3 of the call to aes_encrypt points to secret memory, and aes_encrypt is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aes_modes.c:336) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_cbc_decrypt`: argument 3 of the call to aes_decrypt points to secret memory, and aes_decrypt is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aes_modes.c:432) (**spec-too-broad**, ct-aes-encrypt-length)
- `zkp_ecdsa_get_public_key33`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `zkp_ecdsa_get_public_key65`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `zkp_ecdsa_sign_digest`: argument 1 of the call to <indirect call> depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_ecdsa.c:255) (**cverif-false-alarm**, ct-indirect-callback)
- `zkp_ecdh_multiply`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_k_random`: the condition of the branch `bne 0x8098c8c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:184) (**declassified-by-design**, ct-randomness)
- `curve_to_jacobian`: not constant time (**timing-leak**, ct-table-index)
- `jacobian_to_curve`: not constant time (**timing-leak**, ct-table-index)
- `point_jacobian_add`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `point_jacobian_double`: not constant time (**timing-leak**, ct-table-index)
- `tc_ecdh_multiply`: the condition of the branch `cbz r0, 0x809a082` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:647) (**declassified-by-design**, ct-key-validity)
- `tc_ecdsa_sign_digest`: the condition of the branch `bne 0x8099afa` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:698) (**declassified-by-design**, ct-key-validity)
- `tc_ecdsa_get_public_key33`: the condition of the branch `cbz r0, 0x8099b6a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:796) (**declassified-by-design**, ct-key-validity)
- `tc_ecdsa_get_public_key65`: the condition of the branch `cbz r0, 0x8099c22` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:822) (**declassified-by-design**, ct-key-validity)
- `secp256k1_callback_call`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:93) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_pubkey_load`: the call to secp256k1_ge_from_storage may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_ge_from_storage is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/group_impl.h:994) (**declassified-by-design**, ct-libsecp-by-design)
- `nonce_function_rfc6979`: the call to secp256k1_scalar_set_b32 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_scalar_set_b32 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:486) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_ecdsa_sign_inner`: argument 2 of the call to secp256k1_scalar_set_b32_seckey points to secret memory, and secp256k1_scalar_set_b32_seckey is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:535) (**cverif-false-alarm**, ct-indirect-callback)
- `secp256k1_ec_pubkey_create_helper`: argument 2 of the call to secp256k1_scalar_set_b32_seckey points to secret memory, and secp256k1_scalar_set_b32_seckey is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:603) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_ec_seckey_tweak_add_helper`: argument 2 of the call to secp256k1_scalar_set_b32 points to secret memory, and secp256k1_scalar_set_b32 is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:666) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_ec_pubkey_tweak_add_helper`: argument 2 of the call to secp256k1_scalar_set_b32 points to secret memory, and secp256k1_scalar_set_b32 is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:691) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_ecdh`: argument 2 of the call to secp256k1_scalar_set_b32 points to secret memory, and secp256k1_scalar_set_b32 is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/ecdh/main_impl.h:49) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_ecdsa_recoverable_signature_serialize_compact`: the call to secp256k1_scalar_get_b32 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_scalar_get_b32 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/recovery/main_impl.h:69) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_ecdsa_sign_recoverable`: the condition of the branch `cbnz r7, 0x80acd18` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/recovery/main_impl.h:127) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_xonly_pubkey_serialize`: the call to secp256k1_fe_impl_get_b32 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_impl_get_b32 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:55) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_xonly_pubkey_from_pubkey`: the call to secp256k1_ge_to_bytes may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_ge_to_bytes is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:247) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_keypair_create`: the call to secp256k1_scalar_get_b32 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_scalar_get_b32 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:157) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_keypair_sec`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_keypair_xonly_pub`: the call to secp256k1_ge_to_bytes may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_ge_to_bytes is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:247) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_keypair_xonly_tweak_add`: the call to secp256k1_scalar_negate may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_scalar_negate is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:270) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_extrakeys_ge_even_y`: the condition of the branch `beq 0x80aa6f2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:92) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_keypair_load`: argument 2 of the call to secp256k1_scalar_set_b32_seckey points to secret memory, and secp256k1_scalar_set_b32_seckey is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:165) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_schnorrsig_sign32`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `nonce_function_bip340`: the condition of the branch `bne 0x80a54ae` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:275) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_schnorrsig_challenge`: the call to secp256k1_scalar_set_b32 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_scalar_set_b32 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/schnorrsig/main_impl.h:132) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_schnorrsig_sign_internal`: the condition of the branch `cbnz r3, 0x80ac21a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/schnorrsig/main_impl.h:148) (**cverif-false-alarm**, ct-coarse-memory)
- `zkp_bip340_get_public_key`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `zkp_bip340_sign_digest`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `zkp_bip340_tweak_private_key`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://data.trezor.io/firmware/t2t1/trezor-t2t1-2.13.1.bin`, sha256 `499de20ae87f11413f658fbd3d63055da26cbf8437f554bc7e3d7899c0aac758` |
| fingerprint | the header's fingerprint `d1407703595ae80781a0e3c417d207b0f187095794f5d7dee12044c736ade2c1` is the one the vendor's release metadata gives |
| header | the signed header's code hashes match the code |
| source | https://github.com/trezor/trezor-firmware.git, tag `core/v2.13.1`, commit `4289e23b317e98ab6a5e8237723e0cd57f44934c` (the commit the vendor's release metadata names) |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `2d79ca9462e6153678fe4bf296f76e077ca95345c6bdbe6ed6de1eeca13d7c97`) |
| bundle | 292 translation units linked into the firmware (parts: kernel, firmware) (from the link map the build wrote); 16 linked inputs without C source (Rust, toolchain libraries, embedded binaries) |
| toolchain | arm-none-eabi-gcc (Arm GNU Toolchain 13.3.Rel1 (Build arm-13.24)) 13.3.1 20240614; arm-none-eabi-gcc (Arm GNU Toolchain 13.3.Rel1 (Build arm-13.24)) 13.3.1 20240614 |
| extract | code at 0x8041600, 1628672 bytes; every published byte is in a section of the ELF verified (except 96540 bytes of erased flash) |
| verify | cverif on the published bytes, 2 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link maps. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | header | initialised data | other | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Rust | 202390 | 0 | 0 | 228 | 0 | 314937 | 517555 | 33.7% |
| C | 368910 | 0 | 0 | 467 | 4 | 121709 | 491090 | 31.9% |
| MicroPython frozen bytecode (generated C) | 0 | 0 | 0 | 0 | 0 | 419308 | 419308 | 27.3% |
| embedded binary .bootloader | 0 | 0 | 0 | 0 | 92158 | 0 | 92158 | 6.0% |
| Rust compiler_builtins (toolchain) | 6744 | 0 | 0 | 0 | 0 | 0 | 6744 | 0.4% |
| embedded binary .vendorheader | 0 | 0 | 4608 | 0 | 0 | 0 | 4608 | 0.3% |
| assembly | 3092 | 0 | 1060 | 0 | 0 | 0 | 4152 | 0.3% |
| linker fill | 0 | 1847 | 0 | 0 | 0 | 0 | 1847 | 0.1% |
| toolchain libraries (newlib, libgcc) | 302 | 0 | 0 | 0 | 0 | 0 | 302 | 0.0% |
| total |  |  |  |  |  |  | 1537764 | |

Binaries embedded in the image (the published bytes):

- `.vendorheader` at 0x8040000, 4608 bytes, sha256 `b30c9623d53be9ce3d5f58c261d3f1c3ad5f4184cb27590ddd1dad157a1d4edb`; a `TRZV` image
- `.bootloader` at 0x80d1ce0, 92158 bytes, sha256 `d6ec9e2bacc39e3913d7a7a120d2e96670a23aa7709da8e79cdeeef9435ab284`; raw deflate of 128512 bytes, sha256 `0ffdbe7bb21af230d8577af763fe0b9ab12a65fc1c91a6356e87b9ce46336a90`; a `TRZB` image version 2.1.16
