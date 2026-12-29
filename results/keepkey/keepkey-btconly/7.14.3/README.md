# keepkey/keepkey-btconly 7.14.3

Verified on 2026-12-29 with cverif 0.2.9.

## Result

| | |
|---|---|
| functions | 750 proved, 88 bounded, 11 mismatch, 63 inconclusive, 2 unsupported |
| code bytes proved | 268369 of 357431 (75.1%) |
| source statements and branches proved | 11238 of 16024 (70.1%) |
| initialised data | 999 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 11 cverif-false-alarm.

- `generateOTP` at 0x806ee10: binary calls explicit_bzero where the source is calling strlen (**cverif-false-alarm**, strlen-zero-folded)
- `confirm` at 0x8070d94: binary calls __stack_chk_fail where the source is executing `svc 4` (**cverif-false-alarm**, stack-guard-fill)
- `confirm_with_custom_button_request` at 0x8070f78: binary calls __stack_chk_fail where the source is executing `svc 4` (**cverif-false-alarm**, stack-guard-linker)
- `confirm_with_custom_layout` at 0x8070ff8: binary calls __stack_chk_fail where the source is executing `svc 4` (**cverif-false-alarm**, stack-guard-fill)
- `confirm_address_with_custom_layout` at 0x807108c: binary calls __stack_chk_fail where the source is executing `svc 4` (**cverif-false-alarm**, stack-guard-fill)
- `confirm_without_button_request` at 0x8071120: binary calls __stack_chk_fail where the source is executing `svc 4` (**cverif-false-alarm**, stack-guard-linker)
- `review` at 0x8071194: binary calls __stack_chk_fail where the source is executing `svc 4` (**cverif-false-alarm**, stack-guard-fill)
- `review_without_button_request` at 0x8071228: binary calls __stack_chk_fail where the source is executing `svc 4` (**cverif-false-alarm**, stack-guard-linker)
- `review_immediate` at 0x807129c: binary calls __stack_chk_fail where the source is executing `svc 4` (**cverif-false-alarm**, stack-guard-fill)
- `ripemd160_Final` at 0x807d020: binary calls __stack_chk_fail where the source is calling memcpy (**cverif-false-alarm**, stack-guard-fill)
- `strrchr` at 0x808d4dc: return value: source gives 0xfffffffd, binary gives 0xffffffff for r0=0xfffffffd r1=0x1000 mem[0x0]=0x00 mem[0x1]=0x10 mem[0x2]=0x00 mem[0x3]=0x01 mem[0xfffffffd]=0x00 mem[0xfffffffe]=0x28 mem[0xffffffff]=0x00 (**cverif-false-alarm**, strrchr-wrap)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct` (27 marks placed; 33 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 12 bounded, 13 inconclusive, 41 proved, 58 violation.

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
- `point_add`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `point_double`: the condition of the branch `cbz r0, 0x8080fb6` depends on secrets (**cverif-false-alarm**, ct-coarse-memory)
- `point_multiply`: the condition of the branch `cbz r0, 0x8081a78` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/bignum.c:255) (**declassified-by-design**, ct-key-validity)
- `point_is_infinity`: the condition of the branch `cbz r0, 0x8080f3a` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:144) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_equal`: the condition of the branch `cbz r0, 0x8081128` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:149) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_negative_of`: the condition of the branch `cbnz r0, 0x808116e` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:156) (**cverif-false-alarm**, ct-coarse-memory)
- `scalar_multiply`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdsa_sign_digest`: the condition of the branch `bne 0x8081cae` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:695) (**declassified-by-design**, ct-nonce-retry)
- `ecdsa_get_public_key33`: the condition of the branch `cbz r0, 0x8081d8e` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:793) (**declassified-by-design**, ct-key-validity)
- `ecdsa_get_public_key65`: the condition of the branch `cbz r0, 0x8081e46` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:819) (**declassified-by-design**, ct-key-validity)
- `ed25519_publickey`: not constant time (**timing-leak**, ct-umull)
- `ed25519_sign`: not constant time (**timing-leak**, ct-umull)
- `curve25519_scalarmult_basepoint`: not constant time (**timing-leak**, ct-umull)
- `reset_rng`: not constant time (**declassified-by-design**, ct-random-z)
- `aes_encrypt_key256`: the address of a 4-byte load depends on secrets (**timing-leak**, ct-aes-flash-tables)
- `aes_encrypt`: the condition of the branch `beq 0x8087280` depends on secrets (**spec-too-broad**, ct-aes-cbc-status)
- `aes_decrypt_key256`: the address of a 4-byte load depends on secrets (**timing-leak**, ct-aes-flash-tables)
- `aes_decrypt`: the condition of the branch `beq 0x8087fb4` depends on secrets (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_encrypt`: not constant time (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_decrypt`: not constant time (**spec-too-broad**, ct-aes-cbc-status)
- `random32`: the condition of the branch `beq 0x808b454` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/lib/rand/rng.c:106) (**declassified-by-design**, ct-random-z)
- `bn_multiply_long`: the address of a 4-byte load depends on secrets (**timing-leak**, ct-umull)
- `bn_multiply_reduce_step`: `umull r3, r10, r4, r3` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `bn_multiply_reduce`: not constant time (**timing-leak**, ct-umull)
- `ed25519_publickey_keccak`: not constant time (**timing-leak**, ct-umull)
- `ed25519_sign_keccak`: not constant time (**timing-leak**, ct-umull)
- `generate_k_random`: the condition of the branch `bne 0x8080e60` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:181) (**declassified-by-design**, ct-random-z)
- `curve_to_jacobian`: not constant time (**declassified-by-design**, ct-random-z)
- `jacobian_to_curve`: not constant time (**timing-leak**, ct-table-index)
- `point_jacobian_add`: the condition of the branch `beq 0x8081502` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:266) (**cverif-false-alarm**, ct-coarse-memory)
- `point_jacobian_double`: not constant time (**timing-leak**, ct-umull)
- `curve25519_mul`: `umull r1, r4, r2, r4` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `curve25519_square`: `umull r2, r1, r3, r2` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `curve25519_square_times`: `umull r2, r1, r3, r9` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `curve25519_pow_two5mtwo0_two250mtwo0`: `umull r2, r1, r3, r9` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `curve25519_recip`: not constant time (**timing-leak**, ct-umull)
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
