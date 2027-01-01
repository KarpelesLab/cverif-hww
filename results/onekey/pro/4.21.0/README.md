# onekey/pro 4.21.0

Verified on 2027-01-01 with cverif 0.2.11.

## Result

| | |
|---|---|
| functions | 4308 proved, 447 bounded, 16 mismatch, 518 inconclusive, 38 unsupported |
| code bytes proved | 1159489 of 1455714 (79.7%) |
| source statements and branches proved | 60659 of 78199 (77.6%) |
| initialised data | 40325 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 13 cverif-false-alarm, 2 real-difference, 1 unspecified-behaviour.

- `mod_trezorcrypto_secp256k1_multiply` at 0x8065824: binary calls memcpy where the source is calling strcmp (**cverif-false-alarm**, local-unescaped-alias)
- `mod_trezorcrypto_monero_xmr_derive_public_key` at 0x806922c: binary traps (the access at 0x807ab36 is at an address that is not a multiple of 4, which faults on every M-profile core) where the source is calling curve25519_mul (**cverif-false-alarm**, callee-no-store-kept)
- `mod_trezorcrypto_shamir_interpolate` at 0x806a8cc: local mod_trezorcrypto_shamir_interpolate.vstr#11@1 (offset 0) at call #10 to mp_obj_new_str_from_vstr: source gives 0x0, binary gives 0xffffffff for r0=0xf81fff7e r1=0x17d ret8:shamir_interpolate=0x1 mem[0x7dffffc]=0x01 mem[0x7dffffd]=0x00 mem[0x7dffffe]=0x00 mem[0x7dfffff]=0x00 mem[0x20000014]=0x05 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 (**cverif-false-alarm**, shared-stack-slot)
- `secp256k1_gej_double_var` at 0x80b0ce0: memory at the call of __stack_chk_fail: 4-byte value stored at (r0 + 40): source gives 0x17ffe91a, binary gives 0x0 for r0=0x4001202c r1=0xc64c101c r2=0x50002000 mem[0x20000014]=0x06 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0xab mem[0x200005d1]=0xfe mem[0x200005d2]=0xd1 mem[0x200005d3]=0x9f (**cverif-false-alarm**, impossible-placement)
- `SVC_Handler` at 0x80b3b18: line 1: `tst lr, #4`: the binary has `ldr r3, [0x80b3b48]` at 0x80b3b18 (**real-difference**, naked-canary)
- `PendSV_Handler` at 0x80b66e4: line 1: `ldr r1, pendsv_dispatch_active_ptr`: the binary has `ldr r3, [0x80b6738]` at 0x80b66e4 (**real-difference**, naked-canary)
- `mp_find_frozen_module` at 0x80b8094: return value: source gives 0x2, binary gives 0x0 for r0=0x8000a006 r1=0xe r2=0x2000a04c ret0:strlen=0xe ret1:memcmp=0x0 mem[0x20000014]=0x05 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x70 mem[0x200005d1]=0x21 mem[0x200005d2]=0x02 mem[0x200005d3]=0x44 (**cverif-false-alarm**, frozen-module-lookup)
- `mp_map_clear` at 0x80b831c: memory at the call of __stack_chk_fail: 1-byte value stored at (mem0.32[0x20009c00] + zext32((mem0.32[(r0 + 8)] - mem0.32[0x20009c04])[31:7])): source gives 0x1, binary gives 0x0 for r0=0x1c7e8900 mem[0x1c7e8900]=0x00 mem[0x1c7e8901]=0xe9 mem[0x1c7e8902]=0x00 mem[0x1c7e8903]=0x82 mem[0x1c7e8908]=0x20 mem[0x1c7e8909]=0xa9 mem[0x1c7e890a]=0x25 mem[0x1c7e890b]=0x4c (**cverif-false-alarm**, stack-guard-object)
- `mp_obj_print_helper` at 0x80bc644: binary calls strncpy where the source divides, and its code does not divide: it returns 100 for 100 / 7, not 14 (**cverif-false-alarm**, indirect-incompatible-target)
- `mp_obj_print_exception` at 0x80bc6cc: binary calls strncpy where the source divides, and its code does not divide: it returns 100 for 100 / 7, not 14 (**cverif-false-alarm**, indirect-incompatible-target)
- `mp_obj_equal_not_equal` at 0x80bcd30: binary calls mp_obj_get_type, which the source does not call at this point (**cverif-false-alarm**, pure-call-merged)
- `mp_obj_slice_indices` at 0x80c39dc: binary calls __stack_chk_fail where the source is calling mpz_as_int_checked (**cverif-false-alarm**, stack-guard-object)
- `vstr_clear` at 0x80cb7c8: memory at the call of __stack_chk_fail: 1-byte value stored at (mem0.32[0x20009c00] + zext32((mem0.32[(r0 + 8)] - mem0.32[0x20009c04])[31:7])): source gives 0x0, binary gives 0x70 for r0=0xe1089ff8 mem[0x20000014]=0x06 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0xff mem[0x200005d1]=0xff mem[0x200005d2]=0xff mem[0x200005d3]=0x7f (**cverif-false-alarm**, stack-guard-object)
- `HAL_LPTIM_TimeOut_Start_IT` at 0x80dc384: binary writes 4 byte(s) of the volatile object at (mem0.32[r0] + 4) (instruction at 0x80dc3d4) where the source does not (**cverif-false-alarm**, callee-no-store-kept)
- `mini_vsnprintf` at 0x8115678: memory at the call of __stack_chk_fail: 1-byte value stored at (r0 + 1): source gives 0x1, binary gives 0x0 for r0=0x2000a04b r1=0x80000000 r2=0x5fffffff mem[0x20000014]=0x05 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x14 mem[0x200005d1]=0x9e mem[0x200005d2]=0xff mem[0x200005d3]=0xa7 (**cverif-false-alarm**, stack-guard-object)
- `HAL_JPEG_InfoReadyCallback` at 0x8120e44: binary omits the source's 4-byte write to the volatile object at 0x2001091c (**unspecified-behaviour**, jpeg-info-uninit)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/onekey-core.ct` (43 marks placed; 37 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 5 bounded, 22 inconclusive, 58 proved, 130 violation.

- `HAL_DMA2D_Start`: the condition of the branch `beq 0x80d7e32` depends on secrets (vendor/micropython/lib/stm32lib/STM32H7xx_HAL_Driver/Src/stm32h7xx_hal_dma2d.c:678) (**cverif-false-alarm**, ct-error-screen)
- `HAL_DMA2D_PollForTransfer`: the address of a 4-byte load depends on secrets (vendor/micropython/lib/stm32lib/STM32H7xx_HAL_Driver/Src/stm32h7xx_hal_dma2d.c:1403) (**cverif-false-alarm**, ct-error-screen)
- `HAL_DMA2D_ConfigLayer`: the condition of the branch `beq 0x80d7fe0` depends on secrets (vendor/micropython/lib/stm32lib/STM32H7xx_HAL_Driver/Src/stm32h7xx_hal_dma2d.c:1778) (**cverif-false-alarm**, ct-error-screen)
- `HAL_LTDC_ConfigLayer`: the condition of the branch `beq 0x80d9160` depends on secrets (vendor/micropython/lib/stm32lib/STM32H7xx_HAL_Driver/Src/stm32h7xx_hal_ltdc.c:801) (**cverif-false-alarm**, ct-error-screen)
- `HAL_LTDC_SetAlpha`: the condition of the branch `beq 0x80d91d2` depends on secrets (vendor/micropython/lib/stm32lib/STM32H7xx_HAL_Driver/Src/stm32h7xx_hal_ltdc.c:1278) (**cverif-false-alarm**, ct-error-screen)
- `error_reset`: not constant time (**cverif-false-alarm**, ct-error-screen)
- `display_orientation`: the condition of the branch `beq 0x808f67e` depends on secrets (embed/extmod/modtrezorui/mipi_lcd.c:678) (**cverif-false-alarm**, ct-error-screen)
- `display_backlight`: the condition of the branch `beq 0x808f630` depends on secrets (embed/extmod/modtrezorui/mipi_lcd.c:654) (**cverif-false-alarm**, ct-error-screen)
- `display_image`: argument 1 of the call to display_set_window depends on secrets (embed/extmod/modtrezorui/display.c:354) (**cverif-false-alarm**, ct-error-screen)
- `display_print`: the condition of the branch `cbnz r3, 0x8090ff4` depends on secrets (embed/extmod/modtrezorui/display.c:647) (**cverif-false-alarm**, ct-error-screen)
- `display_printf`: the call to strchr may read secrets from memory (stored there by this function, or by a call it gave secrets to), and strchr is not checked as constant time for that (embed/extmod/modtrezorui/display.c:734) (**cverif-false-alarm**, ct-error-screen)
- `display_text`: not constant time (**cverif-false-alarm**, ct-error-screen)
- `display_text_width`: the call to strlen may read secrets from memory (stored there by this function, or by a call it gave secrets to), and strlen is not checked as constant time for that (embed/extmod/modtrezorui/display.c:927) (**cverif-false-alarm**, ct-error-screen)
- `fb_write_pixel`: the condition of the branch `bhi 0x808f36e` depends on secrets (embed/extmod/modtrezorui/mipi_lcd.c:409) (**cverif-false-alarm**, ct-error-screen)
- `fb_fill_rect`: the condition of the branch `bcc 0x808f41c` depends on secrets (embed/extmod/modtrezorui/mipi_lcd.c:463) (**cverif-false-alarm**, ct-error-screen)
- `lcd_cover_background_hide`: the condition of the branch `cbnz r3, 0x808ff76` depends on secrets (embed/extmod/modtrezorui/mipi_lcd.c:1072) (**cverif-false-alarm**, ct-error-screen)
- `lcd_cover_background_move_to_y`: the condition of the branch `cbnz r3, 0x808fe32` depends on secrets (embed/extmod/modtrezorui/mipi_lcd.c:1183) (**cverif-false-alarm**, ct-error-screen)
- `memzero`: argument 1 (a pointer) of the call to explicit_bzero depends on secrets (vendor/trezor-crypto/memzero.c:55) (**cverif-false-alarm**, ct-explicit-bzero)
- `dwt_delay_ms`: `udiv r4, r1, r7` gets an operand that depends on secrets; on the Cortex-M7 it takes a number of cycles that nothing documents as fixed (embed/trezorhal/systick.c:117) (**cverif-false-alarm**, ct-global-store)
- `bn_cmov`: the condition of the branch `beq 0x807061c` depends on secrets (vendor/trezor-crypto/bignum.c:275) (**timing-leak**, ct-assert-branch)
- `bn_cnegate`: the condition of the branch `beq 0x8070df0` depends on secrets (vendor/trezor-crypto/bignum.c:295) (**timing-leak**, ct-assert-branch)
- `bn_mult_k`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `bn_mod`: not constant time, memzero checked separately for public argument values and this caller's memory (**timing-leak**, ct-assert-branch)
- `bn_multiply`: not constant time, memzero checked separately for public argument values and this caller's memory (**timing-leak**, ct-table-index)
- `bn_fast_mod`: `umull r5, r8, r7, r5` gets an operand that depends on secrets; on the Cortex-M7 it takes a number of cycles that nothing documents as fixed (vendor/trezor-crypto/bignum.c:759) (**cverif-false-alarm**, ct-umull-m7)
- `bn_power_mod`: the condition of the branch `bpl 0x8070a4a` depends on secrets (vendor/trezor-crypto/bignum.c:826) (**cverif-false-alarm**, ct-coarse-memory)
- `bn_sqrt`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-coarse-memory)
- `bn_addmod`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `sha3_Update`: the condition of the branch `blt 0x8083ffe` depends on secrets (vendor/trezor-crypto/sha3.c:291) (**cverif-false-alarm**, ct-coarse-memory)
- `keccak_Final`: the condition of the branch `blt 0x808411e` depends on secrets (vendor/trezor-crypto/sha3.c:365) (**cverif-false-alarm**, ct-coarse-memory)
- `keccak_512`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `point_add`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `point_double`: the condition of the branch `cbz r0, 0x80789ca` depends on secrets (vendor/trezor-crypto/ecdsa.c:97) (**cverif-false-alarm**, ct-coarse-memory)
- `point_multiply`: the condition of the branch `beq 0x8079382` depends on secrets (vendor/trezor-crypto/ecdsa.c:413) (**declassified-by-design**, ct-key-range-check)
- `point_is_infinity`: the condition of the branch `cbz r0, 0x807894e` depends on secrets (vendor/trezor-crypto/ecdsa.c:144) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_equal`: the condition of the branch `cbz r0, 0x8078b3c` depends on secrets (vendor/trezor-crypto/ecdsa.c:149) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_negative_of`: the condition of the branch `cbnz r0, 0x8078b82` depends on secrets (vendor/trezor-crypto/ecdsa.c:156) (**cverif-false-alarm**, ct-coarse-memory)
- `scalar_multiply`: the condition of the branch `beq 0x807964c` depends on secrets (vendor/trezor-crypto/ecdsa.c:539) (**declassified-by-design**, ct-key-range-check)
- `ecdh_multiply`: the condition of the branch `cbz r0, 0x8079b56` depends on secrets (vendor/trezor-crypto/ecdsa.c:644) (**declassified-by-design**, ct-key-range-check)
- `uncompress_coords`: the condition of the branch `bpl 0x8079980` depends on secrets (vendor/trezor-crypto/ecdsa.c:941) (**cverif-false-alarm**, ct-coarse-memory)
- `ecdsa_get_public_key33`: the condition of the branch `cbz r0, 0x80796ca` depends on secrets (vendor/trezor-crypto/ecdsa.c:791) (**declassified-by-design**, ct-key-range-check)
- `ecdsa_get_public_key65`: the condition of the branch `cbz r0, 0x807977a` depends on secrets (vendor/trezor-crypto/ecdsa.c:816) (**declassified-by-design**, ct-key-range-check)
- `ecdsa_read_pubkey`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `ecdsa_validate_pubkey`: the condition of the branch `beq 0x80799c2` depends on secrets (vendor/trezor-crypto/ecdsa.c:978) (**cverif-false-alarm**, ct-coarse-memory)
- `ed25519_publickey`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-umull-m7)
- `ed25519_publickey_ext`: `umull r12, r10, r12, r9` gets an operand that depends on secrets; on the Cortex-M7 it takes a number of cycles that nothing documents as fixed (vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:76) (**cverif-false-alarm**, ct-umull-m7)
- `curve25519_scalarmult_basepoint`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-umull-m7)
- `ed25519_cosi_sign`: the condition of the branch `beq 0x807d4d8` depends on secrets (vendor/trezor-crypto/ed25519-donna/ed25519.c:80) (**declassified-by-design**, ct-key-range-check)
- `thd89_transmit`: not constant time (**declassified-by-design**, ct-se-wire)
- `thd89_transmit_ex`: the condition of the branch `bne 0x811996c` depends on secrets (embed/trezorhal/thd89.c:572) (**declassified-by-design**, ct-se-wire)
- `se_transmit_mac`: the condition of the branch `cbnz r3, 0x811a29e` depends on secrets (embed/trezorhal/se_thd89.c:272) (**declassified-by-design**, ct-se-status)
- `se_random_encrypted_ex`: the condition of the branch `bne 0x8119edc` depends on secrets (embed/trezorhal/se_thd89.c:324) (**declassified-by-design**, ct-se-wire)
- `session_generate_seed_percent`: the condition of the branch `bne 0x811c30e` depends on secrets (embed/trezorhal/se_thd89.c:1973) (**declassified-by-design**, ct-se-status)
- `aes_encrypt_key192`: the address of a 4-byte load depends on secrets (vendor/trezor-crypto/aes/aeskey.c:141) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt_key256`: the address of a 4-byte load depends on secrets (vendor/trezor-crypto/aes/aeskey.c:194) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt`: the condition of the branch `beq 0x806be30` depends on secrets (vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_decrypt_key192`: the address of a 4-byte load depends on secrets (vendor/trezor-crypto/aes/aeskey.c:398) (**timing-leak**, ct-aes-key-expansion)
- `aes_decrypt_key256`: the address of a 4-byte load depends on secrets (vendor/trezor-crypto/aes/aeskey.c:494) (**timing-leak**, ct-aes-key-expansion)
- `aes_decrypt`: the condition of the branch `beq 0x806cb72` depends on secrets (vendor/trezor-crypto/aes/aescrypt.c:239) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_ecb_decrypt`: the condition of the branch `beq 0x806b0d8` depends on secrets (vendor/trezor-crypto/aes/aes_modes.c:203) (**declassified-by-design**, ct-se-wire)
- `aes_cbc_encrypt`: the condition of the branch `beq 0x806b132` depends on secrets (vendor/trezor-crypto/aes/aes_modes.c:265) (**declassified-by-design**, ct-se-wire)
- `aes_cbc_decrypt`: the condition of the branch `beq 0x806b2a4` depends on secrets (vendor/trezor-crypto/aes/aes_modes.c:363) (**declassified-by-design**, ct-se-wire)
- `random32`: not constant time (**declassified-by-design**, ct-randomness)
- `random_buffer`: not constant time (**declassified-by-design**, ct-randomness)
- `zkp_bip340_get_public_key`: not constant time, memzero checked separately for public argument values and this caller's memory (**declassified-by-design**, ct-key-range-check)
- `ed25519_publickey_keccak`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-umull-m7)
- `ed25519_sign_keccak`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `zkp_ecdsa_get_public_key33`: not constant time, memzero checked separately for public argument values and this caller's memory (**declassified-by-design**, ct-key-range-check)
- `zkp_ecdsa_get_public_key65`: not constant time, memzero checked separately for public argument values and this caller's memory (**declassified-by-design**, ct-key-range-check)
- `curve25519_mul`: `umull r1, r4, r2, r10` gets an operand that depends on secrets; on the Cortex-M7 it takes a number of cycles that nothing documents as fixed (vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:192) (**cverif-false-alarm**, ct-umull-m7)
- `curve25519_square`: `umull r2, r1, r3, r10` gets an operand that depends on secrets; on the Cortex-M7 it takes a number of cycles that nothing documents as fixed (vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:285) (**cverif-false-alarm**, ct-umull-m7)
- `curve25519_square_times`: `umull r2, r1, r3, r9` gets an operand that depends on secrets; on the Cortex-M7 it takes a number of cycles that nothing documents as fixed (vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:359) (**cverif-false-alarm**, ct-umull-m7)
- `curve25519_pow_two5mtwo0_two250mtwo0`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `curve25519_recip`: `umull r2, r1, r3, r9` gets an operand that depends on secrets; on the Cortex-M7 it takes a number of cycles that nothing documents as fixed (vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:359) (**cverif-false-alarm**, ct-umull-m7)
- `barrett_reduce256_modm`: `umull r3, r2, r3, r9` gets an operand that depends on secrets; on the Cortex-M7 it takes a number of cycles that nothing documents as fixed (vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:76) (**cverif-false-alarm**, ct-umull-m7)
- `mul256_modm`: `umull r6, r7, r8, lr` gets an operand that depends on secrets; on the Cortex-M7 it takes a number of cycles that nothing documents as fixed (vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:200) (**cverif-false-alarm**, ct-umull-m7)
- `expand256_modm`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `ge25519_p1p1_to_partial`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `ge25519_p1p1_to_full`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `ge25519_double_p1p1`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `ge25519_double_partial`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `ge25519_double`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `ge25519_nielsadd2`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `ge25519_pack`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `ge25519_scalarmult_base_niels`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-umull-m7)
- `rng_read`: the condition of the branch `beq 0x8115e1e` depends on secrets (embed/trezorhal/rng.c:41) (**declassified-by-design**, ct-randomness)
- `rng_get`: the condition of the branch `bne 0x8115e4c` depends on secrets (embed/trezorhal/rng.c:51) (**declassified-by-design**, ct-randomness)
- `bn_multiply_long`: the address of a 4-byte load depends on secrets (vendor/trezor-crypto/bignum.c:538) (**timing-leak**, ct-table-index)
- `bn_multiply_reduce_step`: `umull r3, r10, r4, r3` gets an operand that depends on secrets; on the Cortex-M7 it takes a number of cycles that nothing documents as fixed (vendor/trezor-crypto/bignum.c:617) (**cverif-false-alarm**, ct-umull-m7)
- `bn_multiply_reduce`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `generate_k_random`: the condition of the branch `bne 0x8078874` depends on secrets (vendor/trezor-crypto/ecdsa.c:181) (**declassified-by-design**, ct-randomness)
- `curve_to_jacobian`: not constant time (**declassified-by-design**, ct-randomness)
- `jacobian_to_curve`: not constant time (**timing-leak**, ct-assert-branch)
- `point_jacobian_add`: the condition of the branch `beq 0x8078f44` depends on secrets (vendor/trezor-crypto/ecdsa.c:266) (**cverif-false-alarm**, ct-coarse-memory)
- `point_jacobian_double`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `ed25519_sign_ext_keccak`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-coarse-memory)
- `sha3_process_block`: the address of a 4-byte load depends on secrets (vendor/trezor-crypto/sha3.c:231) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_ec_pubkey_serialize`: the condition of the branch `bne 0x80b2224` depends on secrets (vendor/secp256k1-zkp/src/eckey_impl.h:38) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_ec_pubkey_create`: the condition of the branch `cbnz r3, 0x80b254a` depends on secrets (vendor/secp256k1-zkp/src/secp256k1.c:610) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_context_randomize`: the condition of the branch `cbz r3, 0x80b25a0` depends on secrets (vendor/secp256k1-zkp/src/secp256k1.c:760) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_context_writable_randomize`: not constant time, memzero checked separately for public argument values and this caller's memory (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_xonly_pubkey_serialize`: the call to secp256k1_fe_get_b32 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_get_b32 is not checked as constant time for that (vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:55) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_xonly_pubkey_from_pubkey`: not constant time (**cverif-false-alarm**, ct-path-constant)
- `fb_fill_buffer`: not constant time (**cverif-false-alarm**, ct-error-screen)
- `ltdc_reload_on_vertical_blank`: the address of a 4-byte load depends on secrets (embed/extmod/modtrezorui/mipi_lcd.c:802) (**cverif-false-alarm**, ct-error-screen)
- `uzlib_get_byte`: the condition of the branch `bcs 0x809232e` depends on secrets (vendor/micropython/lib/uzlib/tinflate.c:196) (**cverif-false-alarm**, ct-error-screen)
- `uzlib_uncompress`: the condition of the branch `bne 0x80926a0` depends on secrets (vendor/micropython/lib/uzlib/tinflate.c:558) (**cverif-false-alarm**, ct-error-screen)
- `set_color_table`: `udiv r4, r4, r5` gets an operand that depends on secrets; on the Cortex-M7 it takes a number of cycles that nothing documents as fixed (embed/extmod/modtrezorui/display.c:146) (**cverif-false-alarm**, ct-error-screen)
- `get_glyph`: the condition of the branch `bhi 0x8090358` depends on secrets (embed/extmod/modtrezorui/display.c:752) (**cverif-false-alarm**, ct-error-screen)
- `display_text_render`: the call to strlen may read secrets from memory (stored there by this function, or by a call it gave secrets to), and strlen is not checked as constant time for that (embed/extmod/modtrezorui/display.c:854) (**cverif-false-alarm**, ct-error-screen)
- `tinf_build_tree`: the address of a 2-byte load depends on secrets (vendor/micropython/lib/uzlib/tinflate.c:159) (**cverif-false-alarm**, ct-error-screen)
- `tinf_getbit`: the condition of the branch `cbnz r3, 0x8092374` depends on secrets (vendor/micropython/lib/uzlib/tinflate.c:244) (**cverif-false-alarm**, ct-error-screen)
- `tinf_read_bits`: the condition of the branch `cbz r1, 0x80923ba` depends on secrets (vendor/micropython/lib/uzlib/tinflate.c:264) (**cverif-false-alarm**, ct-error-screen)
- `tinf_decode_symbol`: the condition of the branch `bpl 0x8092438` depends on secrets (vendor/micropython/lib/uzlib/tinflate.c:293) (**cverif-false-alarm**, ct-error-screen)
- `tinf_decode_trees`: not constant time (**cverif-false-alarm**, ct-error-screen)
- `secp256k1_callback_call`: the address of a 4-byte load depends on secrets (vendor/secp256k1-zkp/src/util.h:25) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_pubkey_load`: the call to secp256k1_ge_from_storage may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_ge_from_storage is not checked as constant time for that (vendor/secp256k1-zkp/src/secp256k1.c:225) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_pubkey_save`: the call to secp256k1_fe_normalize may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_normalize is not checked as constant time for that (vendor/secp256k1-zkp/src/group_impl.h:627) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_ec_pubkey_create_helper`: argument 2 of the call to secp256k1_scalar_set_b32_seckey points to secret memory, and secp256k1_scalar_set_b32_seckey is not known to be constant time (vendor/secp256k1-zkp/src/secp256k1.c:595) (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_extrakeys_ge_even_y`: the condition of the branch `beq 0x80b0c72` depends on secrets (vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:92) (**declassified-by-design**, ct-libsecp-by-design)
- `i2c_master_send`: the condition of the branch `beq 0x811965a` depends on secrets (embed/trezorhal/thd89.c:290) (**cverif-false-alarm**, ct-coarse-memory)
- `i2c_master_recive`: the condition of the branch `beq 0x8119864` depends on secrets (embed/trezorhal/thd89.c:422) (**cverif-false-alarm**, ct-coarse-memory)
- `cal_mac`: the condition of the branch `beq 0x8119b9c` depends on secrets (embed/trezorhal/se_thd89.c:139) (**declassified-by-design**, ct-se-wire)
- `se_transmit_mac_ex`: the condition of the branch `beq 0x811a11c` depends on secrets (embed/trezorhal/se_thd89.c:172) (**declassified-by-design**, ct-se-wire)
- `se_setPin_ex`: argument 1 of the call to strlen points to secret memory, and strlen reads the string up to its terminator: its time depends on the bytes there (embed/trezorhal/se_thd89.c:1141) (**declassified-by-design**, ct-se-wire)
- `se_verifyPin_ex`: argument 1 of the call to strlen points to secret memory, and strlen reads the string up to its terminator: its time depends on the bytes there (embed/trezorhal/se_thd89.c:1183) (**declassified-by-design**, ct-se-wire)
- `se_changePin_ex`: argument 1 of the call to strlen points to secret memory, and strlen reads the string up to its terminator: its time depends on the bytes there (embed/trezorhal/se_thd89.c:1269) (**declassified-by-design**, ct-se-wire)
- `se_set_pin_passphrase_ex`: argument 1 of the call to strlen points to secret memory, and strlen reads the string up to its terminator: its time depends on the bytes there (embed/trezorhal/se_thd89.c:1357) (**declassified-by-design**, ct-se-wire)
- `se_delete_pin_passphrase_ex`: argument 1 of the call to strlen points to secret memory, and strlen reads the string up to its terminator: its time depends on the bytes there (embed/trezorhal/se_thd89.c:1433) (**declassified-by-design**, ct-se-wire)
- `se_change_pin_passphrase_ex`: argument 1 of the call to strlen points to secret memory, and strlen reads the string up to its terminator: its time depends on the bytes there (embed/trezorhal/se_thd89.c:1503) (**declassified-by-design**, ct-se-wire)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://github.com/OneKeyHQ/firmware-pro/releases/download/v4.21.0/pro.4.21.0-Stable-0626-251a1b7.signed.bin`, sha256 `a04ab7ffdb1ee173fdaca515fdc5382b90c2e208f4a59caf10cb3b186a14df2e` |
| header | the signed header's code hashes match the code |
| source | https://github.com/OneKeyHQ/firmware-pro.git, tag `v4.21.0`, commit `251a1b762065357059f80f32b28cb502609510d3` (the commit the vendor's release metadata names) |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `29b836352cb7d3caccabb6a0345b52ad5e2952ae3557157df816ec9e037f42e8`) |
| bundle | 529 translation units linked into the firmware; relink with a map identical; 147 linked inputs without source (toolchain libraries) |
| toolchain | arm-none-eabi-gcc (Arm GNU Toolchain 12.2.Rel1 (Build arm-12.24)) 12.2.1 20221205; GNU assembler (Arm GNU Toolchain 12.2.Rel1 (Build arm-12.24)) 2.39.0.20221210 |
| extract | code at 0x8060a00, 3937792 bytes; every published byte is in a section of the ELF verified (except 102392 bytes of erased flash) |
| verify | cverif on the published bytes, 1 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link map. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | header | initialised data | other | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| MicroPython frozen bytecode (generated C) | 0 | 0 | 0 | 0 | 0 | 2355803 | 2355803 | 61.4% |
| C | 846702 | 0 | 0 | 1609 | 0 | 513852 | 1362163 | 35.5% |
| no source (libFpalgorithm.a(fps_engine.c.obj)) | 37704 | 0 | 0 | 1548 | 0 | 0 | 39252 | 1.0% |
| Rust | 10312 | 0 | 0 | 0 | 8 | 21383 | 31703 | 0.8% |
| toolchain libraries (newlib, libgcc) | 22260 | 0 | 0 | 104 | 0 | 2868 | 25232 | 0.7% |
| linker fill | 0 | 11199 | 0 | 0 | 0 | 0 | 11199 | 0.3% |
| assembly | 4032 | 0 | 1024 | 0 | 0 | 0 | 5056 | 0.1% |
| no source (libFpalgorithm.a(OROMain.c.obj)) | 2816 | 0 | 0 | 0 | 0 | 0 | 2816 | 0.1% |
| no source (libFpalgorithm.a(fpalgorithm_interface.c.obj)) | 1940 | 0 | 0 | 0 | 0 | 0 | 1940 | 0.1% |
| embedded binary .vendorheader | 0 | 0 | 1536 | 0 | 0 | 0 | 1536 | 0.0% |
| no source (libzbar(util.o)) | 1260 | 0 | 0 | 0 | 0 | 0 | 1260 | 0.0% |
| total |  |  |  |  |  |  | 3837960 | |

Binaries embedded in the image (the published bytes):

- `.vendorheader` at 0x8060000, 1536 bytes, sha256 `e8f8c33655f76b04997ca25f75ab13a7e4e52724195b8e5a970d1131b3818e82`
