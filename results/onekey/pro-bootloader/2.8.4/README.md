# onekey/pro-bootloader 2.8.4

Verified on 2026-12-05 with cverif 0.1.4.

## Result

| | |
|---|---|
| functions | 700 proved, 145 bounded, 36 mismatch, 9 inconclusive, 29 unsupported |
| code bytes proved | 170322 of 252386 (67.5%) |
| source statements and branches proved | 10844 of 18681 (58.0%) |
| initialised data | 678 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 36 cverif-false-alarm.

- `expand256_modm` at 0x80241d4: binary calls lcd_cover_background_hide, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `interpolate_color` at 0x8029728: return value: source gives 0xf6ed, binary gives 0xf8ed for mem[0x20000028]=0x2e mem[0x20000029]=0x01 mem[0x2000002a]=0x00 mem[0x2000002b]=0x00 mem[0x20000290]=0x00 mem[0x20000291]=0x00 mem[0x20000292]=0x00 mem[0x20000293]=0x00 (**cverif-false-alarm**, interpolate-color)
- `send_msg_features_simple` at 0x802e2d8: binary calls memcpy where the source is calling explicit_bzero (**cverif-false-alarm**, init-template)
- `pb_read` at 0x802f008: binary calls lcd_cover_background_hide, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_fixed64` at 0x802f274: binary calls lcd_cover_background_hide, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `HAL_DMA_Start_IT` at 0x8031780: binary reads 4 byte(s) of the peripheral register at 0x40020010 (instruction at 0x8031b2a) where the source makes no such access (**cverif-false-alarm**, dma-handle-in-mmio)
- `SPI_DMAError` at 0x80368a2: binary calls lcd_cover_background_hide, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `load_image_header` at 0x803a940: binary calls lcd_cover_background_hide, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `HAL_QSPI_CmdCpltCallback` at 0x803c478: memory at return: 1-byte value stored at 0x2000600f: source gives 0x0, binary gives 0x1 for r0=0x80000006 mem[0x20000028]=0x41 mem[0x20000029]=0x01 mem[0x2000002a]=0x00 mem[0x2000002b]=0x00 mem[0x20000290]=0x00 mem[0x20000291]=0x00 mem[0x20000292]=0x00 mem[0x20000293]=0x00 (**cverif-false-alarm**, weak-callbacks)
- `HAL_QSPI_RxCpltCallback` at 0x803c488: memory at return: 1-byte value stored at 0x2000600e: source gives 0x0, binary gives 0x1 for r0=0x80000006 mem[0x20000028]=0x41 mem[0x20000029]=0x01 mem[0x2000002a]=0x00 mem[0x2000002b]=0x00 mem[0x20000290]=0x00 mem[0x20000291]=0x00 mem[0x20000292]=0x00 mem[0x20000293]=0x00 (**cverif-false-alarm**, weak-callbacks)
- `HAL_QSPI_TxCpltCallback` at 0x803c498: memory at return: 1-byte value stored at 0x2000600d: source gives 0x0, binary gives 0x1 for r0=0x80000006 mem[0x20000028]=0x41 mem[0x20000029]=0x01 mem[0x2000002a]=0x00 mem[0x2000002b]=0x00 mem[0x20000290]=0x00 mem[0x20000291]=0x00 mem[0x20000292]=0x00 mem[0x20000293]=0x00 (**cverif-false-alarm**, weak-callbacks)
- `HAL_QSPI_StatusMatchCallback` at 0x803c4a8: memory at return: 1-byte value stored at 0x2000600c: source gives 0x0, binary gives 0x1 for r0=0x80000006 mem[0x20000028]=0x41 mem[0x20000029]=0x01 mem[0x2000002a]=0x00 mem[0x2000002b]=0x00 mem[0x20000290]=0x00 mem[0x20000291]=0x00 mem[0x20000292]=0x00 mem[0x20000293]=0x00 (**cverif-false-alarm**, weak-callbacks)
- `drbg_random8` at 0x803c4c4: binary executes `dmb` where the source is calling __atomic_test_and_set (**cverif-false-alarm**, atomics)
- `HAL_PCD_MspInit` at 0x803d314: binary reads 4 byte(s) of the peripheral register at 0x580244e0 (instruction at 0x803d32c) where the source makes no such access (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_MspDeInit` at 0x803d4dc: binary reads 4 byte(s) of the peripheral register at 0x580244d8 (instruction at 0x803d4e6) where the source makes no such access (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_SetupStageCallback` at 0x803d520: binary calls USBD_LL_StallEP, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_DataOutStageCallback` at 0x803d53c: binary calls <indirect call>, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_DataInStageCallback` at 0x803d550: memory at return: 1-byte value stored at 0x2000676a: source gives 0x0, binary gives 0x1 for r0=0x81d mem[0x14]=0x00 mem[0x15]=0x00 mem[0x16]=0x00 mem[0x17]=0x00 mem[0x7b9]=0x00 mem[0x7ba]=0x00 mem[0x7bb]=0x00 mem[0x7bc]=0x00 (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_SOFCallback` at 0x803d574: binary calls <indirect call>, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_ResetCallback` at 0x803d57c: binary calls USBD_LL_OpenEP, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_SuspendCallback` at 0x803d59c: memory at return: 1-byte value stored at (mem0.32[(r0 + 1028)] + 629): source gives 0x40, binary gives 0x0 for r0=0x1404402 mem[0x14042b5]=0x00 mem[0x14042b6]=0x40 mem[0x1404806]=0x41 mem[0x1404807]=0x40 mem[0x1404808]=0x40 mem[0x1404809]=0x01 mem[0x20000028]=0x2c mem[0x20000029]=0x01 (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_ResumeCallback` at 0x803d5b4: memory at return: 1-byte value stored at (mem0.32[(r0 + 1028)] + 628): source gives 0x7f, binary gives 0x80 for r0=0x80808465 mem[0x20000028]=0x2c mem[0x20000029]=0x01 mem[0x2000002a]=0x00 mem[0x2000002b]=0x00 mem[0x20000290]=0x00 mem[0x20000291]=0x00 mem[0x20000292]=0x00 mem[0x20000293]=0x00 (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_ConnectCallback` at 0x803d5cc: memory at return: 1-byte value stored at 0x2000676b: source gives 0x0, binary gives 0x1 for r0=0x80000006 mem[0x20000028]=0x54 mem[0x20000029]=0x01 mem[0x2000002a]=0x00 mem[0x2000002b]=0x00 mem[0x20000290]=0x00 mem[0x20000291]=0x00 mem[0x20000292]=0x00 mem[0x20000293]=0x00 (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_DisconnectCallback` at 0x803d5e4: binary calls <indirect call>, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_SPI_RxCpltCallback` at 0x803e298: binary writes 4 byte(s) of the peripheral register at 0x58022818 (instruction at 0x8032fb6) where the source makes no such access (**cverif-false-alarm**, weak-callbacks)
- `HAL_SPI_TxCpltCallback` at 0x803e2f8: memory at return: 4-byte value stored at 0x2000ac18: source gives 0x80000000, binary gives 0x0 for r0=0x80000006 mem[0x20000028]=0x50 mem[0x20000029]=0x01 mem[0x2000002a]=0x00 mem[0x2000002b]=0x00 mem[0x20000290]=0x00 mem[0x20000291]=0x00 mem[0x20000292]=0x00 mem[0x20000293]=0x00 (**cverif-false-alarm**, weak-callbacks)
- `HAL_SPI_ErrorCallback` at 0x803e31c: binary calls lcd_cover_background_hide, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_SPI_AbortCpltCallback` at 0x803e340: memory at return: 4-byte value stored at 0x2000ac14: source gives 0x1, binary gives 0x0 for r0=0x80000006 mem[0x20000028]=0x50 mem[0x20000029]=0x01 mem[0x2000002a]=0x00 mem[0x2000002b]=0x00 mem[0x20000290]=0x00 mem[0x20000291]=0x00 mem[0x20000292]=0x00 mem[0x20000293]=0x00 (**cverif-false-alarm**, weak-callbacks)
- `HAL_UART_RxCpltCallback` at 0x803ed0c: binary calls usart_rx_dma_process, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_UART_RxHalfCpltCallback` at 0x803ed10: binary calls usart_rx_dma_process, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_UART_TxCpltCallback` at 0x803ed14: memory at return: 1-byte value stored at 0x2000af9c: source gives 0x0, binary gives 0x1 for r0=0x80000006 mem[0x20000028]=0x54 mem[0x20000029]=0x01 mem[0x2000002a]=0x00 mem[0x2000002b]=0x00 mem[0x20000290]=0x00 mem[0x20000291]=0x00 mem[0x20000292]=0x00 mem[0x20000293]=0x00 (**cverif-false-alarm**, weak-callbacks)
- `f_open` at 0x8041e3c: binary calls lcd_cover_background_hide, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `HAL_DCMI_FrameEventCallback` at 0x8044724: memory at return: 1-byte value stored at 0x2000c030: source gives 0x0, binary gives 0x1 for r0=0x80000006 mem[0x20000028]=0x54 mem[0x20000029]=0x01 mem[0x2000002a]=0x00 mem[0x2000002b]=0x00 mem[0x20000290]=0x00 mem[0x20000291]=0x00 mem[0x20000292]=0x00 mem[0x20000293]=0x00 (**cverif-false-alarm**, weak-callbacks)
- `HAL_GPIO_EXTI_Callback` at 0x8044db8: binary calls spi_cs_irq_handler, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `emmc_fs_path_type` at 0x8047150: binary calls lcd_cover_background_hide, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `emmc_fs_path_info` at 0x80471c4: binary calls lcd_cover_background_hide, which the source does not call at this point (**cverif-false-alarm**, canary-alias)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/onekey-core.ct` (18 marks placed; 41 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 6 bounded, 5 inconclusive, 21 proved, 1 unsupported, 63 violation.

- `random32`: not constant time (**declassified-by-design**, ct-rejection-sampling)
- `rng_read`: the condition of the branch `beq 0x803c66a` depends on secrets (embed/trezorhal/rng.c:41) (**declassified-by-design**, ct-rejection-sampling)
- `rng_get`: the condition of the branch `bne 0x803c698` depends on secrets (embed/trezorhal/rng.c:51) (**declassified-by-design**, ct-rejection-sampling)
- `memzero`: argument 1 of the call to explicit_bzero points to secret memory, and explicit_bzero is not known to be constant time (vendor/trezor-crypto/memzero.c:55) (**cverif-false-alarm**, ct-memzero)
- `__assert_func`: not constant time (**cverif-false-alarm**, ct-public-memory)
- `bn_cmov`: the condition of the branch `beq 0x80246c4` depends on secrets (vendor/trezor-crypto/bignum.c:275) (**timing-leak**, ct-assert-branch)
- `bn_cnegate`: the condition of the branch `beq 0x8024be2` depends on secrets (vendor/trezor-crypto/bignum.c:295) (**timing-leak**, ct-assert-branch)
- `bn_mult_k`: the condition of the branch `bls 0x8024930` depends on secrets (vendor/trezor-crypto/bignum.c:497) (**cverif-false-alarm**, ct-public-memory)
- `bn_mod`: not constant time (**timing-leak**, ct-assert-branch)
- `bn_multiply`: not constant time (**timing-leak**, ct-table-index)
- `bn_fast_mod`: `umull r5, r8, r7, r5` gets an operand that depends on secrets; on the Cortex-M4 or M7 (the binary records only ARMv7E-M; --cpu says which) it takes a number of cycles that nothing documents as fixed (vendor/trezor-crypto/bignum.c:759) (**cverif-false-alarm**, ct-umull-m7)
- `bn_power_mod`: the condition of the branch `bpl 0x8024998` depends on secrets (vendor/trezor-crypto/bignum.c:826) (**cverif-false-alarm**, ct-public-memory)
- `bn_sqrt`: the condition of the branch `beq 0x8024c68` depends on secrets (vendor/trezor-crypto/bignum.c:861) (**cverif-false-alarm**, ct-public-memory)
- `bn_addmod`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `bn_subi`: the condition of the branch `bhi 0x8024af6` depends on secrets (vendor/trezor-crypto/bignum.c:1464) (**cverif-false-alarm**, ct-public-memory)
- `bn_multiply_long`: the address of a 4-byte load depends on secrets (vendor/trezor-crypto/bignum.c:538) (**timing-leak**, ct-table-index)
- `bn_multiply_reduce_step`: `umull r3, r10, r4, r3` gets an operand that depends on secrets; on the Cortex-M4 or M7 (the binary records only ARMv7E-M; --cpu says which) it takes a number of cycles that nothing documents as fixed (vendor/trezor-crypto/bignum.c:617) (**cverif-false-alarm**, ct-umull-m7)
- `bn_multiply_reduce`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `point_add`: the condition of the branch `cbnz r0, 0x802516e` depends on secrets (vendor/trezor-crypto/ecdsa.c:48) (**cverif-false-alarm**, ct-public-memory)
- `point_double`: the condition of the branch `cbnz r0, 0x8024f74` depends on secrets (vendor/trezor-crypto/ecdsa.c:94) (**cverif-false-alarm**, ct-public-memory)
- `point_multiply`: the condition of the branch `beq 0x802582c` depends on secrets (vendor/trezor-crypto/ecdsa.c:413) (**declassified-by-design**, ct-key-range-check)
- `point_is_infinity`: the condition of the branch `cbz r0, 0x8024f30` depends on secrets (vendor/trezor-crypto/ecdsa.c:144) (**cverif-false-alarm**, ct-public-memory)
- `point_is_equal`: the condition of the branch `cbz r0, 0x80250da` depends on secrets (vendor/trezor-crypto/ecdsa.c:149) (**cverif-false-alarm**, ct-public-memory)
- `point_is_negative_of`: the condition of the branch `cbnz r0, 0x80250ec` depends on secrets (vendor/trezor-crypto/ecdsa.c:156) (**cverif-false-alarm**, ct-public-memory)
- `scalar_multiply`: not constant time (**declassified-by-design**, ct-key-range-check)
- `ecdh_multiply`: the condition of the branch `beq 0x8025c0c` depends on secrets (vendor/trezor-crypto/ecdsa.c:638) (**cverif-false-alarm**, ct-public-memory)
- `uncompress_coords`: the condition of the branch `bpl 0x8025a6a` depends on secrets (vendor/trezor-crypto/ecdsa.c:941) (**cverif-false-alarm**, ct-public-memory)
- `ecdsa_get_public_key65`: the condition of the branch `cbz r0, 0x80259ba` depends on secrets (vendor/trezor-crypto/ecdsa.c:816) (**declassified-by-design**, ct-key-range-check)
- `ecdsa_read_pubkey`: not constant time (**cverif-false-alarm**, ct-public-memory)
- `ecdsa_validate_pubkey`: the condition of the branch `cbz r0, 0x8025a98` depends on secrets (vendor/trezor-crypto/ecdsa.c:974) (**cverif-false-alarm**, ct-public-memory)
- `generate_k_random`: the condition of the branch `bne 0x8024ec0` depends on secrets (vendor/trezor-crypto/ecdsa.c:181) (**declassified-by-design**, ct-rejection-sampling)
- `curve_to_jacobian`: not constant time (**declassified-by-design**, ct-rejection-sampling)
- `jacobian_to_curve`: not constant time (**timing-leak**, ct-assert-branch)
- `point_jacobian_add`: the condition of the branch `bls 0x80253c2` depends on secrets (vendor/trezor-crypto/ecdsa.c:227) (**cverif-false-alarm**, ct-public-memory)
- `point_jacobian_double`: the condition of the branch `bls 0x802560c` depends on secrets (vendor/trezor-crypto/ecdsa.c:341) (**cverif-false-alarm**, ct-public-memory)
- `aes_encrypt_key128`: the address of a 4-byte load depends on secrets (vendor/trezor-crypto/aes/aeskey.c:91) (**timing-leak**, ct-aes-sbox)
- `aes_ecb_decrypt`: the condition of the branch `beq 0x802686c` depends on secrets (vendor/trezor-crypto/aes/aes_modes.c:203) (**declassified-by-design**, ct-se-wire)
- `aes_cbc_encrypt`: the condition of the branch `bne 0x802689a` depends on secrets (vendor/trezor-crypto/aes/aes_modes.c:330) (**spec-too-broad**, ct-aes-key-length)
- `aes_cbc_decrypt`: the condition of the branch `beq 0x8026a08` depends on secrets (vendor/trezor-crypto/aes/aes_modes.c:363) (**declassified-by-design**, ct-se-wire)
- `__fatal_error`: the call to lcd_cover_background_hide may read secrets from memory (stored there by this function, or by a call it gave secrets to), and lcd_cover_background_hide is not checked as constant time for that (embed/trezorhal/common.c:68) (**cverif-false-alarm**, ct-public-memory)
- `HAL_I2C_Mem_Write`: the address of a 1-byte load depends on secrets (vendor/micropython/lib/stm32lib/STM32H7xx_HAL_Driver/Src/stm32h7xx_hal_i2c.c:2287) (**cverif-false-alarm**, ct-public-memory)
- `HAL_I2C_Mem_Read`: the address of a 1-byte load depends on secrets (vendor/micropython/lib/stm32lib/STM32H7xx_HAL_Driver/Src/stm32h7xx_hal_i2c.c:2422) (**cverif-false-alarm**, ct-public-memory)
- `display_clear`: the call to fb_fill_rect may read secrets from memory (stored there by this function, or by a call it gave secrets to), and fb_fill_rect is not checked as constant time for that (embed/extmod/modtrezorui/display.c:171) (**cverif-false-alarm**, ct-public-memory)
- `display_bar`: the call to fb_fill_rect may read secrets from memory (stored there by this function, or by a call it gave secrets to), and fb_fill_rect is not checked as constant time for that (embed/extmod/modtrezorui/display.c:175) (**cverif-false-alarm**, ct-public-memory)
- `display_image`: argument 1 of the call to display_set_window depends on secrets (embed/extmod/modtrezorui/display.c:354) (**cverif-false-alarm**, ct-public-memory)
- `display_text`: not constant time (**cverif-false-alarm**, ct-public-memory)
- `display_text_printf`: the call to strchr may read secrets from memory (stored there by this function, or by a call it gave secrets to), and strchr is not checked as constant time for that (embed/extmod/modtrezorui/display.c:978) (**cverif-false-alarm**, ct-public-memory)
- `get_glyph`: the condition of the branch `bhi 0x802979c` depends on secrets (embed/extmod/modtrezorui/display.c:752) (**cverif-false-alarm**, ct-public-memory)
- `display_text_render`: the condition of the branch `bge 0x802988e` depends on secrets (embed/extmod/modtrezorui/display.c:853) (**cverif-false-alarm**, ct-public-memory)
- `thd89_transmit_ex`: the condition of the branch `cbz r0, 0x8043216` depends on secrets (embed/trezorhal/thd89.c:549) (**declassified-by-design**, ct-se-wire)
- `se_random_encrypted_ex`: the condition of the branch `beq 0x8043a9a` depends on secrets (embed/trezorhal/se_thd89.c:317) (**declassified-by-design**, ct-se-wire)
- `touch_read`: the condition of the branch `cbz r0, 0x8044e30` depends on secrets (embed/trezorhal/touch.c:61) (**cverif-false-alarm**, ct-public-memory)
- `touch_click`: the condition of the branch `cbz r0, 0x8044e8c` depends on secrets (embed/trezorhal/touch.c:45) (**cverif-false-alarm**, ct-public-memory)
- `dwt_delay_ms`: `udiv r4, r1, r7` gets an operand that depends on secrets; on the Cortex-M4 or M7 (the binary records only ARMv7E-M; --cpu says which) it takes a number of cycles that nothing documents as fixed (embed/trezorhal/systick.c:117) (**cverif-false-alarm**, ct-public-memory)
- `I2C_RequestMemoryWrite`: the address of a 4-byte load depends on secrets (vendor/micropython/lib/stm32lib/STM32H7xx_HAL_Driver/Src/stm32h7xx_hal_i2c.c:6341) (**cverif-false-alarm**, ct-public-memory)
- `I2C_RequestMemoryRead`: the address of a 4-byte load depends on secrets (vendor/micropython/lib/stm32lib/STM32H7xx_HAL_Driver/Src/stm32h7xx_hal_i2c.c:6341) (**cverif-false-alarm**, ct-public-memory)
- `i2c_master_send`: the address of a 1-byte load depends on secrets (embed/trezorhal/thd89.c:288) (**cverif-false-alarm**, ct-public-memory)
- `i2c_master_recive`: the address of a 1-byte load depends on secrets (embed/trezorhal/thd89.c:420) (**cverif-false-alarm**, ct-public-memory)
- `cal_mac`: the condition of the branch `beq 0x8043784` depends on secrets (embed/trezorhal/se_thd89.c:139) (**declassified-by-design**, ct-se-wire)
- `se_transmit_mac_ex`: the condition of the branch `cbnz r0, 0x8043b3c` depends on secrets (embed/trezorhal/se_thd89.c:168) (**declassified-by-design**, ct-se-wire)
- `gt911_read_location`: the condition of the branch `cbnz r3, 0x8044996` depends on secrets (embed/trezorhal/gt911.c:82) (**cverif-false-alarm**, ct-public-memory)
- `gt911_read`: the condition of the branch `cbz r0, 0x80448f4` depends on secrets (embed/trezorhal/gt911.c:59) (**cverif-false-alarm**, ct-public-memory)
- `gt911_write`: the condition of the branch `cbz r0, 0x804493c` depends on secrets (embed/trezorhal/gt911.c:66) (**cverif-false-alarm**, ct-public-memory)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://github.com/OneKeyHQ/firmware-pro/releases/download/bootloader-v2.8.4/pro.bootloader.2.8.4-Stable-0420-3542e8c.signed.bin`, sha256 `25b8dbd2657ca46228e72ce8c25bb3097d184a08ecae1bad78cb508fc475e559` |
| header | the signed header's code hashes match the code |
| source | https://github.com/OneKeyHQ/firmware-pro.git, tag `bootloader-v2.8.4`, commit `3542e8c46029f1407ef1df8fa12da2502151b31b` (the commit the vendor's release metadata names) |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `688498f607714c78077e66868205264e7504e39af0754c3ab550bb911283f9a6`) |
| bundle | 135 translation units linked into the firmware; relink with a map identical; 47 linked inputs without source (toolchain libraries) |
| toolchain | arm-none-eabi-gcc (Arm GNU Toolchain 12.2.Rel1 (Build arm-12.24)) 12.2.1 20221205; GNU assembler (Arm GNU Toolchain 12.2.Rel1 (Build arm-12.24)) 2.39.0.20221210 |
| extract | code at 0x8020400, 261120 bytes; every published byte is in a section of the ELF verified (except 8 bytes of erased flash) |
| verify | cverif on the published bytes, 1 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link map. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | header | initialised data | other | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| C | 160826 | 0 | 0 | 164 | 0 | 91598 | 252588 | 96.4% |
| toolchain libraries (newlib, libgcc) | 4078 | 0 | 0 | 80 | 8 | 165 | 4331 | 1.7% |
| linker fill | 0 | 3160 | 0 | 0 | 0 | 0 | 3160 | 1.2% |
| assembly | 1040 | 0 | 1016 | 0 | 0 | 0 | 2056 | 0.8% |
| total |  |  |  |  |  |  | 262135 | |
