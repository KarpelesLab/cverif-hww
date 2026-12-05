# keepkey/keepkey-btconly 7.14.3

Verified on 2026-12-06 with cverif 0.1.5.

## Result

| | |
|---|---|
| functions | 713 proved, 144 bounded, 22 mismatch, 7 inconclusive, 14 unsupported |
| code bytes proved | 250406 of 358096 (69.9%) |
| source statements and branches proved | 9716 of 15953 (60.9%) |
| initialised data | 657 objects compared, 1 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 21 cverif-false-alarm, 1 unspecified-behaviour.

- `layout_xpub_notification` at 0x8060d3c: binary calls font_height where the source is calling strcmp (**cverif-false-alarm**, string-builtins)
- `keepkey_before_message_dispatch` at 0x8063274: binary calls auto_lock_if_due, which the source does not call at this point (**cverif-false-alarm**, weak-hooks)
- `keepkey_idle_clock_sample` at 0x8063968: binary calls home_clock_ms, which the source does not call at this point (**cverif-false-alarm**, weak-hooks)
- `keepkey_user_activity` at 0x8063ac4: binary calls reset_idle_time, which the source does not call at this point (**cverif-false-alarm**, weak-hooks)
- `prepare_input_node` at 0x80654e4: binary calls memcmp, which the source does not call at this point (**cverif-false-alarm**, string-builtins)
- `check_change_bip32_path` at 0x8065be8: binary calls memcmp, which the source does not call at this point (**cverif-false-alarm**, string-builtins)
- `address_to_script_pubkey` at 0x806b74c: memory at return: 4-byte value stored at r3: source gives 0x2, binary gives 0x80050144 for r0=0x4014320 r1=0x518ffc r2=0x200000e r3=0x86004004 ret0:get_curve_by_name=0x10000000 ret1:base58_decode_check=0x80000004 ret1:segwit_addr_decode=0x80000000 ret2:address_prefix_bytes_len=0x7ffffff0 ret2:base58_decode_check=0x20 ret2:memcpy=0x2000010 ret3:address_check_prefix=0x1 ret3:address_prefix_bytes_len=0xc stk0=0xc010448e mem[0x401433c]=0x00 mem[0x401433c]=0x00 mem[0x4014350]=0x00 mem[0x4014350]=0x01 mem[0x40143db]=0x01 mem[0x20009714]=0x00 (**cverif-false-alarm**, frame-overlap)
- `identity_field_is_unambiguous` at 0x806e004: return value: source gives 0x1, binary gives 0x0 for r1=0x0 mem[0x0]=0xa2 mem[0x1]=0x01 mem[0x20009714]=0x01 (**cverif-false-alarm**, static-specialised)
- `addAuthAccount` at 0x806ea1c: binary calls memzero where the source is calling strlen (**cverif-false-alarm**, string-builtins)
- `removeAuthAccount` at 0x806ebfc: binary returns without calling strlen (**cverif-false-alarm**, string-builtins)
- `bip32_node_to_string` at 0x806f484: binary calls strcmp where the source is calling strncmp (**cverif-false-alarm**, string-builtins)
- `webusb_control_vendor_request` at 0x80751f0: argument 2 of call #2 to memcpy: source gives 0x0, binary gives 0x9b002020 for r0=0x744afb7c r1=0x30080268 r2=0x300802ec r3=0xe0000006 ret0:strlen=0x20 ret1:memcpy=0x20000003 stk0=0x77f2948f mem[0x20000000]=0x80 mem[0x200187e0]=0x00 mem[0x200187e0]=0x20 mem[0x200187e1]=0x00 mem[0x200187e1]=0x20 mem[0x200187e2]=0x00 mem[0x200187e2]=0x00 mem[0x200187e3]=0x00 (**cverif-false-alarm**, string-builtins)
- `base32_8to5_raw` at 0x8078cd8: memory at return: 1-byte value stored at (r2 + 4): source gives 0x2, binary gives 0x0 for r0=0x4007fffe r2=0x40080005 mem[0x4007fffe]=0x00 mem[0x4007ffff]=0x08 mem[0x40080000]=0x2a mem[0x40080001]=0x88 mem[0x40080002]=0xc0 (**cverif-false-alarm**, static-specialised)
- `base32_8to5` at 0x8078d7c: return value: source gives 0x0, binary gives 0x1 for r0=0x80000000 r2=0x80080006 r3=0x0 (**cverif-false-alarm**, static-specialised)
- `ed25519_publickey` at 0x8083e50: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 273)[31:4])): source gives 0x1, binary gives 0x0 for r0=0x707fffe r1=0xc0000006 mem[0x3ffffee0]=0x01 mem[0x3ffffee1]=0x00 mem[0x3ffffee2]=0x00 mem[0x3ffffee3]=0x00 (**cverif-false-alarm**, realigned-local)
- `ed25519_sign` at 0x8083edc: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 897)[31:4]) + 160): source gives 0x2, binary gives 0x0 for r0=0xb0000500 r2=0x85212f82 r3=0x34000002 mem[0xcbfffd10]=0x02 mem[0xcbfffd11]=0x00 mem[0xcbfffd12]=0x00 mem[0xcbfffd13]=0x00 (**cverif-false-alarm**, realigned-local)
- `curve25519_scalarmult_basepoint` at 0x8084044: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 337)[31:4]) + 208): source gives 0x2, binary gives 0x0 for r0=0x7000008 r1=0x7ebfff00 mem[0xf0c00080]=0x02 mem[0xf0c00081]=0x00 mem[0xf0c00082]=0x00 mem[0xf0c00083]=0x00 (**cverif-false-alarm**, realigned-local)
- `ed25519_publickey_keccak` at 0x8084378: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 273)[31:4])): source gives 0x4, binary gives 0x0 for r0=0xc49dff5c r1=0x1fd00007 mem[0x7fffff20]=0x04 mem[0x7fffff21]=0x00 mem[0x7fffff22]=0x00 mem[0x7fffff23]=0x00 (**cverif-false-alarm**, realigned-local)
- `ed25519_sign_keccak` at 0x8084404: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 1089)[31:4]) + 160): source gives 0x2, binary gives 0x0 for r0=0x9f2c09fc r2=0x80800108 r3=0xcdc80204 mem[0x80000050]=0x02 mem[0x80000051]=0x00 mem[0x80000052]=0x00 mem[0x80000053]=0x00 (**cverif-false-alarm**, realigned-local)
- `ed25519_publickey_sha3` at 0x808461c: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 273)[31:4])): source gives 0x4, binary gives 0x0 for r0=0xc49dff5c r1=0x1fd00007 mem[0x7fffff20]=0x04 mem[0x7fffff21]=0x00 mem[0x7fffff22]=0x00 mem[0x7fffff23]=0x00 (**cverif-false-alarm**, realigned-local)
- `ed25519_sign_sha3` at 0x80846a8: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 1089)[31:4]) + 160): source gives 0x2, binary gives 0x0 for r0=0x9f2c09fc r2=0x80800108 r3=0xcdc80204 mem[0x80000050]=0x02 mem[0x80000051]=0x00 mem[0x80000052]=0x00 mem[0x80000053]=0x00 (**cverif-false-alarm**, realigned-local)
- `usb_standard_get_descriptor` at 0x808be5e: argument 2 of call #1 to memcpy: source gives 0x7cf15e11, binary gives 0x8628c1ee for r0=0x79fffe10 r1=0x87a5fffe r2=0x79fffe14 r3=0x6000000 ret0:memcpy=0x7cf15e11 mem[0x6000000]=0x7f mem[0x6000001]=0x00 mem[0x79fffe14]=0xee mem[0x79fffe15]=0xc1 mem[0x79fffe16]=0x28 mem[0x79fffe17]=0x86 mem[0x79fffe20]=0x11 mem[0x79fffe21]=0x5e (**unspecified-behaviour**, usb-buf-alias)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct` (0 marks placed; 21 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 7 bounded, 6 inconclusive, 17 proved, 41 violation.

- `sha256_Update`: the condition of the branch `beq 0x8078378` depends on secrets (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Final`: the address of a 1-byte store depends on secrets (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha512_Update`: the condition of the branch `beq 0x8078ab8` depends on secrets (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Final`: the address of a 1-byte store depends on secrets (**cverif-false-alarm**, ct-coarse-memory)
- `hmac_sha512_Final`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha512`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `memzero`: argument 1 of the call to explicit_bzero depends on secrets (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_drbg_init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_drbg_reseed`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_drbg_generate`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `update_k`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `bn_cnegate`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `bn_mult_k`: not constant time (**timing-leak**, ct-umull)
- `bn_mod`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `bn_multiply`: not constant time (**timing-leak**, ct-table-index)
- `bn_fast_mod`: `umull r5, r8, r7, r5` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `bn_addmod`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `point_add`: the condition of the branch `cbnz r0, 0x80811ea` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:48) (**cverif-false-alarm**, ct-coarse-memory)
- `point_double`: the condition of the branch `cbnz r0, 0x8080fa2` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:94) (**cverif-false-alarm**, ct-coarse-memory)
- `point_multiply`: the condition of the branch `cbz r0, 0x8081a78` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:413) (**declassified-by-design**, ct-key-validity)
- `point_is_infinity`: the condition of the branch `cbz r0, 0x8080f3a` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:144) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_equal`: the condition of the branch `cbz r0, 0x8081128` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:149) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_negative_of`: the condition of the branch `cbnz r0, 0x808116e` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:156) (**cverif-false-alarm**, ct-coarse-memory)
- `scalar_multiply`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdsa_get_public_key33`: the condition of the branch `cbz r0, 0x8081d8e` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:793) (**declassified-by-design**, ct-key-validity)
- `ecdsa_get_public_key65`: the condition of the branch `cbz r0, 0x8081e46` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:819) (**declassified-by-design**, ct-key-validity)
- `bn_multiply_long`: the address of a 4-byte load depends on secrets (**timing-leak**, ct-table-index)
- `bn_multiply_reduce_step`: `umull r3, r10, r4, r3` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `bn_multiply_reduce`: not constant time (**timing-leak**, ct-umull)
- `aes_decrypt`: the condition of the branch `beq 0x8087fb4` depends on secrets (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_encrypt`: the condition of the branch `bne 0x808394c` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/aes/aes_modes.c:330) (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_decrypt`: the condition of the branch `bne 0x8083ac8` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/aes/aes_modes.c:424) (**spec-too-broad**, ct-aes-cbc-status)
- `init_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_k_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_k_random`: the call to random32 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and random32 is not checked as constant time for that (**declassified-by-design**, ct-random-z)
- `curve_to_jacobian`: not constant time (**declassified-by-design**, ct-random-z)
- `jacobian_to_curve`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `point_jacobian_add`: the condition of the branch `beq 0x8081502` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey-btconly/7.14.3/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:266) (**cverif-false-alarm**, ct-coarse-memory)
- `point_jacobian_double`: not constant time (**timing-leak**, ct-umull)
- mark dropped: `hmac_sha256_Init`: cverif: --constant-time: no function hmac_sha256_Init in the sources (a mark of the symbol table)
- mark dropped: `hmac_sha256`: cverif: --constant-time: no function hmac_sha256 in the sources (a mark of the symbol table)
- mark dropped: `hmac_sha512_Init`: cverif: --constant-time: no function hmac_sha512_Init in the sources (a mark of the symbol table)
- mark dropped: `hmac_sha512`: cverif: --constant-time: no function hmac_sha512 in the sources (a mark of the symbol table)
- mark dropped: `aes_encrypt_key256`: cverif: --constant-time: no function aes_encrypt_key256 in the sources (a mark of the symbol table)
- mark dropped: `aes_decrypt_key256`: cverif: --constant-time: no function aes_decrypt_key256 in the sources (a mark of the symbol table)
- mark dropped: `aes_cbc_encrypt`: cverif: --constant-time: no function aes_cbc_encrypt in the sources (a mark of the symbol table)
- mark dropped: `aes_cbc_decrypt`: cverif: --constant-time: no function aes_cbc_decrypt in the sources (a mark of the symbol table)
- mark dropped: `init_rfc6979`: cverif: --constant-time: no function init_rfc6979 in the sources (a mark of the symbol table)
- mark dropped: `generate_k_rfc6979`: cverif: --constant-time: no function generate_k_rfc6979 in the sources (a mark of the symbol table)
- mark dropped: `ed25519_publickey_keccak`: cverif: --constant-time: no function ed25519_publickey_keccak in the sources (a mark of the symbol table)
- mark dropped: `ed25519_sign_keccak`: cverif: --constant-time: no function ed25519_sign_keccak in the sources (a mark of the symbol table)
- mark dropped: `aes_encrypt`: cverif: --constant-time: no function aes_encrypt in the sources (a mark of the symbol table)
- mark dropped: `aes_decrypt`: cverif: --constant-time: no function aes_decrypt in the sources (a mark of the symbol table)
- mark dropped: `hmac_drbg_init`: cverif: --constant-time: no function hmac_drbg_init in the sources (a mark of the symbol table)
- mark dropped: `hmac_drbg_generate`: cverif: --constant-time: no function hmac_drbg_generate in the sources (a mark of the symbol table)
- mark dropped: `sha256_Transform`: cverif: --constant-time: no function sha256_Transform in the sources (a mark of the symbol table)
- mark dropped: `sha512_Transform`: cverif: --constant-time: no function sha512_Transform in the sources (a mark of the symbol table)
- mark dropped: `memzero`: cverif: --constant-time: no function memzero in the sources (a mark of the symbol table)
- mark dropped: `point_multiply`: cverif: --constant-time: no function point_multiply in the sources (a mark of the symbol table)
- mark dropped: `scalar_multiply`: cverif: --constant-time: no function scalar_multiply in the sources (a mark of the symbol table)
- mark dropped: `ecdsa_sign_digest`: cverif: --constant-time: no function ecdsa_sign_digest in the sources (a mark of the symbol table)
- mark dropped: `ecdsa_get_public_key33`: cverif: --constant-time: no function ecdsa_get_public_key33 in the sources (a mark of the symbol table)
- mark dropped: `ecdsa_get_public_key65`: cverif: --constant-time: no function ecdsa_get_public_key65 in the sources (a mark of the symbol table)
- mark dropped: `ed25519_publickey`: cverif: --constant-time: no function ed25519_publickey in the sources (a mark of the symbol table)
- mark dropped: `ed25519_sign`: cverif: --constant-time: no function ed25519_sign in the sources (a mark of the symbol table)
- mark dropped: `curve25519_scalarmult_basepoint`: cverif: --constant-time: no function curve25519_scalarmult_basepoint in the sources (a mark of the symbol table)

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
