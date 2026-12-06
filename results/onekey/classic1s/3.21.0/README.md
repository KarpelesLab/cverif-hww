# onekey/classic1s 3.21.0

Verified on 2026-12-06 with cverif 0.1.5.

## Result

| | |
|---|---|
| functions | 1814 proved, 481 bounded, 39 mismatch, 14 inconclusive, 16 unsupported |
| code bytes proved | 1264226 of 1554046 (81.4%) |
| source statements and branches proved | 29913 of 57610 (51.9%) |
| initialised data | 1751 objects compared, 12 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 38 cverif-false-alarm, 1 unspecified-behaviour.

- `secp256k1_gej_double_var` at 0x80158a6: memory at call #1 to secp256k1_fe_mul_inner: 4-byte value stored at r2: source gives 0x100, binary gives 0x0 for r0=0x7fffff40 r1=0x7fffff40 r2=0x7fffffb8 mem[0x7fffff68]=0xa2 mem[0x7fffff69]=0xc4 mem[0x7fffff6a]=0xf0 mem[0x7fffff6b]=0xf7 mem[0x7fffff6c]=0xbe mem[0x7fffff6d]=0xff mem[0x7fffff6e]=0x00 mem[0x7fffff6f]=0x00 (**cverif-false-alarm**, impossible-placement)
- `hard_fault_handler_impl` at 0x80183f0: binary executes `mrs msp` where the source is calling layoutDialogCenterAdapterEx (**cverif-false-alarm**, same-name-static)
- `mem_manage_handler_impl` at 0x8018410: binary executes `mrs msp` where the source is calling layoutDialogCenterAdapterEx (**cverif-false-alarm**, same-name-static)
- `font_init` at 0x80191ac: local font_init.end_flag#0@1 (offset 0) at call #2 to memcmp: source gives 0x0, binary gives 0x55444e45 for ret0:memcmp=0x0 ret1:memcmp=0x0 mem[0x20001768]=0x00 mem[0x200022f2]=0x77 mem[0x200022f3]=0xdb mem[0x200022f4]=0xea mem[0x200022f5]=0x77 mem[0x20002a6c]=0x00 mem[0x20002a7c]=0x00 mem[0x20003708]=0x00 (**cverif-false-alarm**, library-calls)
- `msg_read_common` at 0x801b8b0: memory at return: 1-byte value stored at (mem0.32[0x20002a74] + 268443678): source gives 0x3e, binary gives 0x95 for r1=0x4b r2=0x40 mem[0x4b]=0x3f mem[0x8a]=0xff mem[0x20001768]=0x00 mem[0x20002a6c]=0x01 mem[0x20002a74]=0x56 mem[0x20002a75]=0x0a mem[0x20002a76]=0x00 mem[0x20002a77]=0x10 (**cverif-false-alarm**, impossible-placement)
- `layoutVerifyAddress` at 0x802b6b0: argument 2 of call #2 to strncmp: source gives 0x0, binary gives 0x10101810 for r0=0x80000000 r1=0x80400006 ret0:strlen=0x2e ret1:strncmp=0x0 ret2:strlen=0x29 ret3:split_message=0x818d398 mem[0x843b1]=0x00 mem[0x818d3a4]=0xb1 mem[0x818d3a5]=0x43 mem[0x818d3a6]=0x08 mem[0x818d3a7]=0x00 mem[0x20001768]=0x00 mem[0x20002a6c]=0x01 mem[0x20002a7c]=0x01 (**cverif-false-alarm**, library-calls)
- `layoutConfirmModifyOutput` at 0x802b858: argument 2 of call #2 to strncmp: source gives 0x0, binary gives 0x9090001 for r0=0x50215590 r2=0xd0375598 r3=0x8010002e ret0:strlen=0x0 ret1:strncmp=0x1 ret2:strlen=0x25 ret3:split_message=0x8 stk0=0x0 mem[0x4]=0x00 mem[0x14]=0x04 mem[0x15]=0x00 mem[0x16]=0x00 mem[0x17]=0x00 mem[0x20001768]=0x00 mem[0x20002a6c]=0x01 mem[0x20002a7c]=0x01 (**cverif-false-alarm**, library-calls)
- `se_random_encrypted` at 0x803a528: binary calls memset where the source is calling explicit_bzero (**cverif-false-alarm**, zero-init-memset)
- `babylon_derive_context_hash` at 0x803aa3c: local babylon_derive_context_hash.response#7@1 (offset 0) at call #4 to memcpy: source gives 0x8c8802f1, binary gives 0x8c880200 for r0=0xa000b3a1 r1=0x8000b3b8 r2=0x22 ret2:memcpy=0x2000b34e ret3:memcpy=0x2000b394 ret4:se_transmit_mac=0x2aaaaaaa stk0=0xa544b3b8 stk4=0x3b9 stk8=0x6a8ee560 mem[0x20001768]=0x00 mem[0x20002a6c]=0x00 mem[0x20002a7c]=0x00 mem[0x20003708]=0x00 mem[0x20003709]=0x00 mem[0x2000370a]=0x00 mem[0x2000370b]=0x00 mem[0x20003734]=0x47 (**cverif-false-alarm**, impossible-placement)
- `se_get_sn` at 0x803abb0: memory at return: 1-byte value stored at (zext32((esc2:&se_get_sn.sn_len#2@1+1 :: esc2:&se_get_sn.sn_len#2@1+0)) + 536916760): source gives 0x0, binary gives 0x10 for r0=0x3000b33c ret1:thd89_transmit=0x80000000 ret2:memchr=0x0 mem[0x20001768]=0x00 mem[0x20002a6c]=0x00 mem[0x20002a7c]=0x00 mem[0x20003708]=0x00 mem[0x20003709]=0x00 mem[0x2000370a]=0x00 mem[0x2000370b]=0x00 mem[0x20003734]=0x57 (**cverif-false-alarm**, library-calls)
- `se_get_version_checked` at 0x803ac1c: memory at return: 1-byte value stored at (zext32((esc2:&se_get_version_checked.ver_len#2@1+1 :: esc2:&se_get_version_checked.ver_len#2@1+0)) + 536916752): source gives 0x0, binary gives 0x10 for r0=0x80000000 ret1:thd89_transmit_raw=0x80000000 ret2:memchr=0x0 mem[0x20001768]=0x00 mem[0x20002a6c]=0x00 mem[0x20002a7c]=0x00 mem[0x20003708]=0x00 mem[0x20003709]=0x00 mem[0x2000370a]=0x00 mem[0x2000370b]=0x00 mem[0x20003734]=0xff (**cverif-false-alarm**, library-calls)
- `se_read_certificate` at 0x803ae0c: binary calls memset, which the source does not call at this point (**cverif-false-alarm**, zero-init-memset)
- `se_verifyPin` at 0x803afb8: local se_verifyPin.pin_buf#2@1 (offset 0) at call #3 to explicit_bzero: source gives 0x30, binary gives 0x4000030 for r0=0x4baccf60 ret0:strnlen=0x2 ret1:memcpy=0x36036fc5 mem[0x20001768]=0x00 mem[0x20002a6c]=0x00 mem[0x20002a7c]=0x00 mem[0x20003708]=0x00 mem[0x20003709]=0x00 mem[0x2000370a]=0x00 mem[0x2000370b]=0x00 mem[0x20003734]=0x57 (**cverif-false-alarm**, library-calls)
- `se_get_public_region` at 0x803b51c: binary calls memset where the source is calling explicit_bzero (**cverif-false-alarm**, zero-init-memset)
- `se_get_private_region` at 0x803b610: binary calls memset where the source is calling explicit_bzero (**cverif-false-alarm**, zero-init-memset)
- `se_aes256_encrypt` at 0x803bd54: binary calls memset where the source is calling explicit_bzero (**cverif-false-alarm**, zero-init-memset)
- `se_aes256_decrypt` at 0x803bea0: binary calls memset where the source is calling explicit_bzero (**cverif-false-alarm**, zero-init-memset)
- `u2fhid_read` at 0x8040fe8: memory at return: 4-byte value stored at mem0.32[(mem0.32[0x20015a58] + 7612)]: source gives 0x3b00, binary gives 0x0 for r1=0x2001fc65 mem[0x20001768]=0x00 mem[0x20002a6c]=0x00 mem[0x20002a7c]=0x00 mem[0x20003708]=0x00 mem[0x20003709]=0x00 mem[0x2000370a]=0x00 mem[0x2000370b]=0x00 mem[0x20003734]=0x3c (**cverif-false-alarm**, impossible-placement)
- `get_account_name` at 0x8041e78: binary returns without calling strlen (**cverif-false-alarm**, library-calls)
- `decode_definition` at 0x8045acc: memory at call #2 to explicit_bzero: 2-byte value stored at 0x20019c5c: source gives 0x5c52, binary gives 0x6c52 for r1=0x20019c4a r3=0xa00d9c66 mem[0x20001768]=0x00 mem[0x20002a6c]=0x00 mem[0x20002a7c]=0x00 mem[0x20003708]=0x00 mem[0x20003709]=0x00 mem[0x2000370a]=0x00 mem[0x2000370b]=0x00 mem[0x20003734]=0xff (**cverif-false-alarm**, impossible-placement)
- `is_ethereum_slip44` at 0x8045ed4: return value: source gives 0x0, binary gives 0x1 for r0=0x313 mem[0x20001768]=0x00 mem[0x20002a6c]=0x00 mem[0x20002a7c]=0x00 mem[0x20003708]=0x00 mem[0x20003709]=0x00 mem[0x2000370a]=0x00 mem[0x2000370b]=0x00 mem[0x20003734]=0xff (**cverif-false-alarm**, same-name-static)
- `ethereum_slip44_by_chain_id` at 0x80460b4: return value: source gives 0xffffffff, binary gives 0x313 for r0=0x313 r1=0x0 mem[0x20001768]=0x00 mem[0x20002a6c]=0x00 mem[0x20002a7c]=0x00 mem[0x20003708]=0x00 mem[0x20003709]=0x00 mem[0x2000370a]=0x00 mem[0x2000370b]=0x00 mem[0x20003734]=0xff (**cverif-false-alarm**, same-name-static)
- `is_revoke_delegator` at 0x8050314: argument 2 of call #1 to memcmp: source gives 0x809cb6c, binary gives 0x8162a2e for r0=0x80000006 mem[0x20001768]=0x00 mem[0x20002a6c]=0x00 mem[0x20002a7c]=0x00 mem[0x20003708]=0x00 mem[0x20003709]=0x00 mem[0x2000370a]=0x00 mem[0x2000370b]=0x00 mem[0x20003734]=0x57 (**cverif-false-alarm**, literal-copy)
- `nem_mosaicCompare` at 0x80533dc: binary calls strlen where the source is calling strncmp (**cverif-false-alarm**, library-calls)
- `starcoin_verify_message` at 0x805511c: binary calls memset where the source is calling strlen (**cverif-false-alarm**, zero-init-memset)
- `is_sorted` at 0x805f97c: argument 2 of call #2 to strncpy: source gives 0xffffff81, binary gives 0x630dc1 for r2=0x80004 ret0:strncpy=0x27fdd8 ret1:strncpy=0x27fed8 ret2:strcmp=0x922217e7 mem[0x8030c]=0x00 mem[0x8030c]=0x40 mem[0x8030d]=0x00 mem[0x8030d]=0x0e mem[0x8030e]=0x00 mem[0x8030e]=0x63 mem[0x8030f]=0x00 mem[0x8030f]=0x00 (**cverif-false-alarm**, library-calls)
- `ada_sign_messages` at 0x8065d08: binary calls memset where the source is calling explicit_bzero (**cverif-false-alarm**, zero-init-memset)
- `alephium_complete_transaction` at 0x8068bf4: binary calls strcpy where the source is calling sniprintf (**cverif-false-alarm**, library-calls)
- `alephium_sign_tx` at 0x8068ef4: argument 1 of call #2 to memcpy: source gives 0x2001b010, binary gives 0x2001b030 for r0=0x2000bf7f r1=0xe0009978 ret1:memcpy=0x2001b010 ret2:memcpy=0x10009fe0 mem[0x20001768]=0x00 mem[0x20002a6c]=0x00 mem[0x20002a7c]=0x00 mem[0x20003708]=0x00 mem[0x20003709]=0x00 mem[0x2000370a]=0x00 mem[0x2000370b]=0x00 mem[0x20003734]=0xff (**cverif-false-alarm**, alephium-call-numbering)
- `nostr_sign_event` at 0x806a114: binary calls memset where the source is calling is_printable (**cverif-false-alarm**, zero-init-memset)
- `nostr_decrypt_message` at 0x806a514: binary calls memset where the source is calling hex2data (**cverif-false-alarm**, zero-init-memset)
- `bitstring_write_bit` at 0x806bfa0: memory at return: 1-byte value stored at (r0 + zext32(mem0.16[(r0 + 128)][15:3])): source gives 0x81, binary gives 0x1 for r0=0x8000000e mem[0x20001768]=0x00 mem[0x20002a6c]=0x00 mem[0x20002a7c]=0x00 mem[0x20003708]=0x00 mem[0x20003709]=0x00 mem[0x2000370a]=0x00 mem[0x2000370b]=0x00 mem[0x20003734]=0xc0 (**unspecified-behaviour**, ton-bitstring-index)
- `ton_create_transfer_body` at 0x806c778: binary returns without calling strlen (**cverif-false-alarm**, library-calls)
- `neo_sign_tx` at 0x806ddc4: binary calls memset where the source is calling init_buffer_reader (**cverif-false-alarm**, zero-init-memset)
- `ecdsa_sig_from_der` at 0x8070ba4: argument 1 of call #2 to memcpy: source gives 0xfe040040, binary gives 0xfe040035 for r0=0x575d0010 r1=0x45 r2=0xfe040015 ret1:memcpy=0xfe040040 mem[0x20001768]=0x00 mem[0x20002a6c]=0x00 mem[0x20002a7c]=0x00 mem[0x20003708]=0x00 mem[0x20003709]=0x00 mem[0x2000370a]=0x00 mem[0x2000370b]=0x00 mem[0x20003734]=0x80 (**cverif-false-alarm**, zero-length-memcpy)
- `curve25519_scalarmult_basepoint` at 0x807434c: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 265)[31:4]) + 208): source gives 0x20001, binary gives 0x0 for r0=0x80634ab9 r1=0xa4016090 mem[0x20001768]=0x00 mem[0x20002a6c]=0x00 mem[0x20002a7c]=0x02 mem[0x20003708]=0x00 mem[0x20003709]=0x00 mem[0x2000370a]=0x00 mem[0x2000370b]=0x00 mem[0x20003734]=0x82 (**cverif-false-alarm**, realigned-local)
- `ed25519_scalarmult_keccak` at 0x80744d0: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 345)[31:4]) + 160): source gives 0x1000000, binary gives 0x0 for r0=0x8000008e r1=0x80000086 r2=0x80000086 ret5:ge25519_unpack_negative_vartime=0x0 mem[0x20001768]=0x00 mem[0x20002a6c]=0x00 mem[0x20002a7c]=0x00 mem[0x20003708]=0x00 mem[0x20003709]=0x00 mem[0x2000370a]=0x00 mem[0x2000370b]=0x00 mem[0x20003734]=0xab (**cverif-false-alarm**, realigned-local)
- `base32_8to5` at 0x80753c0: return value: source gives 0x0, binary gives 0x1 for r0=0x8000000e r2=0x80000006 r3=0x0 mem[0x20001768]=0x00 mem[0x20002a6c]=0x00 mem[0x20002a7c]=0x00 mem[0x20003708]=0x00 mem[0x20003709]=0x00 mem[0x2000370a]=0x00 mem[0x2000370b]=0x00 mem[0x20003734]=0x7f (**cverif-false-alarm**, static-specialised)
- `webusb_control_vendor_request` at 0x808d2b8: argument 2 of call #2 to memcpy: source gives 0x0, binary gives 0x8d423838 for r0=0x108525fe r1=0x1e77cb2e r2=0x3e77cb30 r3=0x380a0b7e ret0:strlen=0x6fe5 ret1:memcpy=0x3838383b stk0=0x5fdff3bf mem[0x1e77cb2f]=0x01 mem[0x1e77cb30]=0x01 mem[0x1e77cb31]=0x00 mem[0x1e77cb32]=0x02 mem[0x1e77cb33]=0x00 mem[0x2001b964]=0x01 mem[0x2001c568]=0x18 mem[0x2001c569]=0x61 (**cverif-false-alarm**, library-calls)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/onekey-legacy.ct` (41 marks placed; 27 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 32 bounded, 2 inconclusive, 51 proved, 98 violation.

- `memzero`: argument 1 of the call to explicit_bzero depends on secrets (../vendor/trezor-crypto/memzero.c:55) (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Update`: the condition of the branch `beq 0x8077418` depends on secrets (../vendor/trezor-crypto/sha2.c:848) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Final`: the address of a 1-byte store depends on secrets (../vendor/trezor-crypto/sha2.c:904) (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha512_Update`: the condition of the branch `beq 0x8077b4a` depends on secrets (../vendor/trezor-crypto/sha2.c:1153) (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Final`: the address of a 1-byte store depends on secrets (../vendor/trezor-crypto/sha2.c:1207) (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Raw`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_context_writable_randomize`: argument 1 of the call to secp256k1_context_randomize depends on secrets (../vendor/trezor-crypto/zkp_context.c:41) (**cverif-false-alarm**, ct-coarse-memory)
- `bn_cnegate`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `bn_mult_k`: not constant time (**cverif-false-alarm**, ct-umull-m4)
- `bn_mod`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `bn_multiply`: not constant time (**timing-leak**, ct-table-index)
- `bn_fast_mod`: `umull r5, r8, r7, r5` gets an operand that depends on secrets; on the Cortex-M4 or M7 (the binary records only ARMv7E-M; --cpu says which) it takes a number of cycles that nothing documents as fixed (../vendor/trezor-crypto/bignum.c:759) (**cverif-false-alarm**, ct-umull-m4)
- `bn_power_mod`: the condition of the branch `bpl 0x806f040` depends on secrets (../vendor/trezor-crypto/bignum.c:826) (**cverif-false-alarm**, ct-coarse-memory)
- `bn_sqrt`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `bn_addmod`: not constant time (**cverif-false-alarm**, ct-umull-m4)
- `sha3_512_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha3_Update`: the condition of the branch `blt 0x80783a0` depends on secrets (../vendor/trezor-crypto/sha3.c:291) (**cverif-false-alarm**, ct-coarse-memory)
- `keccak_Final`: the condition of the branch `blt 0x8078446` depends on secrets (../vendor/trezor-crypto/sha3.c:365) (**cverif-false-alarm**, ct-coarse-memory)
- `keccak_512`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `point_add`: the condition of the branch `cbnz r0, 0x806fa26` depends on secrets (../vendor/trezor-crypto/ecdsa.c:48) (**cverif-false-alarm**, ct-coarse-memory)
- `point_double`: the condition of the branch `cbnz r0, 0x806f82c` depends on secrets (../vendor/trezor-crypto/ecdsa.c:94) (**cverif-false-alarm**, ct-coarse-memory)
- `point_multiply`: the condition of the branch `cbz r0, 0x8070040` depends on secrets (../vendor/trezor-crypto/ecdsa.c:413) (**declassified-by-design**, ct-key-validity)
- `point_is_infinity`: the condition of the branch `cbz r0, 0x806f7e8` depends on secrets (../vendor/trezor-crypto/ecdsa.c:144) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_equal`: the condition of the branch `cbz r0, 0x806f992` depends on secrets (../vendor/trezor-crypto/ecdsa.c:149) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_negative_of`: the condition of the branch `cbnz r0, 0x806f9a4` depends on secrets (../vendor/trezor-crypto/ecdsa.c:156) (**cverif-false-alarm**, ct-coarse-memory)
- `scalar_multiply`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdh_multiply`: the condition of the branch `beq 0x8070804` depends on secrets (../vendor/trezor-crypto/ecdsa.c:638) (**declassified-by-design**, ct-key-validity)
- `uncompress_coords`: the condition of the branch `bpl 0x8070640` depends on secrets (../vendor/trezor-crypto/ecdsa.c:941) (**cverif-false-alarm**, ct-coarse-memory)
- `ecdsa_sign_digest`: the condition of the branch `bne 0x8070342` depends on secrets (../vendor/trezor-crypto/ecdsa.c:694) (**declassified-by-design**, ct-key-validity)
- `ecdsa_get_public_key33`: the condition of the branch `cbz r0, 0x8070386` depends on secrets (../vendor/trezor-crypto/ecdsa.c:791) (**declassified-by-design**, ct-key-validity)
- `ecdsa_get_public_key65`: the condition of the branch `cbz r0, 0x8070416` depends on secrets (../vendor/trezor-crypto/ecdsa.c:816) (**declassified-by-design**, ct-key-validity)
- `ecdsa_read_pubkey`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `ecdsa_validate_pubkey`: the condition of the branch `cbz r0, 0x807066e` depends on secrets (../vendor/trezor-crypto/ecdsa.c:974) (**cverif-false-alarm**, ct-coarse-memory)
- `ed25519_publickey`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ed25519_cosi_sign`: the condition of the branch `cbz r0, 0x8074140` depends on secrets (../vendor/trezor-crypto/ed25519-donna/ed25519.c:80) (**declassified-by-design**, ct-key-validity)
- `zkp_ecdsa_sign_digest`: the condition of the branch `cbz r0, 0x801764e` depends on secrets (../vendor/trezor-crypto/zkp_ecdsa.c:178) (**declassified-by-design**, ct-key-validity)
- `se_transmit_mac_with_status`: not constant time (**declassified-by-design**, ct-se-wire)
- `se_clear_runtime_state`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `se_setPin`: argument 1 of the call to strnlen points to secret memory, and strnlen is not known to be constant time (se_chip.c:150) (**declassified-by-design**, ct-se-wire)
- `se_changePin`: argument 1 of the call to strnlen points to secret memory, and strnlen is not known to be constant time (se_chip.c:150) (**declassified-by-design**, ct-se-wire)
- `session_clear`: the call to delay_ms may read secrets from memory (stored there by this function, or by a call it gave secrets to), and delay_ms is not checked as constant time for that (config.c:598) (**cverif-false-alarm**, ct-coarse-memory)
- `hmac_sha256_Update`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `hmac_sha256_Final`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha256`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `hmac_sha512_Final`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha512`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `aes_encrypt_key128`: the address of a 4-byte load depends on secrets (../vendor/trezor-crypto/aes/aeskey.c:91) (**timing-leak**, ct-table-index)
- `aes_encrypt`: the condition of the branch `beq 0x807edf6` depends on secrets (../vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-cbc-status)
- `aes_decrypt`: the condition of the branch `beq 0x807faf8` depends on secrets (../vendor/trezor-crypto/aes/aescrypt.c:239) (**spec-too-broad**, ct-aes-cbc-status)
- `aes_ecb_encrypt`: the condition of the branch `bne 0x8082144` depends on secrets (../vendor/trezor-crypto/aes/aes_modes.c:190) (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_encrypt`: the condition of the branch `bne 0x80821b2` depends on secrets (../vendor/trezor-crypto/aes/aes_modes.c:330) (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_decrypt`: the condition of the branch `bne 0x808230c` depends on secrets (../vendor/trezor-crypto/aes/aes_modes.c:424) (**spec-too-broad**, ct-aes-cbc-status)
- `thd89_v2_derive_session_keys`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `thd89_v2_calculate_confirmation`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `thd89_v2_calculate_request_mac`: the condition of the branch `cbnz r0, 0x803d6c8` depends on secrets (se_thd89_v2.c:97) (**spec-too-broad**, ct-aes-cbc-status)
- `thd89_v2_calculate_response_mac`: the condition of the branch `cbz r6, 0x803d7ac` depends on secrets (se_thd89_v2.c:144) (**declassified-by-design**, ct-se-wire)
- `thd89_v2_constant_time_equal`: the condition of the branch `cbnz r1, 0x803d8fa` depends on secrets (se_thd89_v2.c:234) (**cverif-false-alarm**, ct-coarse-memory)
- `thd89_v2_classify_response`: the condition of the branch `cbnz r0, 0x803d912` depends on secrets (se_thd89_v2.c:245) (**declassified-by-design**, ct-se-wire)
- `se_invalidate_secure_channel`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `se_secure_exchange_with_response`: the condition of the branch `beq 0x803a39a` depends on secrets (se_chip.c:304) (**declassified-by-design**, ct-se-wire)
- `se_secure_exchange`: not constant time (**declassified-by-design**, ct-se-wire)
- `session_generate_master_seed`: argument 1 of the call to strnlen points to secret memory, and strnlen is not known to be constant time (se_chip.c:150) (**declassified-by-design**, ct-se-wire)
- `derive_session_digest`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `cbc_mac_block`: the address of a 1-byte load depends on secrets (se_thd89_v2.c:75) (**cverif-false-alarm**, ct-coarse-memory)
- `bn_multiply_long`: the address of a 4-byte load depends on secrets (../vendor/trezor-crypto/bignum.c:538) (**timing-leak**, ct-table-index)
- `bn_multiply_reduce_step`: `umull r3, r10, r4, r3` gets an operand that depends on secrets; on the Cortex-M4 or M7 (the binary records only ARMv7E-M; --cpu says which) it takes a number of cycles that nothing documents as fixed (../vendor/trezor-crypto/bignum.c:617) (**cverif-false-alarm**, ct-umull-m4)
- `bn_multiply_reduce`: not constant time (**cverif-false-alarm**, ct-umull-m4)
- `hmac_drbg_init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_drbg_reseed`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_drbg_generate`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `init_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_k_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_k_random`: the call to random32 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and random32 is not checked as constant time for that (../vendor/trezor-crypto/ecdsa.c:177) (**declassified-by-design**, ct-random-z)
- `curve_to_jacobian`: not constant time (**declassified-by-design**, ct-random-z)
- `jacobian_to_curve`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `point_jacobian_add`: the condition of the branch `beq 0x806fcc4` depends on secrets (../vendor/trezor-crypto/ecdsa.c:266) (**cverif-false-alarm**, ct-coarse-memory)
- `point_jacobian_double`: not constant time (**cverif-false-alarm**, ct-umull-m4)
- `update_k`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `barrett_reduce256_modm`: `umull r3, r6, r3, r9` gets an operand that depends on secrets; on the Cortex-M4 or M7 (the binary records only ARMv7E-M; --cpu says which) it takes a number of cycles that nothing documents as fixed (../vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:76) (**cverif-false-alarm**, ct-umull-m4)
- `mul256_modm`: `umull r6, r7, r8, lr` gets an operand that depends on secrets; on the Cortex-M4 or M7 (the binary records only ARMv7E-M; --cpu says which) it takes a number of cycles that nothing documents as fixed (../vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:200) (**cverif-false-alarm**, ct-umull-m4)
- `expand256_modm`: the call to U8TO32_LE may read secrets from memory (stored there by this function, or by a call it gave secrets to), and U8TO32_LE is not checked as constant time for that (../vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:244) (**cverif-false-alarm**, ct-unmarked-helpers)
- `expand_raw256_modm`: argument 1 of the call to U8TO32_LE points to secret memory, and U8TO32_LE is not known to be constant time (../vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:293) (**cverif-false-alarm**, ct-unmarked-helpers)
- `contract256_modm`: argument 2 of the call to U32TO8_LE depends on secrets (../vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:326) (**cverif-false-alarm**, ct-unmarked-helpers)
- `ed25519_publickey_keccak`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha3_process_block`: the address of a 4-byte load depends on secrets (../vendor/trezor-crypto/sha3.c:231) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_ge_set_gej`: the call to secp256k1_fe_sqr_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_sqr_inner is not checked as constant time for that (/tmp/trezor-firmware/legacy/vendor/secp256k1-zkp/src/field_10x26_impl.h:1140) (**cverif-false-alarm**, ct-unmarked-helpers)
- `secp256k1_gej_add_ge`: the call to secp256k1_fe_sqr_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_sqr_inner is not checked as constant time for that (/tmp/trezor-firmware/legacy/vendor/secp256k1-zkp/src/field_10x26_impl.h:1140) (**cverif-false-alarm**, ct-unmarked-helpers)
- `secp256k1_ecmult_gen`: not constant time (**cverif-false-alarm**, ct-unmarked-helpers)
- `secp256k1_sha256_write`: the condition of the branch `bls 0x80131a0` depends on secrets (/tmp/trezor-firmware/legacy/vendor/secp256k1-zkp/src/hash_impl.h:130) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_sha256_finalize`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_hmac_sha256_finalize`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_rfc6979_hmac_sha256_initialize`: argument 1 (a pointer) of the call to memcpy depends on secrets (/tmp/trezor-firmware/legacy/vendor/secp256k1-zkp/src/hash_impl.h:133) (**cverif-false-alarm**, ct-coarse-memory)
- `nonce_function_rfc6979`: the condition of the branch `cbz r3, 0x8016966` depends on secrets (/tmp/trezor-firmware/legacy/vendor/secp256k1-zkp/src/hash_impl.h:248) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_ecdsa_sign_inner`: argument 3 of the call to <indirect call> points to secret memory, and <indirect call> is not known to be constant time (/tmp/trezor-firmware/legacy/vendor/secp256k1-zkp/src/secp256k1.c:524) (**cverif-false-alarm**, ct-unmarked-helpers)
- `secp256k1_ecdsa_sign_recoverable`: not constant time (**cverif-false-alarm**, ct-unmarked-helpers)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://github.com/OneKeyHQ/firmware-classic1s/releases/download/v3.21.0/classic1s.3.21.0-Stable-be08c78.signed.bin`, sha256 `91a6c206db5d8565557761027606f9bae7cb4a2451fe26014d4b640f9f8b1dbd` |
| header | the signed header's code hashes match the code |
| source | https://github.com/OneKeyHQ/firmware-classic1s.git, tag `v3.21.0`, commit `be08c78d2230f11028bca55ae65469e64ad45e4a` (the commit the vendor's release metadata names) |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `baf281ff823848b0c4eccf712bec62ecb98610ffbe0b66a8d07da551c5ef6d1e`) |
| bundle | 270 translation units linked into the firmware; relink with a map identical; 113 linked inputs without source (toolchain libraries) |
| toolchain | arm-none-eabi-gcc (Arm GNU Toolchain 12.2.Rel1 (Build arm-12.24)) 12.2.1 20221205 |
| extract | code at 0x8010400, 1558488 bytes; every published byte is in a section of the ELF verified |
| verify | cverif on the published bytes, 5 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).
