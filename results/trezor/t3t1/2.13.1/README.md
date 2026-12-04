# trezor/t3t1 2.13.1

Verified on 2026-12-05 with cverif 0.1.1.

## Result

| | |
|---|---|
| functions | 15 proved, 28 bounded, 124 mismatch, 5 inconclusive, 8 unsupported |
| code bytes proved | 7189 of 160588 (4.5%) |
| source statements and branches proved | 90 of 4399 (2.0%) |
| initialised data | 14 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm. Analysis: [findings.md](findings.md).

Verdicts: 124 cverif-false-alarm.

- `get_sector_and_offset` at 0xc06857c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `erase_sector` at 0xc0685f8: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `flash_area_get_size` at 0xc068644: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `flash_area_get_address` at 0xc06868c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `flash_area_write_burst` at 0xc0686f8: binary calls __stack_chk_fail where the source is calling flash_write_burst (**cverif-false-alarm**, stack-protector)
- `flash_area_write_block` at 0xc068750: binary calls __stack_chk_fail where the source is calling flash_write_block (**cverif-false-alarm**, stack-protector)
- `flash_area_write_data_padded` at 0xc0687b0: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `flash_area_erase_bulk` at 0xc0688b0: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `uzlib_get_byte` at 0xc06bccc: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `uzlib_uncompress_init` at 0xc06bf1c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `uzlib_uncompress` at 0xc06bf5c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `aes_mode_reset` at 0xc06c290: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `aes_ctr_crypt` at 0xc06c320: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `aes_ctr_cbuf_inc` at 0xc06c5e4: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `cbc_mac_update` at 0xc06c620: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `aes_ccm_init` at 0xc06c7dc: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset where the source is calling memcpy (**cverif-false-alarm**, thunk-compiler-builtins)
- `cbc_mac_final` at 0xc06c914: binary calls bzero where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-bzero)
- `aes_ccm_encrypt` at 0xc06c964: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `aes_ccm_decrypt` at 0xc06ca6c: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `bn_copy_lower` at 0xc06cf94: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_read_be` at 0xc06cfcc: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_write_be` at 0xc06d020: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_read_uint32` at 0xc06d078: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_zero` at 0xc06d0bc: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_one` at 0xc06d0f4: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_lshift` at 0xc06d2c0: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_rshift` at 0xc06d30c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_read_be_512` at 0xc06d358: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `bn_mult_half` at 0xc06d3fc: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_multiply_reduce_step` at 0xc06d4f4: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_reduce` at 0xc06d57c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_multiply` at 0xc06d5b8: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-compiler-builtins)
- `bn_fast_mod` at 0xc06d614: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_add` at 0xc06d860: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_addmod` at 0xc06d8a8: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_addi` at 0xc06d8f0: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_subtractmod` at 0xc06d98c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_subtract` at 0xc06d9e4: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_mod` at 0xc06da34: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset where the source is calling bn_cmov (**cverif-false-alarm**, thunk-compiler-builtins)
- `blake2s_init_param` at 0xc06ed14: binary calls bzero where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-bzero)
- `blake2s_Init` at 0xc06edbc: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `blake2s_InitKey` at 0xc06ee50: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `blake2s_Update` at 0xc06ef28: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memcpy where the source is calling memcpy (**cverif-false-alarm**, thunk-compiler-builtins)
- `blake2s_Final` at 0xc06ef58: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `blake2s` at 0xc06f018: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `buffer_reader_init` at 0xc06f084: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `buffer_writer_init` at 0xc06f0b4: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `buffer_peek` at 0xc06f120: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `buffer_get` at 0xc06f160: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `buffer_seek` at 0xc06f194: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `buffer_read_buffer` at 0xc06f1d0: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `buffer_lstrip` at 0xc06f220: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `buffer_put` at 0xc06f260: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `buffer_write_array` at 0xc06f2a4: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memcpy where the source is calling memcpy (**cverif-false-alarm**, thunk-compiler-builtins)
- `buffer_write_buffer` at 0xc06f2f0: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memcpy where the source is calling memcpy (**cverif-false-alarm**, thunk-compiler-builtins)
- `chacha20poly1305_encrypt` at 0xc06f364: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `chacha20poly1305_decrypt` at 0xc06f3a4: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `ECRYPT_keysetup` at 0xc06f3e8: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `ECRYPT_ivsetup` at 0xc06f458: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `ECRYPT_ctrsetup` at 0xc06f490: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `ECRYPT_encrypt_bytes` at 0xc06f4c0: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `ECRYPT_keystream_bytes` at 0xc06f9b8: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `poly1305_init` at 0xc06fc04: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `poly1305_finish` at 0xc06fcbc: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `poly1305_update` at 0xc06fe5c: memory at return: 4-byte value stored at (r0 + 20): source gives 0x545d981e, binary gives 0x1515d90 for r0=0xffffffc4 r1=0xd063fffe r2=0x1 mem[0x0]=0x6d mem[0x1]=0x52 mem[0x2]=0xa2 mem[0x3]=0x60 mem[0x4]=0x50 mem[0x5]=0x7d mem[0x6]=0x1f mem[0x7]=0x52 (**cverif-false-alarm**, poly1305-wrap)
- `rfc7539_auth` at 0xc06ff64: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `rfc7539_finish` at 0xc06ffbc: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `der_read_length` at 0xc0702e0: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `der_write_length` at 0xc070390: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memcpy, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `der_read_item` at 0xc07040c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `der_read_item_expected` at 0xc070494: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `der_reencode_int` at 0xc0704d0: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `point_copy` at 0xc070578: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memcpy, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `point_set_infinity` at 0xc0705ac: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `point_double` at 0xc070620: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `point_add` at 0xc070860: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `curve25519_copy` at 0xc0709ec: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `curve25519_add` at 0xc070a3c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `curve25519_add_after_basic` at 0xc070ab4: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `curve25519_add_reduce` at 0xc070b80: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `curve25519_sub` at 0xc070bac: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `curve25519_sub_after_basic` at 0xc070c80: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `curve25519_sub_reduce` at 0xc070d88: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `curve25519_neg` at 0xc070db4: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `curve25519_expand` at 0xc071918: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `curve25519_contract` at 0xc0719b4: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `curve25519_swap_conditional` at 0xc071c50: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `ge25519_p1p1_to_partial` at 0xc071f6c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `ge25519_p1p1_to_full` at 0xc071fc0: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `ge25519_full_to_pniels` at 0xc072024: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `ge25519_double_p1p1` at 0xc072088: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `ge25519_nielsadd2_p1p1` at 0xc072140: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `ge25519_pnielsadd_p1p1` at 0xc07222c: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `ge25519_double` at 0xc07234c: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `ge25519_pnielsadd` at 0xc072394: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `ge25519_set_neutral` at 0xc072710: binary calls bzero where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-bzero)
- `ed25519_hram` at 0xc0728d0: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-compiler-builtins)
- `ed25519_sign_open` at 0xc072940: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `ed25519_cosi_combine_publickeys` at 0xc072a28: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `reduce256_modm` at 0xc072b1c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `expand256_modm` at 0xc0731e4: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset where the source is calling memcpy (**cverif-false-alarm**, thunk-compiler-builtins)
- `expand_raw256_modm` at 0xc0733b4: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `expand_message_xmd_sha256` at 0xc07361c: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-compiler-builtins)
- `hash_to_curve_p256` at 0xc073d48: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-compiler-builtins)
- `hash_to_curve_optiga` at 0xc073d7c: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-compiler-builtins)
- `hmac_sha256_Init` at 0xc073e14: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-compiler-builtins)
- `hmac_sha256_Final` at 0xc073ed8: binary calls bzero where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-bzero)
- `hmac_sha256` at 0xc073f38: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-compiler-builtins)
- `hmac_sha256_prepare` at 0xc073f98: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-compiler-builtins)
- `memzero` at 0xc074054: binary calls bzero where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-bzero)
- `pbkdf2_hmac_sha256_Init` at 0xc074080: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-compiler-builtins)
- `pbkdf2_hmac_sha256_Update` at 0xc074158: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `pbkdf2_hmac_sha256_Final` at 0xc0741cc: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memcpy where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-compiler-builtins)
- `sha256_Init` at 0xc0742b4: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memcpy where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-compiler-builtins)
- `sha256_Init_ex` at 0xc0742f4: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memcpy where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-compiler-builtins)
- `sha256_Update` at 0xc074520: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memcpy where the source is calling memcpy (**cverif-false-alarm**, thunk-compiler-builtins)
- `sha256_Final` at 0xc074630: binary calls bzero where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-bzero)
- `sha256_Raw` at 0xc0746f4: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-compiler-builtins)
- `sha512_Init` at 0xc074744: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memcpy where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-compiler-builtins)
- `sha512_Update` at 0xc074c64: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memcpy where the source is calling memcpy (**cverif-false-alarm**, thunk-compiler-builtins)
- `sha512_Final` at 0xc074de0: binary calls bzero where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-bzero)
- `tls_prf_sha256` at 0xc074ebc: binary calls _RNvNtCsjw4xenbWbbc_17compiler_builtins3mem6memset where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-compiler-builtins)
- `memcpy` at 0xc07543a: memory at return: 1-byte value stored at r0: source gives 0x5a, binary gives 0x24 for r0=0xffffffff r1=0xc2b00008 r2=0x1 mem[0xc2b00008]=0x5a mem[0xffffffff]=0x24 (**cverif-false-alarm**, rust-mem-model)
- `memset` at 0xc075446: memory at return: 1-byte value stored at r0: source gives 0x4, binary gives 0x2 for r0=0xffffffff r1=0x4 r2=0x1 mem[0xffffffff]=0x02 (**cverif-false-alarm**, rust-mem-model)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/trezor-storage.ct` (61 marks placed; 13 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 3 bounded, 4 inconclusive, 3 violation.

- `aes_encrypt_key128`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:99) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt`: the condition of the branch `beq 0xc06cbd6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-encrypt-length)
- `consteq`: argument 1 of the call to __stack_chk_fail depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/consteq.c:46) (**cverif-false-alarm**, ct-consteq-canary)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://data.trezor.io/firmware/t3t1/trezor-t3t1-2.13.1.bin`, sha256 `d0b2d2e113ea3375517f4c899fdcdd274499a2ad3bc02edf4ea33d7b99b8c7bd` |
| fingerprint | the header's fingerprint `0d242f4ef04fef0415757d06049bffccdddf57709c96b8eb0967af349cf2f71c` is the one the vendor's release metadata gives |
| header | the signed header's code hashes match the code |
| source | https://github.com/trezor/trezor-firmware.git, tag `core/v2.13.1`, commit `4289e23b317e98ab6a5e8237723e0cd57f44934c` (the commit the vendor's release metadata names) |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `46ed825ec7017c2686a5497e8a2abb6a006db7dd9131ab0d8b60646aadd71adb`) |
| bundle | 327 translation units linked into the firmware (parts: kernel, firmware) (from the link map the build wrote); 15 linked inputs without C source (Rust, toolchain libraries, embedded binaries) |
| toolchain | arm-none-eabi-gcc (Arm GNU Toolchain 13.3.Rel1 (Build arm-13.24)) 13.3.1 20240614; arm-none-eabi-gcc (Arm GNU Toolchain 13.3.Rel1 (Build arm-13.24)) 13.3.1 20240614 |
| extract | code at 0xc050800, 1589760 bytes; every published byte is in a section of the ELF verified |
| verify | cverif on the published bytes, 12 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link maps. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | header | initialised data | other | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| C | 409200 | 0 | 0 | 521 | 0 | 170613 | 580334 | 36.5% |
| Rust | 245314 | 0 | 0 | 246 | 0 | 297992 | 543552 | 34.1% |
| MicroPython frozen bytecode (generated C) | 0 | 0 | 0 | 0 | 0 | 352306 | 352306 | 22.1% |
| embedded binary .bootloader | 0 | 0 | 0 | 0 | 93849 | 0 | 93849 | 5.9% |
| linker fill | 0 | 10038 | 0 | 0 | 0 | 0 | 10038 | 0.6% |
| Rust compiler_builtins (toolchain) | 5806 | 0 | 0 | 0 | 0 | 257 | 6063 | 0.4% |
| assembly | 3284 | 0 | 1060 | 0 | 0 | 0 | 4344 | 0.3% |
| embedded binary .vendorheader | 0 | 0 | 1024 | 0 | 0 | 0 | 1024 | 0.1% |
| toolchain libraries (newlib, libgcc) | 298 | 0 | 0 | 0 | 0 | 0 | 298 | 0.0% |
| total |  |  |  |  |  |  | 1591808 | |

Binaries embedded in the image (the published bytes):

- `.vendorheader` at 0xc050000, 1024 bytes, sha256 `9c98222bc7680d7d8d024b04a5c6dbd473cbe4f2a221b0a537846dfd6e82e03b`; a `TRZV` image
- `.bootloader` at 0xc1bd7ec, 93849 bytes, sha256 `bdfca250f8c339979ce79e2b725955ba3a3a1e54aebfcd64851fdd54b1a929cb`; raw deflate of 130048 bytes, sha256 `9e276650572519ce1524858527270e95eafa9fbf75773604e5977b8d776c3fb8`; a `TRZB` image version 2.1.16
