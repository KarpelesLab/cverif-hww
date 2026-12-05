# keepkey/keepkey 7.14.2

Verified on 2026-12-06 with cverif 0.1.5.

## Result

| | |
|---|---|
| functions | 909 proved, 191 bounded, 44 mismatch, 5 inconclusive, 9 unsupported |
| code bytes proved | 427226 of 574437 (74.4%) |
| source statements and branches proved | 14364 of 23627 (60.8%) |
| initialised data | 658 objects compared, 1 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 42 cverif-false-alarm, 2 unspecified-behaviour.

- `layout_xpub_notification` at 0x8060d4c: binary calls font_height where the source is calling strcmp (**cverif-false-alarm**, string-builtins)
- `layout_cosmos_address_notification` at 0x8061008: binary calls font_height where the source is calling strcmp (**cverif-false-alarm**, string-builtins)
- `layout_ethereum_address_notification` at 0x80610c4: binary calls font_height where the source is calling strcmp (**cverif-false-alarm**, string-builtins)
- `layout_osmosis_address_notification` at 0x80610f4: binary calls font_height where the source is calling strcmp (**cverif-false-alarm**, string-builtins)
- `layout_nano_address_notification` at 0x80611b0: binary calls get_body_font where the source is calling strcmp (**cverif-false-alarm**, string-builtins)
- `cosmos_validate_unsigned_decimal` at 0x80613cc: return value: source gives 0x0, binary gives 0x1 for r0=0x0 mem[0x0]=0x39 mem[0x1]=0x00 mem[0x20009d60]=0x00 mem[0x2000edfc]=0x00 (**cverif-false-alarm**, static-specialised)
- `nano_signTx` at 0x8069e7c: binary calls strcmp where the source is calling strlen (**cverif-false-alarm**, string-builtins)
- `recovery_character` at 0x806bf30: binary calls strchr where the source is calling memzero (**cverif-false-alarm**, string-builtins)
- `tendermint_signTxInit` at 0x807096c: argument 1 of call #4 to memcpy: source gives 0x2000d140, binary gives 0x20002988 for r0=0x2000d0a9 r1=0x40000030 r2=0x25 r3=0x40000078 ret10:tendermint_snprintf=0x0 ret2:strnlen=0x6 ret3:memcpy=0x2000d140 ret5:tendermint_snprintf=0x0 ret7:strlen=0x0 ret9:tendermint_snprintf=0x0 stk0:8=0x1 mem[0x20009d60]=0x00 mem[0x2000d1a8]=0x01 mem[0x2000edfc]=0x00 mem[0x40000068]=0x01 mem[0x40000069]=0x44 mem[0x4000006a]=0x00 mem[0x40000078]=0x4c mem[0x40000079]=0x00 (**cverif-false-alarm**, impossible-pointers)
- `storage_setPin_impl` at 0x80735d4: binary calls memzero where the source is calling strlen (**cverif-false-alarm**, string-builtins)
- `identity_field_is_unambiguous` at 0x8078b70: return value: source gives 0x1, binary gives 0x0 for r1=0x0 mem[0x0]=0xa2 mem[0x1]=0x01 mem[0x20009d60]=0x01 mem[0x2000edfc]=0x01 (**cverif-false-alarm**, static-specialised)
- `addAuthAccount` at 0x80795f8: binary calls memzero where the source is calling strlen (**cverif-false-alarm**, string-builtins)
- `removeAuthAccount` at 0x80797d8: binary returns without calling strlen (**cverif-false-alarm**, string-builtins)
- `binance_serializeCoin` at 0x8079dcc: local tendermint_snprintf.<va>@3 (offset 0) at call #2 to vsnprintf: source gives 0x8001089, binary gives 0x20014000 for r0=0x40000000 ret0:strnlen=0x1 ret1:vsnprintf=0x8000001c mem[0x20009d60]=0x00 mem[0x2000edfc]=0x01 mem[0x40000000]=0x01 mem[0x40000008]=0x00 mem[0x40000008]=0x89 mem[0x40000009]=0x10 mem[0x40000009]=0x40 mem[0x4000000a]=0x00 (**cverif-false-alarm**, impossible-pointers)
- `binance_signTxInit` at 0x807a240: memory at call #4 to sha256_Init: 4-byte value stored at 0x2000e638: source gives 0x0, binary gives 0x100 for r0=0x2000e3b2 r1=0x53f88 ret2:strcmp=0x0 ret4:tendermint_snprintf=0x0 ret6:strlen=0x0 ret9:strlen=0x0 mem[0x53fb4]=0x01 mem[0x53fb8]=0x00 mem[0x53fb9]=0x01 mem[0x53fba]=0x00 mem[0x53fbb]=0x00 mem[0x53fbc]=0x01 mem[0x53fc4]=0x00 mem[0x53fc5]=0x00 (**cverif-false-alarm**, string-builtins)
- `eos_isSupportedAction` at 0x807bf58: return value: source gives 0x1, binary gives 0x0 for r0=0x10 mem[0x18]=0x00 mem[0x19]=0xa6 mem[0x1a]=0x82 mem[0x1b]=0x34 mem[0x1c]=0x00 mem[0x1d]=0x00 mem[0x1e]=0x00 mem[0x1f]=0x00 (**cverif-false-alarm**, eos-64bit-enum)
- `eos_compileActionDelegate` at 0x807c6d4: argument 2 of call #1 to strlcpy: source gives 0x80ba000, binary gives 0x80b9fe9 for r0=0xc08 r1=0x80000006 mem[0xc10]=0x00 mem[0xc11]=0x00 mem[0xc12]=0x00 mem[0xc13]=0x00 mem[0xc14]=0x00 mem[0xc15]=0x00 mem[0xc16]=0x00 mem[0xc17]=0x00 (**cverif-false-alarm**, eos-64bit-enum)
- `eos_compileActionUndelegate` at 0x807c890: argument 2 of call #1 to strlcpy: source gives 0x80ba000, binary gives 0x80b9fe9 for r0=0xc08 r1=0x80000006 mem[0xc10]=0x00 mem[0xc11]=0x00 mem[0xc12]=0x00 mem[0xc13]=0x00 mem[0xc14]=0x00 mem[0xc15]=0x00 mem[0xc16]=0x00 mem[0xc17]=0x00 (**cverif-false-alarm**, eos-64bit-enum)
- `eos_compileActionRefund` at 0x807ca14: argument 2 of call #1 to strlcpy: source gives 0x80ba000, binary gives 0x80b9fe9 for r0=0x10 r1=0x80000006 mem[0x18]=0x00 mem[0x19]=0x00 mem[0x1a]=0x00 mem[0x1b]=0x00 mem[0x1c]=0x00 mem[0x1d]=0x00 mem[0x1e]=0x00 mem[0x1f]=0x00 (**cverif-false-alarm**, eos-64bit-enum)
- `eos_compileActionBuyRam` at 0x807caf8: argument 2 of call #1 to strlcpy: source gives 0x80ba000, binary gives 0x80b9fe9 for r0=0x10 r1=0x80000006 mem[0x18]=0x00 mem[0x19]=0x00 mem[0x1a]=0x00 mem[0x1b]=0x00 mem[0x1c]=0x00 mem[0x1d]=0x00 mem[0x1e]=0x00 mem[0x1f]=0x00 (**cverif-false-alarm**, eos-64bit-enum)
- `eos_compileActionBuyRamBytes` at 0x807cc48: argument 2 of call #1 to strlcpy: source gives 0x80ba000, binary gives 0x80b9fe9 for r0=0xc08 r1=0x80000006 mem[0xc10]=0x00 mem[0xc11]=0x00 mem[0xc12]=0x00 mem[0xc13]=0x00 mem[0xc14]=0x00 mem[0xc15]=0x00 mem[0xc16]=0x00 mem[0xc17]=0x00 (**cverif-false-alarm**, eos-64bit-enum)
- `eos_compileActionSellRam` at 0x807cd78: argument 2 of call #1 to strlcpy: source gives 0x80ba000, binary gives 0x80b9fe9 for r0=0xc08 r1=0x80000006 mem[0xc10]=0x00 mem[0xc11]=0x00 mem[0xc12]=0x00 mem[0xc13]=0x00 mem[0xc14]=0x00 mem[0xc15]=0x00 mem[0xc16]=0x00 mem[0xc17]=0x00 (**cverif-false-alarm**, eos-64bit-enum)
- `eos_compileActionVoteProducer` at 0x807ce84: argument 2 of call #1 to strlcpy: source gives 0x80ba000, binary gives 0x80b9fe9 for r0=0xc08 r1=0x80000006 mem[0xc10]=0x00 mem[0xc11]=0x00 mem[0xc12]=0x00 mem[0xc13]=0x00 mem[0xc14]=0x00 mem[0xc15]=0x00 mem[0xc16]=0x00 mem[0xc17]=0x00 (**cverif-false-alarm**, eos-64bit-enum)
- `eos_compileActionUpdateAuth` at 0x807d458: argument 2 of call #1 to strlcpy: source gives 0x80ba000, binary gives 0x80b9fe9 for r0=0xc08 r1=0x80000006 mem[0xc10]=0x00 mem[0xc11]=0x00 mem[0xc12]=0x00 mem[0xc13]=0x00 mem[0xc14]=0x00 mem[0xc15]=0x00 mem[0xc16]=0x00 mem[0xc17]=0x00 (**cverif-false-alarm**, eos-64bit-enum)
- `eos_compileActionDeleteAuth` at 0x807d5d8: argument 2 of call #1 to strlcpy: source gives 0x80ba000, binary gives 0x80b9fe9 for r0=0xc08 r1=0x80000006 mem[0xc10]=0x00 mem[0xc11]=0x00 mem[0xc12]=0x00 mem[0xc13]=0x00 mem[0xc14]=0x00 mem[0xc15]=0x00 mem[0xc16]=0x00 mem[0xc17]=0x00 (**cverif-false-alarm**, eos-64bit-enum)
- `eos_compileActionLinkAuth` at 0x807d6f0: argument 2 of call #1 to strlcpy: source gives 0x80ba000, binary gives 0x80b9fe9 for r0=0xc08 r1=0x80000006 mem[0xc10]=0x00 mem[0xc11]=0x00 mem[0xc12]=0x00 mem[0xc13]=0x00 mem[0xc14]=0x00 mem[0xc15]=0x00 mem[0xc16]=0x00 mem[0xc17]=0x00 (**cverif-false-alarm**, eos-64bit-enum)
- `eos_compileActionUnlinkAuth` at 0x807d858: argument 2 of call #1 to strlcpy: source gives 0x80ba000, binary gives 0x80b9fe9 for r0=0xc08 r1=0x80000006 mem[0xc10]=0x00 mem[0xc11]=0x00 mem[0xc12]=0x00 mem[0xc13]=0x00 mem[0xc14]=0x00 mem[0xc15]=0x00 mem[0xc16]=0x00 mem[0xc17]=0x00 (**cverif-false-alarm**, eos-64bit-enum)
- `eos_compileActionNewAccount` at 0x807d998: argument 2 of call #1 to strlcpy: source gives 0x80ba000, binary gives 0x80b9fe9 for r0=0xc08 r1=0x80000006 mem[0xc10]=0x00 mem[0xc11]=0x00 mem[0xc12]=0x00 mem[0xc13]=0x00 mem[0xc14]=0x00 mem[0xc15]=0x00 mem[0xc16]=0x00 mem[0xc17]=0x00 (**cverif-false-alarm**, eos-64bit-enum)
- `eos_compileActionTransfer` at 0x807db2c: argument 2 of call #1 to strlcpy: source gives 0x80ba000, binary gives 0x80b9fe9 for r0=0xc08 r1=0x80000006 mem[0xc10]=0x00 mem[0xc11]=0xa6 mem[0xc12]=0x82 mem[0xc13]=0x34 mem[0xc14]=0x00 mem[0xc15]=0x00 mem[0xc16]=0x00 mem[0xc17]=0x00 (**cverif-false-alarm**, eos-64bit-enum)
- `zx_isZxApproveLiquid` at 0x807fbac: argument 2 of call #1 to memcmp: source gives 0x80baf42, binary gives 0x80bb06c for r0=0x114 ret0:memcmp=0x2 mem[0x1e2]=0x44 mem[0x1e3]=0x00 mem[0x612]=0x01 mem[0x614]=0x01 mem[0x615]=0x00 mem[0x616]=0x00 mem[0x617]=0x00 mem[0x20009d60]=0x00 (**cverif-false-alarm**, literal-copy)
- `zxswap_resolveBothTokens` at 0x8080428: binary calls memcmp, which the source does not call at this point (**cverif-false-alarm**, impossible-pointers)
- `append_type_string` at 0x8081030: binary returns without calling strlen (**cverif-false-alarm**, string-builtins)
- `marshallDsVals` at 0x8081664: binary calls strcmp where the source is calling strncmp (**cverif-false-alarm**, string-builtins)
- `parseVals` at 0x8081840: binary calls strcmp where the source is calling strncmp (**cverif-false-alarm**, string-builtins)
- `memcheck` at 0x8084b90: return value: source gives 0xd, binary gives 0x1 for r0=0xc3f7af3f (**unspecified-behaviour**, memcheck-local-address)
- `tiny_msg_poll_and_buffer` at 0x8084f70: return value: source gives 0x0, binary gives 0x7fff for r1=0x2000631c mem[0x2000635a]=0xff mem[0x2000635b]=0x7f (**cverif-false-alarm**, static-not-escaped)
- `webusb_control_vendor_request` at 0x8086bc0: argument 2 of call #2 to memcpy: source gives 0x0, binary gives 0x11000101 for r0=0x744afb7c r1=0x10080228 r2=0x1008032c r3=0xe0000006 ret0:strlen=0x4 ret1:memcpy=0x1000003 stk0=0xf7f2948f mem[0x1000000]=0x06 mem[0x10080229]=0x01 mem[0x1008022a]=0x01 mem[0x1008022b]=0x00 mem[0x1008022c]=0x02 mem[0x1008022d]=0x00 mem[0x1008032c]=0x00 mem[0x1008032d]=0x00 (**cverif-false-alarm**, string-builtins)
- `base32_8to5_raw` at 0x808a654: memory at return: 1-byte value stored at (r2 + 4): source gives 0x20, binary gives 0x0 for r0=0x4007ffff r2=0x40080004 mem[0x4007ffff]=0x08 mem[0x40080000]=0x24 mem[0x40080001]=0x68 mem[0x40080002]=0x10 (**cverif-false-alarm**, static-specialised)
- `base32_8to5` at 0x808a6f8: return value: source gives 0x0, binary gives 0x1 for r0=0x80180000 r2=0x80080006 r3=0x0 (**cverif-false-alarm**, static-specialised)
- `ed25519_sign` at 0x808bb68: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 705)[31:4])): source gives 0x1, binary gives 0x0 for r0=0xc000429f r2=0x88247fff r3=0xc027efe8 stk0=0x7fefffff mem[0x800ffd30]=0x01 mem[0x800ffd31]=0x00 mem[0x800ffd32]=0x00 mem[0x800ffd33]=0x00 (**cverif-false-alarm**, realigned-local)
- `ed25519_sign_blake2b` at 0x809b2b4: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 737)[31:4])): source gives 0x4, binary gives 0x0 for r0=0x4f23b95f r2=0x587fe893 r3=0x608301c2 ret3:blake2b_init_param=0x40000000 stk0=0x3560141 mem[0x800002a0]=0x04 mem[0x800002a1]=0x00 mem[0x800002a2]=0x00 mem[0x800002a3]=0x00 (**cverif-false-alarm**, realigned-local)
- `ed25519_sign_keccak` at 0x809b4f4: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 897)[31:4])): source gives 0x1, binary gives 0x0 for r0=0x7c848000 r2=0xbfc00284 r3=0x38002016 stk0=0x7fa001ff mem[0x7ffffe80]=0x01 mem[0x7ffffe81]=0x00 mem[0x7ffffe82]=0x00 mem[0x7ffffe83]=0x00 (**cverif-false-alarm**, realigned-local)
- `ed25519_sign_sha3` at 0x809b730: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 897)[31:4])): source gives 0x1, binary gives 0x0 for r0=0x7c848000 r2=0xbfc00284 r3=0x38002016 stk0=0x7fa001ff mem[0x7ffffe80]=0x01 mem[0x7ffffe81]=0x00 mem[0x7ffffe82]=0x00 mem[0x7ffffe83]=0x00 (**cverif-false-alarm**, realigned-local)
- `usb_standard_get_descriptor` at 0x80a0132: argument 2 of call #1 to memcpy: source gives 0x74142f19, binary gives 0x8ffff0e6 for r0=0x2ffffffc r1=0xafffe009 r2=0x30000000 r3=0x8fffe10a ret0:memcpy=0x74142f19 mem[0x30000000]=0xe6 mem[0x30000001]=0xf0 mem[0x30000002]=0xff mem[0x30000003]=0x8f mem[0x3000000c]=0x19 mem[0x3000000d]=0x2f mem[0x3000000e]=0x14 mem[0x3000000f]=0x74 (**unspecified-behaviour**, usb-buf-alias)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct` (0 marks placed; 21 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 10 bounded, 1 inconclusive, 16 proved, 33 violation.

- `sha512_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha512_Update`: the condition of the branch `beq 0x808a388` depends on secrets (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Final`: the address of a 1-byte store depends on secrets (**cverif-false-alarm**, ct-coarse-memory)
- `hmac_sha512_Final`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha512`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `memzero`: argument 1 of the call to explicit_bzero depends on secrets (**cverif-false-alarm**, ct-explicit-bzero)
- `bn_cnegate`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `bn_mult_k`: not constant time (**timing-leak**, ct-umull)
- `bn_mod`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `bn_multiply`: not constant time (**timing-leak**, ct-table-index)
- `bn_fast_mod`: `umull r5, r8, r7, r5` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `bn_addmod`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `point_add`: the condition of the branch `cbnz r0, 0x8098702` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey/7.14.2/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:48) (**cverif-false-alarm**, ct-coarse-memory)
- `point_double`: the condition of the branch `cbnz r0, 0x80984ba` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey/7.14.2/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:94) (**cverif-false-alarm**, ct-coarse-memory)
- `point_multiply`: the condition of the branch `bne 0x8098e10` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey/7.14.2/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:442) (**declassified-by-design**, ct-key-validity)
- `point_is_infinity`: the condition of the branch `cbz r0, 0x8098452` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey/7.14.2/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:144) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_equal`: the condition of the branch `cbz r0, 0x8098640` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey/7.14.2/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:149) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_negative_of`: the condition of the branch `cbnz r0, 0x8098686` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey/7.14.2/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:156) (**cverif-false-alarm**, ct-coarse-memory)
- `scalar_multiply`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdsa_get_public_key33`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ecdsa_get_public_key65`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `bn_multiply_long`: the address of a 4-byte load depends on secrets (**timing-leak**, ct-table-index)
- `bn_multiply_reduce_step`: `umull r3, r10, r4, r3` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `bn_multiply_reduce`: not constant time (**timing-leak**, ct-umull)
- `aes_encrypt`: the condition of the branch `beq 0x809b86c` depends on secrets (**spec-too-broad**, ct-aes-cbc-status)
- `aes_decrypt`: the condition of the branch `beq 0x809c5a0` depends on secrets (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_encrypt`: the condition of the branch `bne 0x809ad94` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey/7.14.2/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/aes/aes_modes.c:330) (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_decrypt`: the condition of the branch `bne 0x809af10` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey/7.14.2/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/aes/aes_modes.c:424) (**spec-too-broad**, ct-aes-cbc-status)
- `generate_k_random`: the call to random32 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and random32 is not checked as constant time for that (**declassified-by-design**, ct-random-z)
- `curve_to_jacobian`: not constant time (**declassified-by-design**, ct-random-z)
- `jacobian_to_curve`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `point_jacobian_add`: the condition of the branch `beq 0x8098a1a` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keepkey/keepkey/7.14.2/build/bundle/root/root/keepkey-firmware/deps/crypto/trezor-firmware/crypto/ecdsa.c:266) (**cverif-false-alarm**, ct-coarse-memory)
- `point_jacobian_double`: not constant time (**timing-leak**, ct-umull)
- mark dropped: `hmac_drbg_init`: cverif: --constant-time: no function hmac_drbg_init in the sources (a mark of the symbol table)
- mark dropped: `hmac_drbg_generate`: cverif: --constant-time: no function hmac_drbg_generate in the sources (a mark of the symbol table)
- mark dropped: `init_rfc6979`: cverif: --constant-time: no function init_rfc6979 in the sources (a mark of the symbol table)
- mark dropped: `generate_k_rfc6979`: cverif: --constant-time: no function generate_k_rfc6979 in the sources (a mark of the symbol table)
- mark dropped: `ed25519_publickey_keccak`: cverif: --constant-time: no function ed25519_publickey_keccak in the sources (a mark of the symbol table)
- mark dropped: `ed25519_sign_keccak`: cverif: --constant-time: no function ed25519_sign_keccak in the sources (a mark of the symbol table)
- mark dropped: `hmac_sha256_Init`: cverif: --constant-time: no function hmac_sha256_Init in the sources (a mark of the symbol table)
- mark dropped: `hmac_sha256`: cverif: --constant-time: no function hmac_sha256 in the sources (a mark of the symbol table)
- mark dropped: `hmac_sha512_Init`: cverif: --constant-time: no function hmac_sha512_Init in the sources (a mark of the symbol table)
- mark dropped: `hmac_sha512`: cverif: --constant-time: no function hmac_sha512 in the sources (a mark of the symbol table)
- mark dropped: `aes_encrypt_key256`: cverif: --constant-time: no function aes_encrypt_key256 in the sources (a mark of the symbol table)
- mark dropped: `aes_decrypt_key256`: cverif: --constant-time: no function aes_decrypt_key256 in the sources (a mark of the symbol table)
- mark dropped: `aes_cbc_encrypt`: cverif: --constant-time: no function aes_cbc_encrypt in the sources (a mark of the symbol table)
- mark dropped: `aes_cbc_decrypt`: cverif: --constant-time: no function aes_cbc_decrypt in the sources (a mark of the symbol table)
- mark dropped: `aes_encrypt`: cverif: --constant-time: no function aes_encrypt in the sources (a mark of the symbol table)
- mark dropped: `aes_decrypt`: cverif: --constant-time: no function aes_decrypt in the sources (a mark of the symbol table)
- mark dropped: `sha256_Transform`: cverif: --constant-time: no function sha256_Transform in the sources (a mark of the symbol table)
- mark dropped: `sha512_Transform`: cverif: --constant-time: no function sha512_Transform in the sources (a mark of the symbol table)
- mark dropped: `ed25519_publickey`: cverif: --constant-time: no function ed25519_publickey in the sources (a mark of the symbol table)
- mark dropped: `ed25519_sign`: cverif: --constant-time: no function ed25519_sign in the sources (a mark of the symbol table)
- mark dropped: `curve25519_scalarmult_basepoint`: cverif: --constant-time: no function curve25519_scalarmult_basepoint in the sources (a mark of the symbol table)
- mark dropped: `memzero`: cverif: --constant-time: no function memzero in the sources (a mark of the symbol table)
- mark dropped: `point_multiply`: cverif: --constant-time: no function point_multiply in the sources (a mark of the symbol table)
- mark dropped: `scalar_multiply`: cverif: --constant-time: no function scalar_multiply in the sources (a mark of the symbol table)
- mark dropped: `ecdsa_sign_digest`: cverif: --constant-time: no function ecdsa_sign_digest in the sources (a mark of the symbol table)
- mark dropped: `ecdsa_get_public_key33`: cverif: --constant-time: no function ecdsa_get_public_key33 in the sources (a mark of the symbol table)
- mark dropped: `ecdsa_get_public_key65`: cverif: --constant-time: no function ecdsa_get_public_key65 in the sources (a mark of the symbol table)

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
