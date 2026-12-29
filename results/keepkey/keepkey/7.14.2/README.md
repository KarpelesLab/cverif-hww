# keepkey/keepkey 7.14.2

Verified on 2026-12-29 with cverif 0.2.9.

## Result

| | |
|---|---|
| functions | 933 proved, 114 bounded, 13 mismatch, 117 inconclusive, 3 unsupported |
| code bytes proved | 492886 of 588758 (83.7%) |
| source statements and branches proved | 18566 of 23885 (77.7%) |
| initialised data | 1230 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 12 cverif-false-alarm, 1 unspecified-behaviour.

- `parseType` at 0x80811c8: binary calls __stack_chk_fail where the source is calling strlen (**cverif-false-alarm**, stack-guard-linker)
- `confirm` at 0x8082744: binary calls __stack_chk_fail where the source is executing `svc 4` (**cverif-false-alarm**, stack-guard-fill)
- `confirm_with_custom_button_request` at 0x8082924: binary calls __stack_chk_fail where the source is executing `svc 4` (**cverif-false-alarm**, stack-guard-linker)
- `confirm_with_custom_layout` at 0x80829a4: binary calls __stack_chk_fail where the source is executing `svc 4` (**cverif-false-alarm**, stack-guard-fill)
- `confirm_address_with_custom_layout` at 0x8082a38: binary calls __stack_chk_fail where the source is executing `svc 4` (**cverif-false-alarm**, stack-guard-fill)
- `confirm_without_button_request` at 0x8082acc: binary calls __stack_chk_fail where the source is executing `svc 4` (**cverif-false-alarm**, stack-guard-linker)
- `confirm_with_icon` at 0x8082b40: binary calls __stack_chk_fail where the source is executing `svc 4` (**cverif-false-alarm**, stack-guard-fill)
- `review` at 0x8082bd8: binary calls __stack_chk_fail where the source is executing `svc 4` (**cverif-false-alarm**, stack-guard-fill)
- `review_without_button_request` at 0x8082c6c: binary calls __stack_chk_fail where the source is executing `svc 4` (**cverif-false-alarm**, stack-guard-linker)
- `review_immediate` at 0x8082ce0: binary calls __stack_chk_fail where the source is executing `svc 4` (**cverif-false-alarm**, stack-guard-fill)
- `memcheck` at 0x8084b90: return value: source gives 0xd, binary gives 0x1 for r0=0x6ffe9beb mem[0x20009d60]=0x00 mem[0x2000edfc]=0x00 (**unspecified-behaviour**, memcheck-local-address)
- `ripemd160_Final` at 0x8091340: binary calls __stack_chk_fail where the source is calling memcpy (**cverif-false-alarm**, stack-guard-fill)
- `strrchr` at 0x80a1a24: return value: source gives 0xfffffffd, binary gives 0xffffffff for r0=0xfffffffd r1=0x1000 mem[0x0]=0x00 mem[0x1]=0x10 mem[0x2]=0x00 mem[0x3]=0x01 mem[0xfffffffd]=0x00 mem[0xfffffffe]=0x28 mem[0xffffffff]=0x00 (**cverif-false-alarm**, strrchr-wrap)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct` (27 marks placed; 33 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 12 bounded, 14 inconclusive, 41 proved, 55 violation.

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
- `point_double`: the condition of the branch `cbz r0, 0x80984ce` depends on secrets (**cverif-false-alarm**, ct-coarse-memory)
- `point_multiply`: the condition of the branch `bne 0x8098e10` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey/7.14.2/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:442) (**declassified-by-design**, ct-key-validity)
- `point_is_infinity`: the condition of the branch `cbz r0, 0x8098452` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey/7.14.2/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:144) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_equal`: the condition of the branch `cbz r0, 0x8098640` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey/7.14.2/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:149) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_negative_of`: the condition of the branch `cbnz r0, 0x8098686` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey/7.14.2/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:156) (**cverif-false-alarm**, ct-coarse-memory)
- `scalar_multiply`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdsa_sign_digest`: the condition of the branch `bne 0x8099106` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey/7.14.2/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:685) (**declassified-by-design**, ct-nonce-retry)
- `ecdsa_get_public_key33`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ecdsa_get_public_key65`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ed25519_publickey`: not constant time (**timing-leak**, ct-umull)
- `ed25519_sign`: not constant time (**timing-leak**, ct-umull)
- `curve25519_scalarmult_basepoint`: not constant time (**timing-leak**, ct-umull)
- `reset_rng`: not constant time (**declassified-by-design**, ct-random-z)
- `aes_encrypt_key256`: the address of a 4-byte load depends on secrets (**timing-leak**, ct-aes-flash-tables)
- `aes_encrypt`: the condition of the branch `beq 0x809b86c` depends on secrets (**spec-too-broad**, ct-aes-cbc-status)
- `aes_decrypt`: the condition of the branch `beq 0x809c5a0` depends on secrets (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_encrypt`: not constant time (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_decrypt`: not constant time (**spec-too-broad**, ct-aes-cbc-status)
- `random32`: the condition of the branch `beq 0x809fa0c` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey/7.14.2/build/bundle/root/root/keepkey-firmware/lib/rand/rng.c:79) (**declassified-by-design**, ct-random-z)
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
- `bn_multiply_long`: the address of a 4-byte load depends on secrets (**timing-leak**, ct-umull)
- `bn_multiply_reduce_step`: `umull r3, r10, r4, r3` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `bn_multiply_reduce`: not constant time (**timing-leak**, ct-umull)
- `ed25519_publickey_keccak`: not constant time (**timing-leak**, ct-umull)
- `ed25519_sign_keccak`: not constant time (**timing-leak**, ct-umull)
- `generate_k_random`: the condition of the branch `bne 0x8098378` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey/7.14.2/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:181) (**declassified-by-design**, ct-random-z)
- `curve_to_jacobian`: not constant time (**declassified-by-design**, ct-random-z)
- `jacobian_to_curve`: not constant time (**timing-leak**, ct-table-index)
- `point_jacobian_add`: the condition of the branch `beq 0x8098a1a` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey/7.14.2/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:266) (**cverif-false-alarm**, ct-coarse-memory)
- `point_jacobian_double`: not constant time (**timing-leak**, ct-umull)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://github.com/keepkey/keepkey-firmware/releases/download/v7.14.2/firmware.keepkey.bin`, sha256 `caa53bd48e7a6c1f01dcf20ac434cefad0d72ea93a7b0ca688072f36a19d68df` |
| source | https://github.com/keepkey/keepkey-firmware.git, tag `v7.14.2`, commit `4ae82732af687fb42982ebdc09eeeb40d181aeff` (the commit the vendor's release metadata names) |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `871ee2f619a568643126038f6ea1a918b9f52513e12daabd29202a43b30849be`) |
| bundle | 166 translation units linked into the firmware; relink with a map identical; 92 linked inputs without source (toolchain libraries) |
| toolchain | arm-none-eabi-gcc (GNU Arm Embedded Toolchain 10-2020-q4-major) 10.2.1 20201103 (release); arm-none-eabi-gcc (GNU Arm Embedded Toolchain 10-2020-q4-major) 10.2.1 20201103 (release) |
| extract | code at 0x8060100, 593876 bytes; every published byte is in a section of the ELF verified |
| verify | cverif on the published bytes, 1 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link map. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | header | initialised data | other | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| C | 260168 | 0 | 0 | 946 | 392 | 287852 | 549358 | 92.5% |
| toolchain libraries (newlib, libgcc) | 34068 | 0 | 0 | 2472 | 8 | 1123 | 37671 | 6.3% |
| assembly | 4686 | 0 | 256 | 0 | 0 | 1880 | 6822 | 1.1% |
| linker fill | 0 | 281 | 0 | 0 | 0 | 0 | 281 | 0.0% |
| total |  |  |  |  |  |  | 594132 | |
