# onekey/pro 4.21.0

Verified on 2026-12-08 with cverif 0.1.8.

## Result

| | |
|---|---|
| functions | 4549 proved, 660 bounded, 25 mismatch, 17 inconclusive, 30 unsupported |
| code bytes proved | 1041811 of 1455424 (71.6%) |
| source statements and branches proved | 46974 of 76906 (61.1%) |
| initialised data | 40305 objects compared, 1 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 10 cverif-false-alarm, 2 real-difference, 13 unspecified-behaviour.

- `shamir_interpolate` at 0x8084770: argument 1 of call #1 to memset: source passes the address of shamir_interpolate.<alloca>#1@1~0, binary passes a stack address outside its frame (**cverif-false-alarm**, memory-builtin-calls)
- `mp_to_ptr` at 0x8093f3c: return value: source gives 0x8eb39a00, binary gives 0x8eb38a00 for r0=0x4fa73d28 ret0:<indirect call>=0x0 ret0:mp_obj_str_get_buffer=0x0 mem[0xc]=0x65 mem[0xd]=0x49 mem[0xe]=0x0c mem[0xf]=0x08 mem[0x2c]=0x11 mem[0x2d]=0x3f mem[0x2e]=0x0c mem[0x2f]=0x08 (**unspecified-behaviour**, mp-to-ptr-overread)
- `mp_funcptr_wait_cb` at 0x809424c: argument 1 of call #2 to <indirect call>: source gives 0xbea70000, binary gives 0xbe870000 for r1=0x8005ea18 r2=0x9db8b69e ret0:<indirect call>=0x0 ret0:mp_obj_str_get_buffer=0x0 mem[0xc]=0x65 mem[0xd]=0x49 mem[0xe]=0x0c mem[0xf]=0x08 mem[0x2c]=0x11 mem[0x2d]=0x3f mem[0x2e]=0x0c mem[0x2f]=0x08 (**unspecified-behaviour**, mp-to-ptr-overread)
- `mp_funcptr_wait_for_finish` at 0x8094278: argument 1 of call #2 to <indirect call>: source gives 0xbea70000, binary gives 0xbe870000 for r1=0x8005ea18 r2=0x9db8b69e ret0:<indirect call>=0x0 ret0:mp_obj_str_get_buffer=0x0 mem[0xc]=0x65 mem[0xd]=0x49 mem[0xe]=0x0c mem[0xf]=0x08 mem[0x2c]=0x11 mem[0x2d]=0x3f mem[0x2e]=0x0c mem[0x2f]=0x08 (**unspecified-behaviour**, mp-to-ptr-overread)
- `mp_funcptr_lv_timer_cb_t` at 0x80942a4: argument 1 of call #2 to <indirect call>: source gives 0xbea70000, binary gives 0xbe870000 for r1=0x8005ea18 r2=0x9db8b69e ret0:<indirect call>=0x0 ret0:mp_obj_str_get_buffer=0x0 mem[0xc]=0x65 mem[0xd]=0x49 mem[0xe]=0x0c mem[0xf]=0x08 mem[0x2c]=0x11 mem[0x2d]=0x3f mem[0x2e]=0x0c mem[0x2f]=0x08 (**unspecified-behaviour**, mp-to-ptr-overread)
- `mp_lv_img_cache_invalidate_src` at 0x80942d0: argument 1 of call #2 to <indirect call>: source gives 0xbea70000, binary gives 0xbe870000 for r1=0x8005ea18 r2=0x9db8b69e ret0:<indirect call>=0x0 ret0:mp_obj_str_get_buffer=0x0 mem[0xc]=0x65 mem[0xd]=0x49 mem[0xe]=0x0c mem[0xf]=0x08 mem[0x2c]=0x11 mem[0x2d]=0x3f mem[0x2e]=0x0c mem[0x2f]=0x08 (**unspecified-behaviour**, mp-to-ptr-overread)
- `mp_funcptr_lv_async_cb_t` at 0x80942fc: argument 1 of call #2 to <indirect call>: source gives 0xbea70000, binary gives 0xbe870000 for r1=0x8005ea18 r2=0x9db8b69e ret0:<indirect call>=0x0 ret0:mp_obj_str_get_buffer=0x0 mem[0xc]=0x65 mem[0xd]=0x49 mem[0xe]=0x0c mem[0xf]=0x08 mem[0x2c]=0x11 mem[0x2d]=0x3f mem[0x2e]=0x0c mem[0x2f]=0x08 (**unspecified-behaviour**, mp-to-ptr-overread)
- `mp_funcptr_lv_group_focus_cb_t` at 0x8094328: argument 1 of call #2 to <indirect call>: source gives 0xbea70000, binary gives 0xbe870000 for r1=0x8005ea18 r2=0x9db8b69e ret0:<indirect call>=0x0 ret0:mp_obj_str_get_buffer=0x0 mem[0xc]=0x65 mem[0xd]=0x49 mem[0xe]=0x0c mem[0xf]=0x08 mem[0x2c]=0x11 mem[0x2d]=0x3f mem[0x2e]=0x0c mem[0x2f]=0x08 (**unspecified-behaviour**, mp-to-ptr-overread)
- `mp_funcptr_comment` at 0x8094354: argument 1 of call #2 to <indirect call>: source gives 0xbea70000, binary gives 0xbe870000 for r1=0x8005ea18 r2=0x9db8b69e ret0:<indirect call>=0x0 ret0:mp_obj_str_get_buffer=0x0 mem[0xc]=0x65 mem[0xd]=0x49 mem[0xe]=0x0c mem[0xf]=0x08 mem[0x2c]=0x11 mem[0x2d]=0x3f mem[0x2e]=0x0c mem[0x2f]=0x08 (**unspecified-behaviour**, mp-to-ptr-overread)
- `mp_lv_anim_timeline_del` at 0x8094380: argument 1 of call #2 to <indirect call>: source gives 0xbea70000, binary gives 0xbe870000 for r1=0x8005ea18 r2=0x9db8b69e ret0:<indirect call>=0x0 ret0:mp_obj_str_get_buffer=0x0 mem[0xc]=0x65 mem[0xd]=0x49 mem[0xe]=0x0c mem[0xf]=0x08 mem[0x2c]=0x11 mem[0x2d]=0x3f mem[0x2e]=0x0c mem[0x2f]=0x08 (**unspecified-behaviour**, mp-to-ptr-overread)
- `mp_funcptr_constructor_cb` at 0x809b514: argument 1 of call #2 to <indirect call>: source gives 0x24592a00, binary gives 0x64592a00 for r1=0x40219154 r2=0x303d0d80 ret0:<indirect call>=0x0 mem[0x8218]=0x00 mem[0x8219]=0x00 mem[0x821a]=0x00 mem[0x821b]=0x00 mem[0x8238]=0x01 mem[0x8239]=0x00 mem[0x823a]=0x00 mem[0x823b]=0x00 (**unspecified-behaviour**, mp-to-ptr-overread)
- `secp256k1_gej_double_var` at 0x80b0ce0: memory at call #1 to secp256k1_fe_mul_inner: 4-byte value stored at r2: source gives 0x2000000, binary gives 0x0 for r0=0x1fffff98 r1=0x1fffff98 r2=0x20000010 mem[0x1fffffc0]=0x00 mem[0x1fffffc1]=0x00 mem[0x1fffffc2]=0x00 mem[0x1fffffc3]=0x02 mem[0x1fffffc4]=0x00 mem[0x1fffffc5]=0x00 mem[0x1fffffc6]=0x00 mem[0x1fffffc7]=0x02 (**cverif-false-alarm**, impossible-placement)
- `SVC_Handler` at 0x80b3b18: line 1: `tst lr, #4`: the binary has `ldr r3, [0x80b3b48]` at 0x80b3b18 (**real-difference**, naked-canary)
- `MemManage_Handler` at 0x80b3cc4: the binary has code or data at 0x80b3cdc that the assembly source does not have (**cverif-false-alarm**, asm-literal-pool)
- `PendSV_Handler` at 0x80b66e4: line 1: `ldr r1, pendsv_dispatch_active_ptr`: the binary has `ldr r3, [0x80b6738]` at 0x80b66e4 (**real-difference**, naked-canary)
- `mp_find_frozen_module` at 0x80b8094: memory at return: 4-byte value stored at r2: source gives 0xd1e254ac, binary gives 0x80000000 for r0=0xc0000006 r1=0x24fe23ff r2=0xc0000004 ret0:strlen=0x24fe23ff ret1:memcmp=0x0 mem[0x20000014]=0x06 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x57 mem[0x200005d1]=0x65 mem[0x200005d2]=0xa9 mem[0x200005d3]=0x25 (**cverif-false-alarm**, frozen-module-lookup)
- `mp_math_isnan` at 0x80b9424: binary returns without calling isnan (**cverif-false-alarm**, isnan-builtin)
- `complex_print` at 0x80be04c: binary calls mp_format_float where the source is calling isnan (**cverif-false-alarm**, isnan-builtin)
- `mp_stack_check` at 0x80cac18: binary returns without calling nlr_jump (**unspecified-behaviour**, stack-depth-check)
- `lv_obj_get_click_area` at 0x80e4658: memory at return: 2-byte value stored at r1: source gives 0x7ffe, binary gives 0xfffe for r0=0x88000028 r1=0x8800002e mem[0x8000014]=0x00 mem[0x8000015]=0x00 mem[0x20000014]=0x06 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0xf0 mem[0x200005d1]=0xff (**unspecified-behaviour**, click-area-alias)
- `lv_gradient_calculate` at 0x8102bc8: binary loops for ever where the source does not (**unspecified-behaviour**, gradient-stops-oob)
- `f_gif_seek` at 0x810857c: return value: source gives 0x0, binary gives 0x1 for r0=0x80000000 r1=0x1 r2=0x5 mem[0x20000014]=0x06 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x97 mem[0x200005d1]=0x65 mem[0x200005d2]=0xf5 mem[0x200005d3]=0x7f (**cverif-false-alarm**, static-specialised)
- `zbar_scan_y` at 0x8123c9c: binary calls abs, which the source does not call at this point (**cverif-false-alarm**, freestanding-abs)
- `qr_ihypot` at 0x812f2ac: binary calls abs, which the source does not call at this point (**cverif-false-alarm**, freestanding-abs)
- `zbar_decoder_set_config` at 0x812f8c0: memory at return: 4-byte value stored at (r0 + 116): source gives 0x7fd, binary gives 0x7f9 for r0=0xffffff8c r3=0x0 mem[0x0]=0xfd mem[0x1]=0x07 mem[0x2]=0x00 mem[0x3]=0x00 mem[0x20000014]=0x06 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 (**cverif-false-alarm**, null-test-wrap)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/onekey-core.ct` (40 marks placed; 28 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 16 bounded, 3 inconclusive, 70 proved, 1 unsupported, 137 violation.

- `HAL_DMA2D_Init`: the address of a 4-byte load depends on secrets (vendor/micropython/lib/stm32lib/STM32H7xx_HAL_Driver/Src/stm32h7xx_hal_dma2d.c:283) (**cverif-false-alarm**, ct-error-screen)
- `HAL_DMA2D_Start`: the condition of the branch `beq 0x80d7e32` depends on secrets (vendor/micropython/lib/stm32lib/STM32H7xx_HAL_Driver/Src/stm32h7xx_hal_dma2d.c:678) (**cverif-false-alarm**, ct-error-screen)
- `HAL_DMA2D_PollForTransfer`: the address of a 4-byte load depends on secrets (vendor/micropython/lib/stm32lib/STM32H7xx_HAL_Driver/Src/stm32h7xx_hal_dma2d.c:1403) (**cverif-false-alarm**, ct-error-screen)
- `HAL_DMA2D_ConfigLayer`: the condition of the branch `beq 0x80d7fe0` depends on secrets (vendor/micropython/lib/stm32lib/STM32H7xx_HAL_Driver/Src/stm32h7xx_hal_dma2d.c:1778) (**cverif-false-alarm**, ct-error-screen)
- `HAL_LTDC_ConfigLayer`: the condition of the branch `beq 0x80d9160` depends on secrets (vendor/micropython/lib/stm32lib/STM32H7xx_HAL_Driver/Src/stm32h7xx_hal_ltdc.c:801) (**cverif-false-alarm**, ct-error-screen)
- `HAL_LTDC_SetAlpha`: the condition of the branch `beq 0x80d91d2` depends on secrets (vendor/micropython/lib/stm32lib/STM32H7xx_HAL_Driver/Src/stm32h7xx_hal_ltdc.c:1278) (**cverif-false-alarm**, ct-error-screen)
- `error_reset`: the call to svc_reset_system may read secrets from memory (stored there by this function, or by a call it gave secrets to), and svc_reset_system is not checked as constant time for that (embed/trezorhal/common.c:83) (**cverif-false-alarm**, ct-error-screen)
- `display_orientation`: the condition of the branch `beq 0x808f67e` depends on secrets (embed/extmod/modtrezorui/mipi_lcd.c:678) (**cverif-false-alarm**, ct-error-screen)
- `display_backlight`: the condition of the branch `beq 0x808f630` depends on secrets (embed/extmod/modtrezorui/mipi_lcd.c:654) (**cverif-false-alarm**, ct-error-screen)
- `display_image`: the condition of the branch `bgt 0x80908e2` depends on secrets (embed/extmod/modtrezorui/display.c:372) (**cverif-false-alarm**, ct-error-screen)
- `display_print`: the condition of the branch `cbnz r3, 0x8090ff4` depends on secrets (embed/extmod/modtrezorui/display.c:647) (**cverif-false-alarm**, ct-error-screen)
- `display_printf`: the call to strchr may read secrets from memory (stored there by this function, or by a call it gave secrets to), and strchr is not checked as constant time for that (embed/extmod/modtrezorui/display.c:734) (**cverif-false-alarm**, ct-error-screen)
- `display_text`: not constant time (**cverif-false-alarm**, ct-error-screen)
- `display_text_width`: the call to strlen may read secrets from memory (stored there by this function, or by a call it gave secrets to), and strlen is not checked as constant time for that (embed/extmod/modtrezorui/display.c:927) (**cverif-false-alarm**, ct-error-screen)
- `fb_write_pixel`: the condition of the branch `bhi 0x808f36e` depends on secrets (embed/extmod/modtrezorui/mipi_lcd.c:409) (**cverif-false-alarm**, ct-error-screen)
- `fb_fill_rect`: the condition of the branch `bcc 0x808f41c` depends on secrets (embed/extmod/modtrezorui/mipi_lcd.c:463) (**cverif-false-alarm**, ct-error-screen)
- `lcd_cover_background_hide`: the condition of the branch `cbnz r3, 0x808ff76` depends on secrets (embed/extmod/modtrezorui/mipi_lcd.c:1072) (**cverif-false-alarm**, ct-error-screen)
- `lcd_cover_background_move_to_y`: the condition of the branch `cbnz r3, 0x808fe32` depends on secrets (embed/extmod/modtrezorui/mipi_lcd.c:1183) (**cverif-false-alarm**, ct-error-screen)
- `memzero`: argument 1 (a pointer) of the call to explicit_bzero depends on secrets (vendor/trezor-crypto/memzero.c:55) (**cverif-false-alarm**, ct-explicit-bzero)
- `bn_cmov`: the condition of the branch `beq 0x807061c` depends on secrets (vendor/trezor-crypto/bignum.c:275) (**timing-leak**, ct-assert-branch)
- `bn_cnegate`: the condition of the branch `beq 0x8070df0` depends on secrets (vendor/trezor-crypto/bignum.c:295) (**timing-leak**, ct-assert-branch)
- `bn_mult_k`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `bn_mod`: not constant time (**timing-leak**, ct-assert-branch)
- `bn_multiply`: not constant time (**timing-leak**, ct-table-index)
- `bn_fast_mod`: `umull r5, r8, r7, r5` gets an operand that depends on secrets; on the Cortex-M7 it takes a number of cycles that nothing documents as fixed (vendor/trezor-crypto/bignum.c:759) (**cverif-false-alarm**, ct-umull-m7)
- `bn_power_mod`: the condition of the branch `bpl 0x8070a4a` depends on secrets (vendor/trezor-crypto/bignum.c:826) (**cverif-false-alarm**, ct-coarse-memory)
- `bn_sqrt`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `bn_addmod`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `sha512_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha512_Update`: the condition of the branch `beq 0x8083682` depends on secrets (vendor/trezor-crypto/sha2.c:1153) (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Final`: the address of a 1-byte store depends on secrets (vendor/trezor-crypto/sha2.c:1207) (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Raw`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha3_512_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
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
- `ed25519_publickey`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `ed25519_publickey_ext`: `umull r12, r10, r12, r9` gets an operand that depends on secrets; on the Cortex-M7 it takes a number of cycles that nothing documents as fixed (vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:76) (**cverif-false-alarm**, ct-umull-m7)
- `curve25519_scalarmult_basepoint`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `ed25519_cosi_sign`: the condition of the branch `beq 0x807d4d8` depends on secrets (vendor/trezor-crypto/ed25519-donna/ed25519.c:80) (**declassified-by-design**, ct-key-range-check)
- `thd89_transmit`: not constant time (**declassified-by-design**, ct-se-wire)
- `thd89_transmit_ex`: the condition of the branch `bne 0x811996c` depends on secrets (embed/trezorhal/thd89.c:572) (**declassified-by-design**, ct-se-wire)
- `se_transmit_mac`: the condition of the branch `cbnz r3, 0x811a29e` depends on secrets (embed/trezorhal/se_thd89.c:272) (**cverif-false-alarm**, ct-coarse-memory)
- `se_random_encrypted_ex`: the condition of the branch `bne 0x8119edc` depends on secrets (embed/trezorhal/se_thd89.c:324) (**declassified-by-design**, ct-se-wire)
- `aes_encrypt`: the condition of the branch `beq 0x806be30` depends on secrets (vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_decrypt`: the condition of the branch `beq 0x806cb72` depends on secrets (vendor/trezor-crypto/aes/aescrypt.c:239) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_ecb_decrypt`: the condition of the branch `beq 0x806b0d8` depends on secrets (vendor/trezor-crypto/aes/aes_modes.c:203) (**declassified-by-design**, ct-se-wire)
- `aes_cbc_encrypt`: the condition of the branch `beq 0x806b132` depends on secrets (vendor/trezor-crypto/aes/aes_modes.c:265) (**declassified-by-design**, ct-se-wire)
- `aes_cbc_decrypt`: the condition of the branch `beq 0x806b2a4` depends on secrets (vendor/trezor-crypto/aes/aes_modes.c:363) (**declassified-by-design**, ct-se-wire)
- `random32`: not constant time (**declassified-by-design**, ct-randomness)
- `random_buffer`: not constant time (**declassified-by-design**, ct-randomness)
- `zkp_bip340_get_public_key`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ECRYPT_encrypt_bytes`: `ldr r3, [sp, #16]` in an IT block is conditional on secrets and does not take the same time executed or not on the Cortex-M7 (vendor/trezor-crypto/chacha20poly1305/chacha_merged.c:164) (**spec-too-broad**, ct-chacha-counter)
- `rfc7539_init`: not constant time (**spec-too-broad**, ct-chacha-counter)
- `ed25519_publickey_keccak`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `ed25519_sign_keccak`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha512_Final`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha512`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `zkp_ecdsa_get_public_key33`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `zkp_ecdsa_get_public_key65`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `curve25519_mul`: `umull r1, r4, r2, r10` gets an operand that depends on secrets; on the Cortex-M7 it takes a number of cycles that nothing documents as fixed (vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:192) (**cverif-false-alarm**, ct-umull-m7)
- `curve25519_square`: `umull r2, r1, r3, r10` gets an operand that depends on secrets; on the Cortex-M7 it takes a number of cycles that nothing documents as fixed (vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:285) (**cverif-false-alarm**, ct-umull-m7)
- `curve25519_recip`: `umull r2, r1, r3, r9` gets an operand that depends on secrets; on the Cortex-M7 it takes a number of cycles that nothing documents as fixed (vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:359) (**cverif-false-alarm**, ct-umull-m7)
- `barrett_reduce256_modm`: `umull r3, r2, r3, r9` gets an operand that depends on secrets; on the Cortex-M7 it takes a number of cycles that nothing documents as fixed (vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:76) (**cverif-false-alarm**, ct-umull-m7)
- `mul256_modm`: `umull r6, r7, r8, lr` gets an operand that depends on secrets; on the Cortex-M7 it takes a number of cycles that nothing documents as fixed (vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:200) (**cverif-false-alarm**, ct-umull-m7)
- `expand256_modm`: the call to U8TO32_LE may read secrets from memory (stored there by this function, or by a call it gave secrets to), and U8TO32_LE is not checked as constant time for that (vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:244) (**cverif-false-alarm**, ct-byte-helpers)
- `expand_raw256_modm`: argument 1 of the call to U8TO32_LE points to secret memory, and U8TO32_LE is not known to be constant time (vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:293) (**cverif-false-alarm**, ct-byte-helpers)
- `contract256_modm`: argument 2 of the call to U32TO8_LE depends on secrets (vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:326) (**cverif-false-alarm**, ct-byte-helpers)
- `ge25519_p1p1_to_partial`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `ge25519_p1p1_to_full`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `ge25519_double_p1p1`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `ge25519_double_partial`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `ge25519_double`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `ge25519_nielsadd2`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `ge25519_pack`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `ge25519_scalarmult_base_niels`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `rng_read`: the condition of the branch `beq 0x8115e1e` depends on secrets (embed/trezorhal/rng.c:41) (**declassified-by-design**, ct-randomness)
- `rng_get`: the condition of the branch `bne 0x8115e4c` depends on secrets (embed/trezorhal/rng.c:51) (**declassified-by-design**, ct-randomness)
- `bn_multiply_long`: the address of a 4-byte load depends on secrets (vendor/trezor-crypto/bignum.c:538) (**timing-leak**, ct-table-index)
- `bn_multiply_reduce_step`: `umull r3, r10, r4, r3` gets an operand that depends on secrets; on the Cortex-M7 it takes a number of cycles that nothing documents as fixed (vendor/trezor-crypto/bignum.c:617) (**cverif-false-alarm**, ct-umull-m7)
- `bn_multiply_reduce`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `jacobian_to_curve`: not constant time (**timing-leak**, ct-assert-branch)
- `point_jacobian_add`: the condition of the branch `beq 0x8078f44` depends on secrets (vendor/trezor-crypto/ecdsa.c:266) (**cverif-false-alarm**, ct-coarse-memory)
- `point_jacobian_double`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `ed25519_sign_ext_keccak`: not constant time (**cverif-false-alarm**, ct-byte-helpers)
- `sha3_process_block`: the address of a 4-byte load depends on secrets (vendor/trezor-crypto/sha3.c:231) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_ec_pubkey_serialize`: the address of a 4-byte load depends on secrets (vendor/secp256k1-zkp/src/util.h:25) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_ec_pubkey_create`: the target of a computed jump or call depends on secrets (vendor/secp256k1-zkp/src/util.h:25) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_context_randomize`: the condition of the branch `cbz r3, 0x80b25a0` depends on secrets (vendor/secp256k1-zkp/src/secp256k1.c:760) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_context_writable_randomize`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_xonly_pubkey_serialize`: the address of a 4-byte load depends on secrets (vendor/secp256k1-zkp/src/util.h:25) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_xonly_pubkey_from_pubkey`: the address of a 4-byte load depends on secrets (vendor/secp256k1-zkp/src/util.h:25) (**cverif-false-alarm**, ct-explicit-bzero)
- `fb_fill_buffer`: not constant time (**cverif-false-alarm**, ct-error-screen)
- `ltdc_reload_on_vertical_blank`: the address of a 4-byte load depends on secrets (embed/extmod/modtrezorui/mipi_lcd.c:802) (**cverif-false-alarm**, ct-error-screen)
- `uzlib_get_byte`: the condition of the branch `bcs 0x809232e` depends on secrets (vendor/micropython/lib/uzlib/tinflate.c:196) (**cverif-false-alarm**, ct-error-screen)
- `uzlib_prepare`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `get_glyph`: the condition of the branch `bhi 0x8090358` depends on secrets (embed/extmod/modtrezorui/display.c:752) (**cverif-false-alarm**, ct-error-screen)
- `display_text_render`: the call to strlen may read secrets from memory (stored there by this function, or by a call it gave secrets to), and strlen is not checked as constant time for that (embed/extmod/modtrezorui/display.c:854) (**cverif-false-alarm**, ct-error-screen)
- `tinf_build_tree`: the address of a 2-byte load depends on secrets (vendor/micropython/lib/uzlib/tinflate.c:159) (**cverif-false-alarm**, ct-error-screen)
- `tinf_getbit`: the condition of the branch `cbnz r3, 0x8092374` depends on secrets (vendor/micropython/lib/uzlib/tinflate.c:244) (**cverif-false-alarm**, ct-error-screen)
- `tinf_read_bits`: the condition of the branch `cbz r1, 0x80923ba` depends on secrets (vendor/micropython/lib/uzlib/tinflate.c:264) (**cverif-false-alarm**, ct-error-screen)
- `tinf_decode_symbol`: the condition of the branch `bpl 0x8092438` depends on secrets (vendor/micropython/lib/uzlib/tinflate.c:293) (**cverif-false-alarm**, ct-error-screen)
- `tinf_decode_trees`: not constant time (**cverif-false-alarm**, ct-error-screen)
- `secp256k1_fe_normalize_var`: the condition of the branch `beq 0x80ac576` depends on secrets (vendor/secp256k1-zkp/src/field_10x26_impl.h:185) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_fe_inv`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `secp256k1_modinv32`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `secp256k1_modinv32_update_de_30`: `smull r4, r7, lr, r2` gets an operand that depends on secrets; on the Cortex-M7 it takes a number of cycles that nothing documents as fixed (vendor/secp256k1-zkp/src/modinv32_impl.h:351) (**cverif-false-alarm**, ct-umull-m7)
- `secp256k1_ge_set_gej`: the call to secp256k1_fe_sqr_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_sqr_inner is not checked as constant time for that (vendor/secp256k1-zkp/src/field_10x26_impl.h:1125) (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_gej_add_ge`: the call to secp256k1_fe_sqr_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_sqr_inner is not checked as constant time for that (vendor/secp256k1-zkp/src/field_10x26_impl.h:1125) (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_ecmult_gen`: not constant time (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_pubkey_load`: the condition of the branch `cbz r0, 0x80b02b6` depends on secrets (vendor/secp256k1-zkp/src/secp256k1.c:233) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_extrakeys_ge_even_y`: the condition of the branch `beq 0x80b0c72` depends on secrets (vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:92) (**declassified-by-design**, ct-libsecp-by-design)
- `DMA2D_SetConfig`: the address of a 4-byte load depends on secrets (vendor/micropython/lib/stm32lib/STM32H7xx_HAL_Driver/Src/stm32h7xx_hal_dma2d.c:2094) (**cverif-false-alarm**, ct-error-screen)
- `LTDC_SetConfig`: the address of a 4-byte load depends on secrets (vendor/micropython/lib/stm32lib/STM32H7xx_HAL_Driver/Src/stm32h7xx_hal_ltdc.c:2083) (**cverif-false-alarm**, ct-error-screen)
- `i2c_master_send`: the condition of the branch `beq 0x811965a` depends on secrets (embed/trezorhal/thd89.c:290) (**cverif-false-alarm**, ct-coarse-memory)
- `i2c_master_recive`: the condition of the branch `beq 0x8119864` depends on secrets (embed/trezorhal/thd89.c:422) (**cverif-false-alarm**, ct-coarse-memory)
- `cal_mac`: the condition of the branch `beq 0x8119b9c` depends on secrets (embed/trezorhal/se_thd89.c:139) (**declassified-by-design**, ct-se-wire)
- `se_transmit_mac_ex`: the condition of the branch `beq 0x811a11c` depends on secrets (embed/trezorhal/se_thd89.c:172) (**declassified-by-design**, ct-se-wire)
- `se_setPin_ex`: argument 1 of the call to strlen points to secret memory, and strlen is not known to be constant time (embed/trezorhal/se_thd89.c:1141) (**declassified-by-design**, ct-se-wire)
- `se_verifyPin_ex`: argument 1 of the call to strlen points to secret memory, and strlen is not known to be constant time (embed/trezorhal/se_thd89.c:1183) (**declassified-by-design**, ct-se-wire)
- `se_changePin_ex`: argument 1 of the call to strlen points to secret memory, and strlen is not known to be constant time (embed/trezorhal/se_thd89.c:1269) (**declassified-by-design**, ct-se-wire)
- `se_set_pin_passphrase_ex`: argument 1 of the call to strlen points to secret memory, and strlen is not known to be constant time (embed/trezorhal/se_thd89.c:1357) (**declassified-by-design**, ct-se-wire)
- `se_delete_pin_passphrase_ex`: argument 1 of the call to strlen points to secret memory, and strlen is not known to be constant time (embed/trezorhal/se_thd89.c:1433) (**declassified-by-design**, ct-se-wire)
- `se_change_pin_passphrase_ex`: argument 1 of the call to strlen points to secret memory, and strlen is not known to be constant time (embed/trezorhal/se_thd89.c:1503) (**declassified-by-design**, ct-se-wire)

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
