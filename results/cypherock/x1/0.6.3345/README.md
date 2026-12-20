# cypherock/x1 0.6.3345

Verified on 2026-12-21 with cverif 0.2.4.

## Result

| | |
|---|---|
| functions | 947 proved, 261 bounded, 44 mismatch, 76 inconclusive, 330 unsupported |
| code bytes proved | 175121 of 457885 (38.2%) |
| source statements and branches proved | 17395 of 33419 (52.1%) |
| initialised data | 1953 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 38 cverif-false-alarm, 6 unspecified-behaviour.

- `_read` at 0x8029b64: binary returns without calling __io_getchar (**unspecified-behaviour**, weak-undefined-call)
- `atcab_base64decode_` at 0x803aafc: binary calls calloc where the source divides, and its code does not divide: it returns 0 for 4294967295 / 3, not 1431655765 (**cverif-false-alarm**, malloc-memset-calloc)
- `bn_mult_k` at 0x803fdd4: memory at return: 4-byte value stored at (r0 + 4): source gives 0x3bee6829, binary gives 0x1cef6810 for r0=0xbfefffc8 r2=0xbfefffc4 mem[0x200007ca]=0x01 mem[0x20000800]=0x0a mem[0x2000150c]=0x00 mem[0x20005e30]=0x00 mem[0x2000618e]=0x00 mem[0x20007b60]=0x08 mem[0x200090f8]=0x00 mem[0x200090f9]=0x00 (**cverif-false-alarm**, bn-strict-aliasing)
- `bn_fast_mod` at 0x8040714: memory at return: 4-byte value stored at (r0 + 4): source gives 0x3ee4375, binary gives 0x1850b273 for r0=0x8f800000 r1=0x8f7ffffc mem[0x200007ca]=0x01 mem[0x20000800]=0x0a mem[0x2000150c]=0x00 mem[0x20005e30]=0x00 mem[0x2000618e]=0x00 mem[0x20007b60]=0x08 mem[0x200090f8]=0x00 mem[0x200090f9]=0x00 (**cverif-false-alarm**, bn-strict-aliasing)
- `bn_addmod` at 0x8041890: memory at return: 4-byte value stored at (r0 + 4): source gives 0x4c064a4, binary gives 0x3cdfc020 for r0=0x5a6ff90c r1=0x5a6fb8ec r2=0x5a6ff908 mem[0x200007ca]=0x01 mem[0x20000800]=0x0a mem[0x2000150c]=0x00 mem[0x20005e30]=0x00 mem[0x2000618e]=0x00 mem[0x20007b60]=0x08 mem[0x200090f8]=0x00 mem[0x200090f9]=0x00 (**cverif-false-alarm**, bn-strict-aliasing)
- `recover_share_from_shares` at 0x8056534: memory at return: 1-byte value stored at (stk0 + 1): source gives 0x56, binary gives 0xe6 for r2=0xa8000001 r3=0x20000000 stk0=0x20000000 stk4:8=0x0 mem[0x80bc528]=0x5f mem[0x80bc52c]=0xd8 mem[0x80bc5bd]=0xef mem[0x80bc5c1]=0x9d mem[0x80bc61c]=0x32 mem[0x80bc621]=0xc7 mem[0x80bc67e]=0x1e mem[0x80bc6b5]=0xa9 (**cverif-false-alarm**, vla-param-stride)
- `recover_secret_from_shares` at 0x805668c: memory at return: 1-byte value stored at (stk0 + 1): source gives 0x3a, binary gives 0xee for r2=0x7b77ffff r3=0x7b780002 stk0=0x7b780002 mem[0x80bc518]=0x01 mem[0x80bc52d]=0x73 mem[0x80bc531]=0x02 mem[0x80bc533]=0x0a mem[0x80bc539]=0x34 mem[0x80bc5be]=0x2a mem[0x80bc5f4]=0xc6 mem[0x80bc5f6]=0xf3 (**cverif-false-alarm**, vla-param-stride)
- `style_mod_def` at 0x805911c: memory at return: 1-byte value stored at (r1 + 8): source gives 0x0, binary gives 0x2 for r0=0x80007ffe r1=0x4 mem[0xc]=0x02 mem[0x200007ca]=0x01 mem[0x20000800]=0x0a mem[0x2000150c]=0x00 mem[0x20005e30]=0x00 mem[0x2000618e]=0x00 mem[0x20007b60]=0x08 mem[0x200090f8]=0x00 (**unspecified-behaviour**, lvgl-color-union)
- `style_mod_edit_def` at 0x8059130: memory at return: 1-byte value stored at (r1 + 8): source gives 0x0, binary gives 0x2 for r0=0x80007ffe r1=0x4 mem[0xc]=0x02 mem[0x200007ca]=0x01 mem[0x20000800]=0x0a mem[0x2000150c]=0x00 mem[0x20005e30]=0x00 mem[0x2000618e]=0x00 mem[0x20007b60]=0x08 mem[0x200090f8]=0x00 (**unspecified-behaviour**, lvgl-color-union)
- `lv_style_init` at 0x805cfcc: memory at return: 1-byte value stored at 0x2000900a: source gives 0x1, binary gives 0x3 for mem[0x200007ca]=0x01 mem[0x20000800]=0x0a mem[0x2000150c]=0x00 mem[0x20005e30]=0x00 mem[0x2000618e]=0x00 mem[0x20007b60]=0x08 mem[0x2000900a]=0x02 mem[0x200090f8]=0x00 (**unspecified-behaviour**, lvgl-color-union)
- `lv_mem_alloc` at 0x80619b0: binary calls memset, which the source does not call at this point (**cverif-false-alarm**, lvgl-heap-wrap)
- `lv_mem_realloc` at 0x8061a34: binary calls memset, which the source does not call at this point (**cverif-false-alarm**, lvgl-heap-wrap)
- `style_mod` at 0x8066070: memory at return: 1-byte value stored at (r1 + 8): source gives 0x0, binary gives 0x2 for r0=0x80007ffe r1=0x4 mem[0xc]=0x02 mem[0x200007ca]=0x01 mem[0x20000800]=0x0a mem[0x2000150c]=0x00 mem[0x20005e30]=0x00 mem[0x2000618e]=0x00 mem[0x20007b60]=0x08 mem[0x200090f8]=0x00 (**unspecified-behaviour**, lvgl-color-union)
- `style_mod_edit` at 0x8066084: memory at return: 1-byte value stored at (r1 + 8): source gives 0x0, binary gives 0x2 for r0=0x80007ffe r1=0x4 mem[0xc]=0x02 mem[0x200007ca]=0x01 mem[0x20000800]=0x0a mem[0x2000150c]=0x00 mem[0x20005e30]=0x00 mem[0x2000618e]=0x00 mem[0x20007b60]=0x08 mem[0x200090f8]=0x00 (**unspecified-behaviour**, lvgl-color-union)
- `caq_peek` at 0x80664f0: binary calls memcpy, which the source does not call at this point (**cverif-false-alarm**, struct-return-temp)
- `p0_get_evt` at 0x80676c8: return value: source gives 0x0, binary gives 0x11 for r0=0x2000afb4 mem[0x200007ca]=0x01 mem[0x20000800]=0x0a mem[0x2000150c]=0x00 mem[0x20005e30]=0x00 mem[0x2000618e]=0x00 mem[0x20007b60]=0x08 mem[0x200090f8]=0x00 mem[0x200090f9]=0x00 (**cverif-false-alarm**, static-escape-memcpy)
- `manager_send_error` at 0x8069358: binary calls pb_ostream_from_buffer where the source is calling manager_send_result (**cverif-false-alarm**, inlined-unsupported-callee)
- `btc_send_error` at 0x8069824: binary calls pb_ostream_from_buffer where the source is calling btc_send_result (**cverif-false-alarm**, inlined-unsupported-callee)
- `btc_sign_transaction` at 0x806aef4: binary calls pb_ostream_from_buffer where the source is calling btc_send_result (**cverif-false-alarm**, inlined-unsupported-callee)
- `hash_struct` at 0x806d5d0: return value: source gives 0x1, binary gives 0x0 for r0=0x7fffe25c r1=0x80000001 ret0:malloc=0x7fffe249 ret1:memcpy=0x7fffe249 mem[0x200007ca]=0x01 mem[0x20000800]=0x0a mem[0x2000150c]=0x00 mem[0x20005e30]=0x00 mem[0x2000618e]=0x00 mem[0x20007b60]=0x08 mem[0x200090f8]=0x00 mem[0x200090f9]=0x00 (**cverif-false-alarm**, malloc-overlap)
- `evm_send_error` at 0x806d698: binary calls pb_ostream_from_buffer where the source is calling evm_send_result (**cverif-false-alarm**, inlined-unsupported-callee)
- `evm_sign_transaction` at 0x806e91c: binary calls pb_ostream_from_buffer where the source is calling evm_send_result (**cverif-false-alarm**, inlined-unsupported-callee)
- `near_send_error` at 0x806fdfc: binary calls pb_ostream_from_buffer where the source is calling near_send_result (**cverif-false-alarm**, inlined-unsupported-callee)
- `solana_send_error` at 0x8070aec: binary calls pb_ostream_from_buffer where the source is calling solana_send_result (**cverif-false-alarm**, inlined-unsupported-callee)
- `solana_sign_transaction` at 0x8071210: binary calls pb_ostream_from_buffer where the source is calling solana_send_result (**cverif-false-alarm**, inlined-unsupported-callee)
- `exchange_send_error` at 0x8072aec: binary calls pb_ostream_from_buffer where the source is calling exchange_send_result (**cverif-false-alarm**, inlined-unsupported-callee)
- `tron_send_error` at 0x80734fc: binary calls pb_ostream_from_buffer where the source is calling tron_send_result (**cverif-false-alarm**, inlined-unsupported-callee)
- `tron_sign_transaction` at 0x807408c: binary calls pb_ostream_from_buffer where the source is calling tron_send_result (**cverif-false-alarm**, inlined-unsupported-callee)
- `inheritance_send_error` at 0x80744c0: binary calls pb_ostream_from_buffer where the source is calling inheritance_send_result (**cverif-false-alarm**, inlined-unsupported-callee)
- `starknet_send_error` at 0x8075be0: binary calls pb_ostream_from_buffer where the source is calling starknet_send_result (**cverif-false-alarm**, inlined-unsupported-callee)
- `hash_fee_field` at 0x8076854: binary calls f251_copy where the source is calling poseidon_hash_many (**cverif-false-alarm**, inlined-unsupported-callee)
- `xrp_send_error` at 0x80780f8: binary calls pb_ostream_from_buffer where the source is calling xrp_send_result (**cverif-false-alarm**, inlined-unsupported-callee)
- `xrp_sign_transaction` at 0x8078788: binary calls pb_ostream_from_buffer where the source is calling xrp_send_result (**cverif-false-alarm**, inlined-unsupported-callee)
- `icp_send_error` at 0x8079028: binary calls pb_ostream_from_buffer where the source is calling icp_send_result (**cverif-false-alarm**, inlined-unsupported-callee)
- `icp_sign_transaction` at 0x8079b58: binary calls pb_ostream_from_buffer where the source is calling icp_send_result (**cverif-false-alarm**, inlined-unsupported-callee)
- `constellation_send_error` at 0x807b400: binary calls pb_ostream_from_buffer where the source is calling constellation_send_result (**cverif-false-alarm**, inlined-unsupported-callee)
- `encode_txn` at 0x807b610: binary calls strnlen where the source is calling strcat (**cverif-false-alarm**, strcat-fold)
- `stellar_send_error` at 0x807c828: binary calls pb_ostream_from_buffer where the source is calling stellar_send_result (**cverif-false-alarm**, inlined-unsupported-callee)
- `stellar_sign_transaction` at 0x807cf98: binary calls pb_ostream_from_buffer where the source is calling stellar_send_result (**cverif-false-alarm**, inlined-unsupported-callee)
- `canton_send_error` at 0x807da20: binary calls pb_ostream_from_buffer where the source is calling canton_send_result (**cverif-false-alarm**, inlined-unsupported-callee)
- `canton_sign_txn_external` at 0x8081398: local fetch_valid_input.response#5@6 (offset 12) at call #15 to canton_send_result: source gives 0x0, binary gives 0x20000002 for r0=0xe30142f8 ret10:malloc=0xe3014305 ret12:canton_get_query=0x1 ret13:memcpy=0xe3014305 ret2:canton_derivation_path_guard=0x1 ret3:get_wallet_name_by_id=0x1 ret4:snprintf=0x3b930000 ret5:core_scroll_page=0x1 mem[0x200007ca]=0x01 mem[0x20000800]=0x0a mem[0x2000150c]=0x00 mem[0x20005e30]=0x00 mem[0x2000618e]=0x00 mem[0x20007b60]=0x08 mem[0x200090f8]=0x00 mem[0x200090f9]=0x00 (**cverif-false-alarm**, malloc-overlap)
- `sia_send_error` at 0x80817b4: binary calls pb_ostream_from_buffer where the source is calling sia_send_result (**cverif-false-alarm**, inlined-unsupported-callee)
- `sia_sign_transaction` at 0x80826e0: binary calls pb_ostream_from_buffer where the source is calling sia_send_result (**cverif-false-alarm**, inlined-unsupported-callee)
- `extract_data` at 0x8082db0: binary calls explicit_bzero where the source is calling memcmp (**cverif-false-alarm**, memcmp-inline)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct` (26 marks placed; 34 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 10 bounded, 19 inconclusive, 30 proved, 26 violation.

- `memzero`: argument 1 (a pointer) of the call to explicit_bzero depends on secrets (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Final`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha512_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha512_Final`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha512_Raw`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `aes_encrypt_key256`: the address of a 4-byte load depends on secrets (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt`: the condition of the branch `beq 0x803c33a` depends on secrets (**spec-too-broad**, ct-aes-cbc-status)
- `aes_decrypt`: the condition of the branch `beq 0x803d172` depends on secrets (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_decrypt`: not constant time (**spec-too-broad**, ct-aes-cbc-status)
- `keccak_Final`: the condition of the branch `bge 0x8055c68` depends on secrets (**cverif-false-alarm**, ct-coarse-memory)
- `keccak_512`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `bn_multiply`: not constant time (**timing-leak**, ct-table-index)
- `scalar_multiply`: the condition of the branch `beq 0x804a80c` depends on secrets (**declassified-by-design**, ct-key-validity)
- `ecdh_multiply`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ecdsa_get_public_key33`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ed25519_sign`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `bn_multiply_long`: the address of a 4-byte load depends on secrets (**timing-leak**, ct-table-index)
- `hmac_sha512`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_drbg_init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_drbg_generate`: argument 1 of the call to update_k points to secret memory, and update_k is not known to be constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `init_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_k_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `curve_to_jacobian`: not constant time (**timing-leak**, ct-table-index)
- `point_jacobian_add`: the condition of the branch `bne 0x8049df0` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/cypherock/x1/0.6.3345/build/bundle/root/__w/x1_wallet_firmware/x1_wallet_firmware/x1_wallet_firmware/common/libraries/crypto/ecdsa.c:286) (**cverif-false-alarm**, ct-coarse-memory)
- `ge25519_scalarmult_base_niels`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `update_k`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://github.com/Cypherock/x1_wallet_firmware/releases/download/v0.6.3345/Cypherock-Main.bin`, sha256 `aafd23c0e5050ea7654df05789ded6594052f014fe10cd754118f1850071f4c3` |
| source | https://github.com/Cypherock/x1_wallet_firmware.git, tag `v0.6.3345`, commit `642271fc7ceb1290d50cb0f923445e1a5c5121d6` |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `aafd23c0e5050ea7654df05789ded6594052f014fe10cd754118f1850071f4c3`) |
| bundle | 569 translation units linked into the firmware; relink with a map identical; 103 linked inputs without source (toolchain libraries) |
| toolchain | arm-none-eabi-gcc (GNU Arm Embedded Toolchain 10.3-2021.10) 10.3.1 20210824 (release) |
| extract | code at 0x8023000, 700228 bytes; every published byte is in a section of the ELF verified (except 64 bytes of erased flash) |
| verify | cverif on the published bytes, 1 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link map. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | initialised data | other | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|---:|
| C | 418508 | 0 | 1202 | 0 | 235642 | 655352 | 93.6% |
| toolchain libraries (newlib, libgcc) | 40236 | 0 | 2476 | 12 | 992 | 43716 | 6.2% |
| linker fill | 0 | 508 | 0 | 0 | 0 | 508 | 0.1% |
| assembly | 100 | 0 | 0 | 392 | 0 | 492 | 0.1% |
| no source (crtbegin.o) | 64 | 0 | 0 | 0 | 0 | 64 | 0.0% |
| embedded binary .fini | 0 | 0 | 0 | 12 | 0 | 12 | 0.0% |
| embedded binary .init | 0 | 0 | 0 | 12 | 0 | 12 | 0.0% |
| embedded binary .fini_array | 0 | 0 | 0 | 4 | 0 | 4 | 0.0% |
| embedded binary .init_array | 0 | 0 | 0 | 4 | 0 | 4 | 0.0% |
| total |  |  |  |  |  | 700164 | |

Binaries embedded in the image (the published bytes):

- `.init` at 0x80932e0, 4 bytes, sha256 `49f493c919ad7ce5b02fc6c6c6d87d37947d03d1e7de7e5106a40897f39f3580`
- `.init` at 0x80932e4, 8 bytes, sha256 `6b4fa78e4edaf0797a92d2ec59978befe7019efe201b7cad3d6ea81fb9173db3`
- `.fini` at 0x80932ec, 4 bytes, sha256 `49f493c919ad7ce5b02fc6c6c6d87d37947d03d1e7de7e5106a40897f39f3580`
- `.fini` at 0x80932f0, 8 bytes, sha256 `6b4fa78e4edaf0797a92d2ec59978befe7019efe201b7cad3d6ea81fb9173db3`
