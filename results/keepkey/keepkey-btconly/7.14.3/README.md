# keepkey/keepkey-btconly 7.14.3

Verified on 2026-12-08 with cverif 0.1.10.

## Result

| | |
|---|---|
| functions | 737 proved, 115 bounded, 3 mismatch, 6 inconclusive, 2 unsupported |
| code bytes proved | 262096 of 357383 (73.3%) |
| source statements and branches proved | 10852 of 16031 (67.7%) |
| initialised data | 999 objects compared, 0 differ |
| source files cverif could not read | 2 (their functions are not verified; listed below) |

### Source files not read

- `/root/keepkey-firmware/deps/sca-hardening/SecAESSTM32/src/aes/affine_aes.S.pp.s`: line 253: `ldr_struct_field_addr r3, 0, (((((((((((8) + (16*16)) + (16*16)) + (16)) + (16)) + (16)) + (4)) + (4)) + (4)) + (4)) + (4))`: `(` in macro arguments is not supported; its routines are not verified
- `/root/keepkey-firmware/tools/bootloader/isr.s.pp.s`: line 231: `teq r3, svc_firmware_unpriv`: `svc_firmware_unpriv` is not a constant; its routines are not verified

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 3 cverif-false-alarm.

- `pb_dec_fixed_length_bytes` at 0x8076194: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-guard-fill)
- `qrcodegen_makeNumeric` at 0x8089d4c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-guard-fill)
- `qrcodegen_makeAlphanumeric` at 0x8089de8: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-guard-fill)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct` (27 marks placed; 21 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 8 bounded, 1 inconclusive, 34 proved, 80 violation.

- `sha256_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Update`: the condition of the branch `beq 0x8078378` depends on secrets (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Final`: the address of a 1-byte store depends on secrets (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Raw`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha512_Update`: the condition of the branch `beq 0x8078ab8` depends on secrets (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Final`: the address of a 1-byte store depends on secrets (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Raw`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `bn_cnegate`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `bn_lshift`: the address of a 4-byte load depends on secrets (**timing-leak**, ct-table-index)
- `bn_rshift`: the address of a 4-byte load depends on secrets (**timing-leak**, ct-table-index)
- `bn_mult_k`: not constant time (**timing-leak**, ct-umull)
- `bn_mod`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `bn_multiply`: not constant time (**timing-leak**, ct-table-index)
- `bn_fast_mod`: `umull r5, r8, r7, r5` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `bn_add`: the address of a 4-byte load depends on secrets (**timing-leak**, ct-table-index)
- `bn_addmod`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `bn_subtract`: the address of a 4-byte load depends on secrets (**timing-leak**, ct-table-index)
- `bn_inverse`: not constant time (**timing-leak**, ct-table-index)
- `sha3_512_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha3_Update`: the condition of the branch `blt 0x8080866` depends on secrets (**cverif-false-alarm**, ct-coarse-memory)
- `keccak_Final`: the condition of the branch `blt 0x8080950` depends on secrets (**cverif-false-alarm**, ct-coarse-memory)
- `keccak_512`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `point_add`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `point_double`: the condition of the branch `cbz r0, 0x8080fb6` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:97) (**cverif-false-alarm**, ct-coarse-memory)
- `point_multiply`: the condition of the branch `cbz r0, 0x8081a78` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:413) (**declassified-by-design**, ct-key-validity)
- `point_is_infinity`: the condition of the branch `cbz r0, 0x8080f3a` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:144) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_equal`: the condition of the branch `cbz r0, 0x8081128` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:149) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_negative_of`: the condition of the branch `cbnz r0, 0x808116e` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:156) (**cverif-false-alarm**, ct-coarse-memory)
- `scalar_multiply`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdsa_sign_digest`: the condition of the branch `bne 0x8081ca0` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:709) (**declassified-by-design**, ct-nonce-retry)
- `ecdsa_get_public_key33`: the condition of the branch `cbz r0, 0x8081d8e` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:793) (**declassified-by-design**, ct-key-validity)
- `ecdsa_get_public_key65`: the condition of the branch `cbz r0, 0x8081e46` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:819) (**declassified-by-design**, ct-key-validity)
- `ed25519_publickey`: not constant time (**timing-leak**, ct-umull)
- `ed25519_sign`: not constant time (**timing-leak**, ct-umull)
- `curve25519_scalarmult_basepoint`: not constant time (**timing-leak**, ct-umull)
- `reset_rng`: not constant time (**declassified-by-design**, ct-random-z)
- `aes_encrypt`: the condition of the branch `beq 0x8087280` depends on secrets (**spec-too-broad**, ct-aes-cbc-status)
- `aes_decrypt`: the condition of the branch `beq 0x8087fb4` depends on secrets (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_encrypt`: not constant time (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_decrypt`: not constant time (**spec-too-broad**, ct-aes-cbc-status)
- `hmac_sha256_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha256_Final`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha256`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `hmac_sha512_Final`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha512`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `memzero`: argument 1 (a pointer) of the call to explicit_bzero depends on secrets (**cverif-false-alarm**, ct-explicit-bzero)
- `random32`: the condition of the branch `beq 0x808b454` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/lib/rand/rng.c:106) (**declassified-by-design**, ct-random-z)
- `hmac_drbg_init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_drbg_reseed`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_drbg_generate`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `update_k`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `bn_multiply_long`: the address of a 4-byte load depends on secrets (**timing-leak**, ct-umull)
- `bn_multiply_reduce_step`: `umull r3, r10, r4, r3` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `bn_multiply_reduce`: not constant time (**timing-leak**, ct-umull)
- `ed25519_publickey_keccak`: not constant time (**timing-leak**, ct-umull)
- `ed25519_sign_keccak`: not constant time (**timing-leak**, ct-umull)
- `sha3_process_block`: the address of a 4-byte load depends on secrets (**cverif-false-alarm**, ct-explicit-bzero)
- `init_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_k_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_k_random`: the condition of the branch `bne 0x8080e60` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:181) (**declassified-by-design**, ct-random-z)
- `curve_to_jacobian`: not constant time (**declassified-by-design**, ct-random-z)
- `jacobian_to_curve`: not constant time (**timing-leak**, ct-table-index)
- `point_jacobian_add`: the condition of the branch `beq 0x8081502` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:266) (**cverif-false-alarm**, ct-coarse-memory)
- `point_jacobian_double`: not constant time (**timing-leak**, ct-umull)
- `curve25519_mul`: `umull r1, r4, r2, r4` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `curve25519_square`: `umull r2, r1, r3, r2` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `curve25519_recip`: `umull r2, r1, r3, r9` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `barrett_reduce256_modm`: `umull r3, r2, r3, lr` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `mul256_modm`: `umull r7, r6, r8, lr` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `expand256_modm`: not constant time (**timing-leak**, ct-umull)
- `ge25519_p1p1_to_partial`: not constant time (**timing-leak**, ct-umull)
- `ge25519_p1p1_to_full`: not constant time (**timing-leak**, ct-umull)
- `ge25519_double_p1p1`: not constant time (**timing-leak**, ct-umull)
- `ge25519_double_partial`: not constant time (**timing-leak**, ct-umull)
- `ge25519_double`: not constant time (**timing-leak**, ct-umull)
- `ge25519_nielsadd2`: not constant time (**timing-leak**, ct-umull)
- `ge25519_pack`: not constant time (**timing-leak**, ct-umull)
- `ge25519_scalarmult_base_niels`: not constant time (**timing-leak**, ct-umull)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://github.com/keepkey/keepkey-firmware/releases/download/v7.14.3/firmware.keepkey.bitcoin-only.bin`, sha256 `74b6b2d03e38aa8fe646fb8c8016cb4e7be1793d1ce9493c2bbe5759a85ecbec` |
| source | https://github.com/keepkey/keepkey-firmware.git, tag `v7.14.3`, commit `f58ba5d47548b865a2332f9de113c2f7f5fda1ee` (the commit the vendor's release metadata names) |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `950d842baeb7dc54b9d0283e098b82f7ca2e5cb2f41f628a53e072bfa898d7ce`) |
| bundle | 129 translation units linked into the firmware; relink with a map identical; 87 linked inputs without source (toolchain libraries) |
| toolchain | arm-none-eabi-gcc (GNU Arm Embedded Toolchain 10-2020-q4-major) 10.2.1 20201103 (release); arm-none-eabi-gcc (GNU Arm Embedded Toolchain 10-2020-q4-major) 10.2.1 20201103 (release) |
| extract | code at 0x8060100, 362140 bytes; every published byte is in a section of the ELF verified |
| verify | cverif on the published bytes, 1 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link map. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | header | initialised data | other | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| C | 177532 | 0 | 0 | 813 | 392 | 143125 | 321862 | 88.8% |
| toolchain libraries (newlib, libgcc) | 29984 | 0 | 0 | 2472 | 8 | 1003 | 33467 | 9.2% |
| assembly | 4686 | 0 | 256 | 0 | 0 | 1880 | 6822 | 1.9% |
| linker fill | 0 | 245 | 0 | 0 | 0 | 0 | 245 | 0.1% |
| total |  |  |  |  |  |  | 362396 | |
