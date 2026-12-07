# keepkey/keepkey-btconly 7.14.3

Verified on 2026-12-08 with cverif 0.1.8.

## Result

| | |
|---|---|
| functions | 724 proved, 111 bounded, 9 mismatch, 7 inconclusive, 9 unsupported |
| code bytes proved | 260683 of 358096 (72.8%) |
| source statements and branches proved | 10810 of 15953 (67.8%) |
| initialised data | 660 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 8 cverif-false-alarm, 1 unspecified-behaviour.

- `keepkey_before_message_dispatch` at 0x8063274: binary calls auto_lock_if_due, which the source does not call at this point (**cverif-false-alarm**, weak-hooks)
- `keepkey_idle_clock_sample` at 0x8063968: binary calls home_clock_ms, which the source does not call at this point (**cverif-false-alarm**, weak-hooks)
- `keepkey_user_activity` at 0x8063ac4: binary calls reset_idle_time, which the source does not call at this point (**cverif-false-alarm**, weak-hooks)
- `pin_request` at 0x8063cb8: argument 1 of call #21 to strlen: source gives 0x20005a34, binary gives 0x79 for r0=0x8167400e r1=0x77 ret13:msg_write=0x0 ret16:check_for_tiny_msg=0x13 ret19:strlen=0x1 ret20:strlen=0x9 ret21:strlen=0x1 mem[0x77]=0x01 mem[0x78]=0x01 mem[0x79]=0x31 mem[0x20005a34]=0x01 mem[0x20009714]=0x00 (**cverif-false-alarm**, pure-call-again)
- `address_to_script_pubkey` at 0x806b74c: memory at return: 4-byte value stored at (r2 + 3): source gives 0x0, binary gives 0xa7bfa812 for r0=0x42ffffd8 r1=0x8e80844 r2=0x42fffffb r3=0x99cf7f94 ret0:get_curve_by_name=0x4 ret1:base58_decode_check=0x800002 ret1:segwit_addr_decode=0x0 ret2:address_prefix_bytes_len=0x7fffee ret2:base58_decode_check=0x90000000 ret2:memcpy=0x42fffffd ret3:address_check_prefix=0x1 ret3:address_prefix_bytes_len=0xfffffec ret4:address_check_prefix=0x0 ret4:address_prefix_bytes_len=0x68 stk0=0xa7bfa812 mem[0x20009714]=0x00 mem[0x42fffff4]=0x00 mem[0x42fffff4]=0x01 mem[0x43000008]=0x00 mem[0x43000008]=0x01 mem[0x43000008]=0x01 mem[0x43000008]=0x01 mem[0x43000093]=0x00 (**cverif-false-alarm**, oob-callee-result)
- `bip32_node_to_string` at 0x806f484: binary calls strcmp where the source calls strncmp, with a bound that may stop the comparison (**cverif-false-alarm**, literal-strcmp-folded)
- `memcmp_s` at 0x80733e4: binary calls random_permute_char where the source is calling asc_fill (**cverif-false-alarm**, untyped-asm-symbol)
- `webusb_control_vendor_request` at 0x80751f0: memory at return: 2-byte value stored at r3: source gives 0x40, binary gives 0x24 for r0=0xd1e9eb78 r1=0x40037919 r2=0x4 r3=0x60000006 ret0:strlen=0x70004021 ret1:memcpy=0x80000000 stk0=0x77f2d48f mem[0x0]=0x01 mem[0x4]=0xfd mem[0x5]=0xff mem[0x6]=0xff mem[0x7]=0x7f mem[0x200187e0]=0x00 mem[0x200187e1]=0x00 mem[0x200187e2]=0x00 (**cverif-false-alarm**, store-before-copy)
- `usb_standard_get_descriptor` at 0x808be5e: argument 2 of call #1 to memcpy: source gives 0x60000901, binary gives 0xf7dc3f2 for r0=0x40004c60 r1=0xbfe01 r2=0x40004c64 r3=0x37402868 ret0:memcpy=0x60000281 mem[0xbfe03]=0x80 mem[0xbfe04]=0x02 mem[0xf7dc3f2]=0x80 mem[0x37402868]=0x7f mem[0x37402869]=0x00 mem[0x40004c64]=0x72 mem[0x40004c65]=0xbd mem[0x40004c66]=0x7d (**unspecified-behaviour**, usb-buf-alias)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct` (27 marks placed; 21 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 5 bounded, 30 proved, 81 violation.

- `sha256_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Update`: the condition of the branch `beq 0x8078378` depends on secrets (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Final`: the address of a 1-byte store depends on secrets (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Raw`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha512_Update`: the condition of the branch `beq 0x8078ab8` depends on secrets (**cverif-false-alarm**, ct-coarse-memory)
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
- `sha3_Update`: the condition of the branch `blt 0x8080866` depends on secrets (**cverif-false-alarm**, ct-coarse-memory)
- `keccak_Final`: the condition of the branch `blt 0x8080950` depends on secrets (**cverif-false-alarm**, ct-coarse-memory)
- `keccak_512`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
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
- `bn_multiply_long`: the address of a 4-byte load depends on secrets (**timing-leak**, ct-table-index)
- `bn_multiply_reduce_step`: `umull r3, r10, r4, r3` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `bn_multiply_reduce`: not constant time (**timing-leak**, ct-umull)
- `aes_encrypt`: the condition of the branch `beq 0x8087280` depends on secrets (**spec-too-broad**, ct-aes-cbc-status)
- `aes_decrypt`: the condition of the branch `beq 0x8087fb4` depends on secrets (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_encrypt`: not constant time (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_decrypt`: not constant time (**spec-too-broad**, ct-aes-cbc-status)
- `ed25519_publickey_keccak`: not constant time (**timing-leak**, ct-umull)
- `ed25519_sign_keccak`: not constant time (**timing-leak**, ct-umull)
- `sha3_process_block`: the address of a 4-byte load depends on secrets (**cverif-false-alarm**, ct-explicit-bzero)
- `init_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_k_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_k_random`: the call to random32 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and random32 is not checked as constant time for that (**declassified-by-design**, ct-random-z)
- `curve_to_jacobian`: not constant time (**declassified-by-design**, ct-random-z)
- `jacobian_to_curve`: not constant time (**timing-leak**, ct-table-index)
- `point_jacobian_add`: the condition of the branch `beq 0x8081502` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:266) (**cverif-false-alarm**, ct-coarse-memory)
- `point_jacobian_double`: not constant time (**timing-leak**, ct-umull)
- `curve25519_mul`: `umull r1, r4, r2, r4` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `curve25519_square`: `umull r2, r1, r3, r2` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `curve25519_recip`: `umull r2, r1, r3, r9` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `barrett_reduce256_modm`: `umull r3, r2, r3, lr` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `mul256_modm`: `umull r7, r6, r8, lr` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `expand256_modm`: the call to U8TO32_LE may read secrets from memory (stored there by this function, or by a call it gave secrets to), and U8TO32_LE is not checked as constant time for that (**cverif-false-alarm**, ct-header-static)
- `expand_raw256_modm`: the call to U8TO32_LE may read secrets from memory (stored there by this function, or by a call it gave secrets to), and U8TO32_LE is not checked as constant time for that (**cverif-false-alarm**, ct-header-static)
- `contract256_modm`: argument 2 of the call to U32TO8_LE depends on secrets (**cverif-false-alarm**, ct-header-static)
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
| verify | cverif on the published bytes, 10 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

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
