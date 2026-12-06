# onekey/pro 4.21.0

Verified on 2026-12-06 with cverif 0.1.5.

## Result

| | |
|---|---|
| functions | 4187 proved, 961 bounded, 67 mismatch, 15 inconclusive, 30 unsupported |
| code bytes proved | 966322 of 1455751 (66.4%) |
| source statements and branches proved | 39636 of 74927 (52.9%) |
| initialised data | 3699 objects compared, 1 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 51 cverif-false-alarm, 2 real-difference, 14 unspecified-behaviour.

- `mod_trezorcrypto_monero_sc_mulsub_into` at 0x8069b78: binary calls memcpy where the source is calling nlr_jump (**cverif-false-alarm**, wrapping-objects)
- `mnemonic_to_seed` at 0x8071c3c: argument 2 of call #3 to memcpy: source gives 0x80000006, binary gives 0x81447f7 for r0=0x80000018 r1=0x80000006 r2=0x80000002 r3=0x80000000 ret0:strlen=0x40000000 ret1:strnlen=0x72c04204 mem[0x20000014]=0x06 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x00 mem[0x200005d1]=0x40 mem[0x200005d2]=0xf0 mem[0x200005d3]=0x7f (**cverif-false-alarm**, memory-builtin-calls)
- `curve25519_scalarmult_basepoint` at 0x807d7e8: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 345)[31:4]) + 208): source gives 0xfe001804, binary gives 0x0 for r0=0x0 r1=0xe22ffff4 mem[0x20000014]=0x05 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x08 mem[0x200005d1]=0x00 mem[0x200005d2]=0x00 mem[0x200005d3]=0x00 (**cverif-false-alarm**, realigned-locals)
- `shamir_interpolate` at 0x8084770: argument 1 of call #1 to memset: source passes the address of shamir_interpolate.<alloca>#1@1~0, binary passes a stack address outside its frame (**cverif-false-alarm**, memory-builtin-calls)
- `scp11_get_mutual_auth_data` at 0x808e604: binary calls memcpy, which the source does not call at this point (**cverif-false-alarm**, memory-builtin-calls)
- `interpolate_color` at 0x8090290: return value: source gives 0xdaf4, binary gives 0xfcf4 for mem[0x20000014]=0x06 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x4b mem[0x200005d1]=0xde mem[0x200005d2]=0x5f mem[0x200005d3]=0x7a (**cverif-false-alarm**, static-specialised)
- `mp_to_ptr` at 0x8093f3c: return value: source gives 0x60000, binary gives 0x40000 for r0=0x8 ret0:<indirect call>=0x0 mem[0x8]=0xbc mem[0x8]=0xec mem[0x9]=0x7f mem[0x9]=0xff mem[0xa]=0x41 mem[0xa]=0xff mem[0xb]=0x4b mem[0xb]=0x5f (**unspecified-behaviour**, mp-to-ptr-overread)
- `mp_funcptr_wait_cb` at 0x809424c: argument 1 of call #2 to <indirect call>: source gives 0x5000000, binary gives 0x4000000 for r1=0xf9effeb0 r2=0xbfffffbe ret0:<indirect call>=0x0 mem[0xc]=0x0d mem[0xd]=0x09 mem[0xe]=0x09 mem[0xf]=0x09 mem[0x3c]=0x05 mem[0x3d]=0x05 mem[0x3e]=0x17 mem[0x3f]=0x52 (**unspecified-behaviour**, mp-to-ptr-overread)
- `mp_funcptr_wait_for_finish` at 0x8094278: argument 1 of call #2 to <indirect call>: source gives 0x5000000, binary gives 0x4000000 for r1=0xf9effeb0 r2=0xbfffffbe ret0:<indirect call>=0x0 mem[0xc]=0x0d mem[0xd]=0x09 mem[0xe]=0x09 mem[0xf]=0x09 mem[0x3c]=0x05 mem[0x3d]=0x05 mem[0x3e]=0x17 mem[0x3f]=0x52 (**unspecified-behaviour**, mp-to-ptr-overread)
- `mp_funcptr_lv_timer_cb_t` at 0x80942a4: argument 1 of call #2 to <indirect call>: source gives 0x5000000, binary gives 0x4000000 for r1=0xf9effeb0 r2=0xbfffffbe ret0:<indirect call>=0x0 mem[0xc]=0x0d mem[0xd]=0x09 mem[0xe]=0x09 mem[0xf]=0x09 mem[0x3c]=0x05 mem[0x3d]=0x05 mem[0x3e]=0x17 mem[0x3f]=0x52 (**unspecified-behaviour**, mp-to-ptr-overread)
- `mp_lv_img_cache_invalidate_src` at 0x80942d0: argument 1 of call #2 to <indirect call>: source gives 0x5000000, binary gives 0x4000000 for r1=0xf9effeb0 r2=0xbfffffbe ret0:<indirect call>=0x0 mem[0xc]=0x0d mem[0xd]=0x09 mem[0xe]=0x09 mem[0xf]=0x09 mem[0x3c]=0x05 mem[0x3d]=0x05 mem[0x3e]=0x17 mem[0x3f]=0x52 (**unspecified-behaviour**, mp-to-ptr-overread)
- `mp_funcptr_lv_async_cb_t` at 0x80942fc: argument 1 of call #2 to <indirect call>: source gives 0x5000000, binary gives 0x4000000 for r1=0xf9effeb0 r2=0xbfffffbe ret0:<indirect call>=0x0 mem[0xc]=0x0d mem[0xd]=0x09 mem[0xe]=0x09 mem[0xf]=0x09 mem[0x3c]=0x05 mem[0x3d]=0x05 mem[0x3e]=0x17 mem[0x3f]=0x52 (**unspecified-behaviour**, mp-to-ptr-overread)
- `mp_funcptr_lv_group_focus_cb_t` at 0x8094328: argument 1 of call #2 to <indirect call>: source gives 0x5000000, binary gives 0x4000000 for r1=0xf9effeb0 r2=0xbfffffbe ret0:<indirect call>=0x0 mem[0xc]=0x0d mem[0xd]=0x09 mem[0xe]=0x09 mem[0xf]=0x09 mem[0x3c]=0x05 mem[0x3d]=0x05 mem[0x3e]=0x17 mem[0x3f]=0x52 (**unspecified-behaviour**, mp-to-ptr-overread)
- `mp_funcptr_comment` at 0x8094354: argument 1 of call #2 to <indirect call>: source gives 0x5000000, binary gives 0x4000000 for r1=0xf9effeb0 r2=0xbfffffbe ret0:<indirect call>=0x0 mem[0xc]=0x0d mem[0xd]=0x09 mem[0xe]=0x09 mem[0xf]=0x09 mem[0x3c]=0x05 mem[0x3d]=0x05 mem[0x3e]=0x17 mem[0x3f]=0x52 (**unspecified-behaviour**, mp-to-ptr-overread)
- `mp_lv_anim_timeline_del` at 0x8094380: argument 1 of call #2 to <indirect call>: source gives 0x5000000, binary gives 0x4000000 for r1=0xf9effeb0 r2=0xbfffffbe ret0:<indirect call>=0x0 mem[0xc]=0x0d mem[0xd]=0x09 mem[0xe]=0x09 mem[0xf]=0x09 mem[0x3c]=0x05 mem[0x3d]=0x05 mem[0x3e]=0x17 mem[0x3f]=0x52 (**unspecified-behaviour**, mp-to-ptr-overread)
- `mp_lv_disp_draw_buf_t_attr` at 0x8099f58: binary reads 1 byte(s) of the volatile object at (mem0.32[(r0 + 4)] + 24) (instruction at 0x809a052) where the source does not (**unspecified-behaviour**, volatile-bitfield-width)
- `mp_funcptr_constructor_cb` at 0x809b514: argument 1 of call #2 to <indirect call>: source gives 0x4000000, binary gives 0x24000000 for r1=0xc4bca684 r2=0x21c63806 ret0:<indirect call>=0x0 mem[0x16844711]=0x80 mem[0x16844712]=0x9f mem[0x16844713]=0x04 mem[0x16844714]=0x04 mem[0x20000014]=0x06 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 (**unspecified-behaviour**, mp-to-ptr-overread)
- `SVC_Handler` at 0x80b3b18: line 1: `tst lr, #4`: the binary has `ldr r3, [0x80b3b48]` at 0x80b3b18 (**real-difference**, naked-canary)
- `PendSV_Handler` at 0x80b66e4: line 1: `ldr r1, pendsv_dispatch_active_ptr`: the binary has `ldr r3, [0x80b6738]` at 0x80b66e4 (**real-difference**, naked-canary)
- `mp_math_isnan` at 0x80b9424: binary returns without calling isnan (**cverif-false-alarm**, isnan-builtin)
- `complex_print` at 0x80be04c: binary calls mp_format_float where the source is calling isnan (**cverif-false-alarm**, isnan-builtin)
- `list_subscr` at 0x80c1fb8: argument 3 of call #1 to memmove: source gives 0x4, binary gives 0x0 for r0=0x32be72c8 r1=0x32be7ad4 r2=0x0 mem[0x20000014]=0x05 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x00 mem[0x200005d1]=0x00 mem[0x200005d2]=0x00 mem[0x200005d3]=0x00 (**unspecified-behaviour**, list-huge-len)
- `mp_stack_check` at 0x80cac18: binary returns without calling nlr_jump (**unspecified-behaviour**, stack-depth-check)
- `HAL_DMA_Start_IT` at 0x80cf930: binary reads 4 byte(s) of the peripheral register at 0x40020010 (instruction at 0x80cfd02) where the source makes no such access (**cverif-false-alarm**, dma-handle-in-mmio)
- `lv_gradient_calculate` at 0x8102bc8: binary loops for ever where the source does not (**unspecified-behaviour**, gradient-stops-oob)
- `f_gif_seek` at 0x810857c: return value: source gives 0x0, binary gives 0x1 for r0=0x80020 r1=0x1 r2=0x2 mem[0x80030]=0x00 mem[0x20000014]=0x05 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x00 mem[0x200005d1]=0x00 mem[0x200005d2]=0x00 (**cverif-false-alarm**, static-specialised)
- `HAL_SPI_RxCpltCallback` at 0x8113be8: binary writes 4 byte(s) of the peripheral register at 0x58022818 (instruction at 0x80d16a0) where the source makes no such access (**cverif-false-alarm**, weak-callbacks)
- `HAL_SPI_TxCpltCallback` at 0x8113c6c: memory at return: 4-byte value stored at 0x2000e510: source gives 0x80000000, binary gives 0x0 for r0=0x80000002 mem[0x20000014]=0x06 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x57 mem[0x200005d1]=0x69 mem[0x200005d2]=0x85 mem[0x200005d3]=0x21 (**cverif-false-alarm**, weak-callbacks)
- `HAL_SPI_ErrorCallback` at 0x8113cb8: binary calls lcd_cover_background_hide, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_SPI_AbortCpltCallback` at 0x8113ce8: memory at return: 4-byte value stored at 0x2000e50c: source gives 0x1, binary gives 0x0 for r0=0x80000002 mem[0x20000014]=0x06 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x57 mem[0x200005d1]=0x69 mem[0x200005d2]=0x85 mem[0x200005d3]=0x21 (**cverif-false-alarm**, weak-callbacks)
- `HAL_DCMI_FrameEventCallback` at 0x81143a4: memory at return: 1-byte value stored at 0x2000e75a: source gives 0x0, binary gives 0x1 for r0=0x80000002 mem[0x20000014]=0x06 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x57 mem[0x200005d1]=0x49 mem[0x200005d2]=0x55 mem[0x200005d3]=0x32 (**cverif-false-alarm**, weak-callbacks)
- `HAL_QSPI_CmdCpltCallback` at 0x8115420: memory at return: 1-byte value stored at 0x2000e7b3: source gives 0x0, binary gives 0x1 for r0=0x80000002 mem[0x20000014]=0x06 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x57 mem[0x200005d1]=0x07 mem[0x200005d2]=0x45 mem[0x200005d3]=0x3f (**cverif-false-alarm**, weak-callbacks)
- `HAL_QSPI_RxCpltCallback` at 0x8115458: memory at return: 1-byte value stored at 0x2000e7b2: source gives 0x0, binary gives 0x1 for r0=0x80000002 mem[0x20000014]=0x06 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x57 mem[0x200005d1]=0x07 mem[0x200005d2]=0x45 mem[0x200005d3]=0x3f (**cverif-false-alarm**, weak-callbacks)
- `HAL_QSPI_TxCpltCallback` at 0x8115490: memory at return: 1-byte value stored at 0x2000e7b1: source gives 0x0, binary gives 0x1 for r0=0x80000002 mem[0x20000014]=0x06 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x57 mem[0x200005d1]=0x07 mem[0x200005d2]=0x45 mem[0x200005d3]=0x3f (**cverif-false-alarm**, weak-callbacks)
- `HAL_QSPI_StatusMatchCallback` at 0x81154c8: memory at return: 1-byte value stored at 0x2000e7b0: source gives 0x0, binary gives 0x1 for r0=0x80000002 mem[0x20000014]=0x06 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x57 mem[0x200005d1]=0x07 mem[0x200005d2]=0x45 mem[0x200005d3]=0x3f (**cverif-false-alarm**, weak-callbacks)
- `rdi_handler` at 0x8115d08: binary returns without calling wait (**cverif-false-alarm**, inline-asm-static)
- `HAL_TIM_PeriodElapsedCallback` at 0x81164f8: memory at return: 1-byte value stored at 0x20009d74: source gives 0x1, binary gives 0x0 for r0=0xa mem[0xa]=0x00 mem[0xb]=0x08 mem[0xc]=0x00 mem[0xd]=0x40 mem[0x20000014]=0x05 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_MspInit` at 0x8117cd4: binary reads 4 byte(s) of the peripheral register at 0x580244e0 (instruction at 0x8117cf6) where the source makes no such access (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_MspDeInit` at 0x8117ec0: binary reads 4 byte(s) of the peripheral register at 0x580244d8 (instruction at 0x8117ed6) where the source makes no such access (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_SetupStageCallback` at 0x8117f28: binary calls USBD_LL_StallEP, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_DataOutStageCallback` at 0x8117f68: binary calls <indirect call>, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_DataInStageCallback` at 0x8117fa4: memory at return: 1-byte value stored at 0x2000ef9e: source gives 0x0, binary gives 0x1 for r0=0x2 mem[0x406]=0x3b mem[0x407]=0x06 mem[0x408]=0x00 mem[0x409]=0x00 mem[0x8a7]=0x00 mem[0x8a8]=0x00 mem[0x8a9]=0x00 mem[0x8aa]=0x00 (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_SOFCallback` at 0x8117fec: binary calls <indirect call>, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_ResetCallback` at 0x811801c: binary calls USBD_LL_OpenEP, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_SuspendCallback` at 0x8118060: memory at return: 1-byte value stored at (mem0.32[(r0 + 1028)] + 629): source gives 0x4, binary gives 0x3 for r0=0x40408e6 mem[0x404067a]=0x03 mem[0x404067b]=0x04 mem[0x4040cea]=0x06 mem[0x4040ceb]=0x04 mem[0x4040cec]=0x04 mem[0x4040ced]=0x04 mem[0x20000014]=0x05 mem[0x20000015]=0x00 (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_ResumeCallback` at 0x811809c: memory at return: 1-byte value stored at (mem0.32[(r0 + 1028)] + 628): source gives 0x7f, binary gives 0x80 for r0=0x80808465 mem[0x20000014]=0x05 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x80 mem[0x200005d1]=0x80 mem[0x200005d2]=0x80 mem[0x200005d3]=0x80 (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_ConnectCallback` at 0x811812c: memory at return: 1-byte value stored at 0x2000ef9f: source gives 0x0, binary gives 0x1 for r0=0x80000002 mem[0x20000014]=0x06 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x57 mem[0x200005d1]=0x49 mem[0x200005d2]=0x55 mem[0x200005d3]=0x32 (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_DisconnectCallback` at 0x8118168: binary calls <indirect call>, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `se_set_public_region` at 0x811ba98: argument 1 of call #1 to memcpy: source gives 0x2000f833, binary gives 0x2000f82f for r1=0x80000802 mem[0x20000014]=0x06 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x57 mem[0x200005d1]=0x69 mem[0x200005d2]=0x87 mem[0x200005d3]=0xa1 (**cverif-false-alarm**, memory-builtin-calls)
- `se_set_private_region` at 0x811bb80: argument 1 of call #1 to memcpy: source gives 0x2000f833, binary gives 0x2000f82f for r1=0x80000006 mem[0x20000014]=0x06 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x57 mem[0x200005d1]=0x6a mem[0x200005d2]=0xa9 mem[0x200005d3]=0x5a (**cverif-false-alarm**, memory-builtin-calls)
- `se_nem_aes256_encrypt` at 0x811cb58: argument 1 of call #1 to memcpy: source gives 0x2000f87f, binary gives 0x2000f82f for r0=0x4101205e r1=0x2000f826 r2=0x2000f816 r3=0xe0e0684e stk0:16=0x1 stk4=0x7eeaf7b7 mem[0x20000014]=0x05 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x64 mem[0x200005d1]=0x9a mem[0x200005d2]=0x75 mem[0x200005d3]=0x95 (**cverif-false-alarm**, memory-builtin-calls)
- `se_authorization_set` at 0x811cc9c: argument 2 of call #1 to memcpy: source gives 0xc060000e, binary gives 0x3fdfff5c for r1=0xc060000e r2=0x70 ret1:se_transmit_mac=0x0 mem[0x20000014]=0x06 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x57 mem[0x200005d1]=0x6a mem[0x200005d2]=0xa9 mem[0x200005d3]=0x59 (**cverif-false-alarm**, memory-builtin-calls)
- `se_set_fido2_data` at 0x811d6e8: argument 1 of call #1 to memcpy: source gives 0x2000f833, binary gives 0x2000f82f for r1=0x80000006 mem[0x20000014]=0x06 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x57 mem[0x200005d1]=0x65 mem[0x200005d2]=0xa5 mem[0x200005d3]=0x19 (**cverif-false-alarm**, memory-builtin-calls)
- `se_set_fido2_resident_credentials` at 0x811d7e8: argument 2 of call #1 to memcpy: source gives 0x98001006, binary gives 0x81b3c44 for r0=0x38 r1=0x98001006 mem[0x20000014]=0x06 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x57 mem[0x200005d1]=0x66 mem[0x200005d2]=0xa9 mem[0x200005d3]=0x1a (**cverif-false-alarm**, memory-builtin-calls)
- `HAL_UART_RxCpltCallback` at 0x811e128: binary calls usart_rx_dma_process, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_UART_RxHalfCpltCallback` at 0x811e154: binary calls usart_rx_dma_process, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_UART_TxCpltCallback` at 0x811e180: memory at return: 1-byte value stored at 0x2000fe90: source gives 0x0, binary gives 0x1 for r0=0x80000002 mem[0x20000014]=0x06 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x57 mem[0x200005d1]=0x49 mem[0x200005d2]=0x55 mem[0x200005d3]=0x32 (**cverif-false-alarm**, weak-callbacks)
- `HAL_JPEG_MspInit` at 0x8120be0: binary reads 4 byte(s) of the peripheral register at 0x580244d4 (instruction at 0x8120bfc) where the source makes no such access (**cverif-false-alarm**, weak-callbacks)
- `HAL_JPEG_GetDataCallback` at 0x8120d70: memory at return: 4-byte value stored at 0x20010910: source gives 0xffffffff, binary gives 0xbffffffe for r0=0x90000006 r1=0xbfffffff mem[0x20000014]=0x05 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x57 mem[0x200005d1]=0x66 mem[0x200005d2]=0xa9 mem[0x200005d3]=0x19 (**cverif-false-alarm**, weak-callbacks)
- `HAL_JPEG_DataReadyCallback` at 0x8120ddc: memory at return: 4-byte value stored at 0x2001090c: source gives 0x0, binary gives 0x7ffe7ffe for r0=0x200108f2 r1=0xa0010836 r2=0x800f7ffe mem[0x20000014]=0x06 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x57 mem[0x200005d1]=0x65 mem[0x200005d2]=0xa9 mem[0x200005d3]=0x25 (**cverif-false-alarm**, weak-callbacks)
- `HAL_JPEG_InfoReadyCallback` at 0x8120e44: binary calls HAL_GetTick, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_JPEG_ErrorCallback` at 0x8120e98: memory at return: 4-byte value stored at 0x2001091c: source gives 0x0, binary gives 0x1 for r0=0x80000002 mem[0x20000014]=0x06 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x57 mem[0x200005d1]=0x69 mem[0x200005d2]=0x85 mem[0x200005d3]=0x21 (**cverif-false-alarm**, weak-callbacks)
- `HAL_JPEG_DecodeCpltCallback` at 0x8120ecc: memory at return: 4-byte value stored at 0x20010920: source gives 0x0, binary gives 0x1 for r0=0x80000002 mem[0x20000014]=0x06 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 mem[0x200005d0]=0x57 mem[0x200005d1]=0x69 mem[0x200005d2]=0x85 mem[0x200005d3]=0x21 (**cverif-false-alarm**, weak-callbacks)
- `HAL_GPIO_EXTI_Callback` at 0x81211d4: binary writes 4 byte(s) of the peripheral register at 0x58020018 (instruction at 0x80d16a0) where the source makes no such access (**cverif-false-alarm**, weak-callbacks)
- `zbar_scan_y` at 0x8123c9c: binary calls abs, which the source does not call at this point (**cverif-false-alarm**, freestanding-abs)
- `qr_ihypot` at 0x812f2ac: binary calls abs, which the source does not call at this point (**cverif-false-alarm**, freestanding-abs)
- `zbar_decoder_set_config` at 0x812f8c0: memory at return: 4-byte value stored at (r0 + 116): source gives 0x1d, binary gives 0x15 for r0=0xffffff8c r3=0x0 mem[0x0]=0x1d mem[0x1]=0x00 mem[0x2]=0x00 mem[0x3]=0x00 mem[0x20000014]=0x05 mem[0x20000015]=0x00 mem[0x20000016]=0x00 mem[0x20000017]=0x00 (**cverif-false-alarm**, wrapping-objects)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/onekey-core.ct` (40 marks placed; 28 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 99 bounded, 2 inconclusive, 6 proved, 16 violation.

- `__fatal_error`: the call to lcd_cover_background_hide may read secrets from memory (stored there by this function, or by a call it gave secrets to), and lcd_cover_background_hide is not checked as constant time for that (embed/trezorhal/common.c:68) (**cverif-false-alarm**, ct-public-memory)
- `error_reset`: the call to lcd_cover_background_hide may read secrets from memory (stored there by this function, or by a call it gave secrets to), and lcd_cover_background_hide is not checked as constant time for that (embed/trezorhal/common.c:68) (**cverif-false-alarm**, ct-public-memory)
- `sha512_Update`: the condition of the branch `beq 0x8083682` depends on secrets (vendor/trezor-crypto/sha2.c:1153) (**cverif-false-alarm**, ct-public-memory)
- `point_multiply`: the condition of the branch `beq 0x8079382` depends on secrets (vendor/trezor-crypto/ecdsa.c:413) (**declassified-by-design**, ct-key-range-check)
- `session_generate_seed_percent`: the condition of the branch `cbnz r0, 0x811c320` depends on secrets (embed/trezorhal/se_thd89.c:1971) (**declassified-by-design**, ct-se-wire)
- `aes_ecb_decrypt`: the condition of the branch `beq 0x806b0d8` depends on secrets (vendor/trezor-crypto/aes/aes_modes.c:203) (**declassified-by-design**, ct-se-wire)
- `mul256_modm`: `umull r6, r7, r8, lr` gets an operand that depends on secrets; on the Cortex-M4 or M7 (the binary records only ARMv7E-M; --cpu says which) it takes a number of cycles that nothing documents as fixed (vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:200) (**cverif-false-alarm**, ct-umull-m7)
- `expand256_modm`: the call to U8TO32_LE may read secrets from memory (stored there by this function, or by a call it gave secrets to), and U8TO32_LE is not checked as constant time for that (vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:244) (**cverif-false-alarm**, ct-byte-helpers)
- `expand_raw256_modm`: argument 1 of the call to U8TO32_LE points to secret memory, and U8TO32_LE is not known to be constant time (vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:293) (**cverif-false-alarm**, ct-byte-helpers)
- `contract256_modm`: argument 2 of the call to U32TO8_LE depends on secrets (vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:326) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_ec_pubkey_serialize`: the address of a 4-byte load depends on secrets (vendor/secp256k1-zkp/src/util.h:25) (**cverif-false-alarm**, ct-public-memory)
- `secp256k1_xonly_pubkey_serialize`: the address of a 4-byte load depends on secrets (vendor/secp256k1-zkp/src/util.h:25) (**cverif-false-alarm**, ct-public-memory)
- `se_setPin_ex`: argument 1 of the call to strlen points to secret memory, and strlen is not known to be constant time (embed/trezorhal/se_thd89.c:1141) (**declassified-by-design**, ct-se-wire)
- `se_changePin_ex`: argument 1 of the call to strlen points to secret memory, and strlen is not known to be constant time (embed/trezorhal/se_thd89.c:1269) (**declassified-by-design**, ct-se-wire)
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
