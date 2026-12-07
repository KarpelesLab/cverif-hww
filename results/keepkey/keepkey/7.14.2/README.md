# keepkey/keepkey 7.14.2

Verified on 2026-12-08 with cverif 0.1.8.

## Result

| | |
|---|---|
| functions | 946 proved, 142 bounded, 7 mismatch, 9 inconclusive, 8 unsupported |
| code bytes proved | 450969 of 574437 (78.5%) |
| source statements and branches proved | 17010 of 23625 (72.0%) |
| initialised data | 660 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 5 cverif-false-alarm, 2 unspecified-behaviour.

- `cosmos_validate_unsigned_decimal` at 0x80613cc: return value: source gives 0x0, binary gives 0x1 for r0=0x0 mem[0x0]=0x39 mem[0x1]=0x00 mem[0x20009d60]=0x00 mem[0x2000edfc]=0x00 (**cverif-false-alarm**, static-specialised)
- `pin_request` at 0x806b3e0: argument 1 of call #20 to strlen: source gives 0x20005ff9, binary gives 0x1fe for r0=0x5020f626 r1=0x1fc ret13:msg_write=0x0 ret16:check_for_tiny_msg=0x13 ret18:strlen=0x1 ret19:strlen=0x9 ret20:strlen=0x1 mem[0x1fc]=0x01 mem[0x1fd]=0x01 mem[0x1fe]=0x31 mem[0x20005ff9]=0x01 mem[0x20009d60]=0x00 mem[0x2000edfc]=0x00 (**cverif-false-alarm**, pure-call-again)
- `dsConfirm` at 0x80816ec: binary calls confirm_with_icon where the source is calling snprintf (**cverif-false-alarm**, strncpy-global-reread)
- `memcheck` at 0x8084b90: return value: source gives 0xd, binary gives 0x1 for r0=0xc3f7af3f (**unspecified-behaviour**, memcheck-local-address)
- `memcmp_s` at 0x8084e74: binary calls random_permute_char where the source is calling asc_fill (**cverif-false-alarm**, untyped-asm-symbol)
- `webusb_control_vendor_request` at 0x8086bc0: memory at return: 2-byte value stored at r3: source gives 0x44, binary gives 0x0 for r0=0xd1e9eb78 r1=0x40037149 r2=0x4 r3=0x60000006 ret0:strlen=0x700041fd ret1:memcpy=0x80000000 stk0=0x77f2d48f mem[0x0]=0x01 mem[0x4]=0xfd mem[0x5]=0xff mem[0x6]=0xff mem[0x7]=0x7f mem[0x20019eb0]=0x00 mem[0x20019eb1]=0x00 mem[0x20019eb2]=0x00 (**cverif-false-alarm**, store-before-copy)
- `usb_standard_get_descriptor` at 0x80a0132: argument 2 of call #1 to memcpy: source gives 0x60000ac9, binary gives 0x7fe13936 for r0=0x8002004c r1=0x16a1f r2=0x80020050 r3=0x7a17fffe ret0:memcpy=0x60000005 mem[0x16a21]=0xd4 mem[0x16a22]=0x02 mem[0x60000ac9]=0xc1 mem[0x60000acd]=0x00 mem[0x7a17fffe]=0x3f mem[0x7a17ffff]=0x00 mem[0x7fe13936]=0xc0 mem[0x80020050]=0x72 (**unspecified-behaviour**, usb-buf-alias)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct` (27 marks placed; 21 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 7 bounded, 30 proved, 78 violation.

- `sha256_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Update`: the condition of the branch `beq 0x8089c48` depends on secrets (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Final`: the address of a 1-byte store depends on secrets (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Raw`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha512_Update`: the condition of the branch `beq 0x808a388` depends on secrets (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Final`: the address of a 1-byte store depends on secrets (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Raw`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `hmac_sha256_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha256_Final`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha256`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `hmac_sha512_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha512_Final`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha512`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `memzero`: argument 1 (a pointer) of the call to explicit_bzero depends on secrets (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_drbg_init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_drbg_reseed`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_drbg_generate`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `update_k`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha3_512_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha3_Update`: the condition of the branch `blt 0x8097d2c` depends on secrets (**cverif-false-alarm**, ct-coarse-memory)
- `keccak_Final`: the condition of the branch `blt 0x8097e14` depends on secrets (**cverif-false-alarm**, ct-coarse-memory)
- `keccak_512`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `curve25519_mul`: `umull r1, r4, r2, r4` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `curve25519_square`: `umull r2, r1, r3, r2` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `curve25519_recip`: `umull r2, r1, r3, r9` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `barrett_reduce256_modm`: `umull r3, r2, r3, lr` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `mul256_modm`: `umull r7, r6, r8, lr` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `expand256_modm`: the call to U8TO32_LE may read secrets from memory (stored there by this function, or by a call it gave secrets to), and U8TO32_LE is not checked as constant time for that (**cverif-false-alarm**, ct-header-static)
- `contract256_modm`: argument 2 of the call to U32TO8_LE depends on secrets (**cverif-false-alarm**, ct-header-static)
- `ge25519_p1p1_to_partial`: not constant time (**timing-leak**, ct-umull)
- `ge25519_p1p1_to_full`: not constant time (**timing-leak**, ct-umull)
- `ge25519_double_p1p1`: not constant time (**timing-leak**, ct-umull)
- `ge25519_double_partial`: not constant time (**timing-leak**, ct-umull)
- `ge25519_double`: not constant time (**timing-leak**, ct-umull)
- `ge25519_nielsadd2`: not constant time (**timing-leak**, ct-umull)
- `ge25519_pack`: not constant time (**timing-leak**, ct-umull)
- `ge25519_scalarmult_base_niels`: not constant time (**timing-leak**, ct-umull)
- `ed25519_sign`: not constant time (**timing-leak**, ct-umull)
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
- `point_double`: the condition of the branch `cbz r0, 0x80984ce` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey/7.14.2/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:97) (**cverif-false-alarm**, ct-coarse-memory)
- `point_multiply`: the condition of the branch `bne 0x8098e10` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey/7.14.2/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:442) (**declassified-by-design**, ct-key-validity)
- `point_is_infinity`: the condition of the branch `cbz r0, 0x8098452` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey/7.14.2/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:144) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_equal`: the condition of the branch `cbz r0, 0x8098640` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey/7.14.2/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:149) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_negative_of`: the condition of the branch `cbnz r0, 0x8098686` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey/7.14.2/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:156) (**cverif-false-alarm**, ct-coarse-memory)
- `scalar_multiply`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdsa_sign_digest`: the condition of the branch `bne 0x8099106` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey/7.14.2/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:685) (**declassified-by-design**, ct-nonce-retry)
- `ecdsa_get_public_key33`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ecdsa_get_public_key65`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `bn_multiply_long`: the address of a 4-byte load depends on secrets (**timing-leak**, ct-table-index)
- `bn_multiply_reduce_step`: `umull r3, r10, r4, r3` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `bn_multiply_reduce`: not constant time (**timing-leak**, ct-umull)
- `aes_encrypt_key256`: the address of a 4-byte load depends on secrets (**timing-leak**, ct-aes-flash-tables)
- `aes_encrypt`: the condition of the branch `beq 0x809b86c` depends on secrets (**spec-too-broad**, ct-aes-cbc-status)
- `aes_decrypt`: the condition of the branch `beq 0x809c5a0` depends on secrets (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_encrypt`: not constant time (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_decrypt`: not constant time (**spec-too-broad**, ct-aes-cbc-status)
- `ed25519_sign_keccak`: not constant time (**timing-leak**, ct-umull)
- `sha3_process_block`: the address of a 4-byte load depends on secrets (**cverif-false-alarm**, ct-explicit-bzero)
- `init_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_k_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_k_random`: the call to random32 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and random32 is not checked as constant time for that (**declassified-by-design**, ct-random-z)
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
| verify | cverif on the published bytes, 10 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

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
