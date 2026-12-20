# cypherock/x1-btc 0.6.3345

Verified on 2026-12-21 with cverif 0.2.4.

## Result

| | |
|---|---|
| functions | 744 proved, 163 bounded, 18 mismatch, 43 inconclusive, 306 unsupported |
| code bytes proved | 127919 of 338756 (37.8%) |
| source statements and branches proved | 12344 of 22894 (53.9%) |
| initialised data | 912 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 12 cverif-false-alarm, 6 unspecified-behaviour.

- `_read` at 0x8029b64: binary returns without calling __io_getchar (**unspecified-behaviour**, weak-undefined-call)
- `bn_mult_k` at 0x803f498: memory at return: 4-byte value stored at (r0 + 4): source gives 0x18786151, binary gives 0x39697db1 for r0=0x1efdcff0 r2=0x1efdcfec mem[0x1efdcfec]=0xa0 mem[0x1efdcfed]=0x5a mem[0x1efdcfee]=0xee mem[0x1efdcfef]=0x35 mem[0x1efdcff0]=0xa9 mem[0x1efdcff1]=0x2b mem[0x1efdcff2]=0x76 mem[0x1efdcff3]=0xcb (**cverif-false-alarm**, bn-strict-aliasing)
- `bn_fast_mod` at 0x803fdd8: memory at return: 4-byte value stored at (r0 + 4): source gives 0x350c70eb, binary gives 0x316110fe for r0=0x92494020 r1=0x9249401c mem[0x2000074e]=0x01 mem[0x20000784]=0x0a mem[0x2000146c]=0x00 mem[0x20005d90]=0x00 mem[0x200060a2]=0x00 mem[0x20007a74]=0x0e mem[0x20009010]=0x00 mem[0x20009011]=0x00 (**cverif-false-alarm**, bn-strict-aliasing)
- `bn_addmod` at 0x8040f54: memory at return: 4-byte value stored at (r0 + 4): source gives 0x23f34793, binary gives 0x2defc01c for r0=0xc022020 r1=0xc021fec r2=0xc02201c mem[0xc021fec]=0x09 mem[0xc021fed]=0x88 mem[0xc021fee]=0xa5 mem[0xc021fef]=0xdb mem[0xc021ff0]=0x2a mem[0xc021ff1]=0x3a mem[0xc021ff2]=0xf2 mem[0xc021ff3]=0xed (**cverif-false-alarm**, bn-strict-aliasing)
- `recover_share_from_shares` at 0x805434c: memory at return: 1-byte value stored at (stk0 + 1): source gives 0x3e, binary gives 0xe for r2=0x1 r3=0xfac28834 stk0=0xfac28834 stk4:8=0x0 mem[0x1]=0x63 mem[0x2]=0x58 mem[0x3]=0x15 mem[0x809ee46]=0x66 mem[0x809ee82]=0xb3 mem[0x809eeb3]=0x56 mem[0x809eeef]=0x09 mem[0x809ef31]=0xc7 (**cverif-false-alarm**, vla-param-stride)
- `recover_secret_from_shares` at 0x80544a4: memory at return: 1-byte value stored at (stk0 + 1): source gives 0x17, binary gives 0x44 for r2=0xdc000030 r3=0xdc400031 stk0=0xdc400031 mem[0x809ee72]=0xf1 mem[0x809eebe]=0x40 mem[0x809eed5]=0x8e mem[0x809ef1e]=0xa2 mem[0x809ef29]=0x00 mem[0x809ef3e]=0x81 mem[0x809ef59]=0x2f mem[0x809ef68]=0x96 (**cverif-false-alarm**, vla-param-stride)
- `style_mod_def` at 0x8056a50: memory at return: 1-byte value stored at (r1 + 8): source gives 0x0, binary gives 0x2 for r0=0x80007ffe r1=0x4 mem[0xc]=0x02 mem[0x2000074e]=0x01 mem[0x20000784]=0x0a mem[0x2000146c]=0x00 mem[0x20005d90]=0x00 mem[0x200060a2]=0x00 mem[0x20007a74]=0x08 mem[0x20009010]=0x00 (**unspecified-behaviour**, lvgl-color-union)
- `style_mod_edit_def` at 0x8056a64: memory at return: 1-byte value stored at (r1 + 8): source gives 0x0, binary gives 0x2 for r0=0x80007ffe r1=0x4 mem[0xc]=0x02 mem[0x2000074e]=0x01 mem[0x20000784]=0x0a mem[0x2000146c]=0x00 mem[0x20005d90]=0x00 mem[0x200060a2]=0x00 mem[0x20007a74]=0x08 mem[0x20009010]=0x00 (**unspecified-behaviour**, lvgl-color-union)
- `lv_style_init` at 0x805a900: memory at return: 1-byte value stored at 0x20008f22: source gives 0x1, binary gives 0x3 for mem[0x2000074e]=0x01 mem[0x20000784]=0x0a mem[0x2000146c]=0x00 mem[0x20005d90]=0x00 mem[0x200060a2]=0x00 mem[0x20007a74]=0x08 mem[0x20008f22]=0x02 mem[0x20009010]=0x00 (**unspecified-behaviour**, lvgl-color-union)
- `lv_mem_alloc` at 0x805f2e4: binary calls memset, which the source does not call at this point (**cverif-false-alarm**, lvgl-heap-wrap)
- `lv_mem_realloc` at 0x805f368: binary calls memset, which the source does not call at this point (**cverif-false-alarm**, lvgl-heap-wrap)
- `style_mod` at 0x80639a4: memory at return: 1-byte value stored at (r1 + 8): source gives 0x0, binary gives 0x2 for r0=0x80007ffe r1=0x4 mem[0xc]=0x02 mem[0x2000074e]=0x01 mem[0x20000784]=0x0a mem[0x2000146c]=0x00 mem[0x20005d90]=0x00 mem[0x200060a2]=0x00 mem[0x20007a74]=0x08 mem[0x20009010]=0x00 (**unspecified-behaviour**, lvgl-color-union)
- `style_mod_edit` at 0x80639b8: memory at return: 1-byte value stored at (r1 + 8): source gives 0x0, binary gives 0x2 for r0=0x80007ffe r1=0x4 mem[0xc]=0x02 mem[0x2000074e]=0x01 mem[0x20000784]=0x0a mem[0x2000146c]=0x00 mem[0x20005d90]=0x00 mem[0x200060a2]=0x00 mem[0x20007a74]=0x08 mem[0x20009010]=0x00 (**unspecified-behaviour**, lvgl-color-union)
- `p0_get_evt` at 0x8064e00: return value: source gives 0x0, binary gives 0x11 for r0=0x2000adcc mem[0x2000074e]=0x01 mem[0x20000784]=0x0a mem[0x2000146c]=0x00 mem[0x20005d90]=0x00 mem[0x200060a2]=0x00 mem[0x20007a74]=0x08 mem[0x20009010]=0x00 mem[0x20009011]=0x00 (**cverif-false-alarm**, static-escape-memcpy)
- `manager_send_error` at 0x8066948: binary calls pb_ostream_from_buffer where the source is calling manager_send_result (**cverif-false-alarm**, inlined-unsupported-callee)
- `btc_send_error` at 0x8066e14: binary calls pb_ostream_from_buffer where the source is calling btc_send_result (**cverif-false-alarm**, inlined-unsupported-callee)
- `btc_sign_transaction` at 0x8068408: binary calls pb_ostream_from_buffer where the source is calling btc_send_result (**cverif-false-alarm**, inlined-unsupported-callee)
- `inheritance_send_error` at 0x8069dd4: binary calls pb_ostream_from_buffer where the source is calling inheritance_send_result (**cverif-false-alarm**, inlined-unsupported-callee)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct` (26 marks placed; 34 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 9 bounded, 19 inconclusive, 30 proved, 27 violation.

- `memzero`: argument 1 (a pointer) of the call to explicit_bzero depends on secrets (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Final`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha512_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha512_Final`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha512_Raw`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `aes_encrypt_key256`: the address of a 4-byte load depends on secrets (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt`: the condition of the branch `beq 0x803be36` depends on secrets (**spec-too-broad**, ct-aes-cbc-status)
- `aes_decrypt`: the condition of the branch `beq 0x803cc6e` depends on secrets (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_encrypt`: not constant time (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_decrypt`: not constant time (**spec-too-broad**, ct-aes-cbc-status)
- `keccak_Final`: the condition of the branch `bge 0x8053b58` depends on secrets (**cverif-false-alarm**, ct-coarse-memory)
- `keccak_512`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `bn_multiply`: not constant time (**timing-leak**, ct-table-index)
- `scalar_multiply`: the condition of the branch `beq 0x8049218` depends on secrets (**declassified-by-design**, ct-key-validity)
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
- `point_jacobian_add`: the condition of the branch `bne 0x80487fc` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/cypherock/x1-btc/0.6.3345/build/bundle/root/__w/x1_wallet_firmware/x1_wallet_firmware/x1_wallet_firmware/common/libraries/crypto/ecdsa.c:286) (**cverif-false-alarm**, ct-coarse-memory)
- `ge25519_scalarmult_base_niels`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `update_k`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://github.com/Cypherock/x1_wallet_firmware/releases/download/v0.6.3345/Cypherock-Main-BTC.bin`, sha256 `bd2ac393165483bfbbc741e543daf76c8daf527273c26a06d48483e50e1be31f` |
| source | https://github.com/Cypherock/x1_wallet_firmware.git, tag `v0.6.3345`, commit `642271fc7ceb1290d50cb0f923445e1a5c5121d6` |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `bd2ac393165483bfbbc741e543daf76c8daf527273c26a06d48483e50e1be31f`) |
| bundle | 408 translation units linked into the firmware; relink with a map identical; 96 linked inputs without source (toolchain libraries) |
| toolchain | arm-none-eabi-gcc (GNU Arm Embedded Toolchain 10.3-2021.10) 10.3.1 20210824 (release) |
| extract | code at 0x8023000, 527560 bytes; every published byte is in a section of the ELF verified (except 56 bytes of erased flash) |
| verify | cverif on the published bytes, 1 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link map. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | initialised data | other | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|---:|
| C | 301708 | 0 | 1043 | 0 | 182679 | 485430 | 92.0% |
| toolchain libraries (newlib, libgcc) | 37620 | 0 | 2476 | 12 | 1016 | 41124 | 7.8% |
| assembly | 100 | 0 | 0 | 392 | 0 | 492 | 0.1% |
| linker fill | 0 | 362 | 0 | 0 | 0 | 362 | 0.1% |
| no source (crtbegin.o) | 64 | 0 | 0 | 0 | 0 | 64 | 0.0% |
| embedded binary .fini | 0 | 0 | 0 | 12 | 0 | 12 | 0.0% |
| embedded binary .init | 0 | 0 | 0 | 12 | 0 | 12 | 0.0% |
| embedded binary .fini_array | 0 | 0 | 0 | 4 | 0 | 4 | 0.0% |
| embedded binary .init_array | 0 | 0 | 0 | 4 | 0 | 4 | 0.0% |
| total |  |  |  |  |  | 527504 | |

Binaries embedded in the image (the published bytes):

- `.init` at 0x8076048, 4 bytes, sha256 `49f493c919ad7ce5b02fc6c6c6d87d37947d03d1e7de7e5106a40897f39f3580`
- `.init` at 0x807604c, 8 bytes, sha256 `6b4fa78e4edaf0797a92d2ec59978befe7019efe201b7cad3d6ea81fb9173db3`
- `.fini` at 0x8076054, 4 bytes, sha256 `49f493c919ad7ce5b02fc6c6c6d87d37947d03d1e7de7e5106a40897f39f3580`
- `.fini` at 0x8076058, 8 bytes, sha256 `6b4fa78e4edaf0797a92d2ec59978befe7019efe201b7cad3d6ea81fb9173db3`
