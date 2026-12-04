# trezor/t3t1boot 2.1.16

Verified on 2026-12-04 with cverif 0.1.1.

## Result

| | |
|---|---|
| functions | 114 proved, 32 bounded, 102 mismatch, 5 inconclusive, 5 unsupported |
| code bytes proved | 11568 of 124928 (9.3%) |
| source statements and branches proved | 1211 of 4509 (26.9%) |
| initialised data | 67 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm. Analysis: [findings.md](findings.md).

Verdicts: 102 cverif-false-alarm.

- `display_fade` at 0xc01066c: binary calls backlight_get where the source is calling display_get_backlight (**cverif-false-alarm**, thunk-c)
- `cstr_append_int32` at 0xc010b2c: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `cstr_append_uint32_hex` at 0xc010ba8: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `compute_pubkey` at 0xc010bf4: binary calls _ZN17compiler_builtins3mem6memcpy17h6c519bc4e7ee9b69E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `get_image_fingerprint` at 0xc010cf4: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `check_image_header_sig` at 0xc010d50: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `read_vendor_header` at 0xc010dc0: binary calls _ZN17compiler_builtins3mem6memcpy17h6c519bc4e7ee9b69E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `check_vendor_header_sig` at 0xc010efc: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `vendor_header_hash` at 0xc010fb0: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `check_single_hash` at 0xc011004: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE where the source is calling hash_processor_sha256_calc (**cverif-false-alarm**, thunk-compiler-builtins)
- `erase_areas` at 0xc011164: binary calls flash_sector_size where the source is calling mpu_get_mode (**cverif-false-alarm**, erase-areas)
- `ECRYPT_encrypt_bytes` at 0xc011a18: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `curve25519_contract` at 0xc012d40: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `ed25519_hram` at 0xc0132d8: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-compiler-builtins)
- `ed25519_sign_open` at 0xc013340: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `ed25519_cosi_combine_publickeys` at 0xc013430: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `ge25519_double_p1p1` at 0xc0135cc: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `ge25519_pnielsadd_p1p1` at 0xc013684: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `ge25519_double` at 0xc0137a4: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `ge25519_pnielsadd` at 0xc0137ec: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `expand256_modm` at 0xc0143c4: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE where the source is calling memcpy (**cverif-false-alarm**, thunk-compiler-builtins)
- `memzero` at 0xc014766: binary calls bzero where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-c)
- `sha256_Init` at 0xc0147b8: binary calls _ZN17compiler_builtins3mem6memcpy17h6c519bc4e7ee9b69E where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-compiler-builtins)
- `sha256_Update` at 0xc0149a8: binary calls _ZN17compiler_builtins3mem6memcpy17h6c519bc4e7ee9b69E where the source is calling memcpy (**cverif-false-alarm**, thunk-compiler-builtins)
- `sha256_Final` at 0xc014a96: binary calls bzero where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-c)
- `sha512_Init` at 0xc014b36: binary calls _ZN17compiler_builtins3mem6memcpy17h6c519bc4e7ee9b69E where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-compiler-builtins)
- `sha512_Update` at 0xc015020: binary calls _ZN17compiler_builtins3mem6memcpy17h6c519bc4e7ee9b69E where the source is calling memcpy (**cverif-false-alarm**, thunk-compiler-builtins)
- `sha512_Final` at 0xc01517a: binary calls bzero where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-c)
- `ui_screen_intro` at 0xc0152e4: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `ui_screen_install_confirm` at 0xc015338: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `real_jump_to_firmware` at 0xc015448: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE where the source is calling systask_exit_fatal (**cverif-false-alarm**, thunk-compiler-builtins)
- `reboot_with_fade` at 0xc01560c: binary calls backlight_get where the source is calling display_get_backlight (**cverif-false-alarm**, thunk-c)
- `main` at 0xc015620: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE where the source is calling rng_fill_buffer (**cverif-false-alarm**, thunk-compiler-builtins)
- `workflow_wipe_device` at 0xc01609c: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `workflow_menu` at 0xc016218: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `handle_wait_for_host` at 0xc0162c8: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE where the source is calling screen_connect (**cverif-false-alarm**, thunk-compiler-builtins)
- `workflow_bootloader` at 0xc016360: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `workflow_empty_device` at 0xc0163f4: binary calls mpu_reconfig where the source is calling mpu_restore (**cverif-false-alarm**, thunk-c)
- `workflow_auto_update` at 0xc0164a8: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE where the source is calling screen_connect (**cverif-false-alarm**, thunk-compiler-builtins)
- `bootloader_process_comm` at 0xc016528: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `workflow_ifaces_init` at 0xc0165f6: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `read` at 0xc01666c: binary calls _ZN17compiler_builtins3mem6memcpy17h6c519bc4e7ee9b69E where the source is calling memcpy (**cverif-false-alarm**, thunk-compiler-builtins)
- `write` at 0xc0166c8: binary calls _ZN17compiler_builtins3mem6memcpy17h6c519bc4e7ee9b69E where the source is calling memcpy (**cverif-false-alarm**, thunk-compiler-builtins)
- `codec_send_msg` at 0xc01676c: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-compiler-builtins)
- `codec_recv_message` at 0xc016844: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `usb_iface_init` at 0xc016920: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE where the source is calling usb_start (**cverif-false-alarm**, thunk-compiler-builtins)
- `usb_iface_deinit` at 0xc0169bc: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE where the source is calling usb_stop (**cverif-false-alarm**, thunk-compiler-builtins)
- `send_user_abort` at 0xc016a30: binary calls _ZN17compiler_builtins3mem6memcpy17h6c519bc4e7ee9b69E where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-compiler-builtins)
- `send_msg_failure` at 0xc016aa4: binary calls _ZN17compiler_builtins3mem6memcpy17h6c519bc4e7ee9b69E where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-compiler-builtins)
- `send_msg_success` at 0xc016b18: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE where the source is calling explicit_bzero (**cverif-false-alarm**, thunk-compiler-builtins)
- `recv_msg_initialize` at 0xc016d28: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `recv_msg_get_features` at 0xc016d7c: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `recv_msg_wipe_device` at 0xc016dd0: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `recv_msg_ping` at 0xc016e24: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `recv_msg_firmware_erase` at 0xc016e88: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `send_msg_request_firmware` at 0xc016ee0: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE where the source is calling systask_exit_fatal (**cverif-false-alarm**, thunk-compiler-builtins)
- `recv_msg_firmware_upload` at 0xc016f1c: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `protob_init` at 0xc016fc0: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `check_vendor_header_lock` at 0xc017000: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E where the source is calling systask_exit_fatal (**cverif-false-alarm**, thunk-compiler-builtins)
- `fw_check` at 0xc017078: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `ensure_bootloader_min_version` at 0xc01717c: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E where the source is calling systask_exit_fatal (**cverif-false-alarm**, thunk-compiler-builtins)
- `check_firmware_min_version` at 0xc0171e4: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E where the source is calling systask_exit_fatal (**cverif-false-alarm**, thunk-compiler-builtins)
- `ensure_firmware_min_version` at 0xc017240: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E where the source is calling systask_exit_fatal (**cverif-false-alarm**, thunk-compiler-builtins)
- `workflow_unlock_bootloader` at 0xc0172a8: binary calls mpu_reconfig where the source is calling mpu_restore (**cverif-false-alarm**, thunk-c)
- `pb_field_iter_begin` at 0xc017426: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `pb_decode_varint32_eof` at 0xc017674: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `pb_read` at 0xc017738: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `pb_decode_varint` at 0xc0177d8: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `pb_decode_tag` at 0xc017864: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `pb_skip_field` at 0xc0178ac: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `pb_make_string_substream` at 0xc017958: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `pb_decode_bool` at 0xc0179dc: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `pb_decode_svarint` at 0xc017a18: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `pb_decode_fixed32` at 0xc017a64: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `pb_decode_fixed64` at 0xc017a9c: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `decode_basic_field` at 0xc017ad8: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `decode_field` at 0xc017e5c: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `pb_message_set_to_defaults` at 0xc0180ac: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `pb_decode_inner` at 0xc0181ec: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `pb_decode_ex` at 0xc018444: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `pb_check_proto3_default_value` at 0xc0184bc: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `pb_encode_varint` at 0xc0185f4: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `pb_encode_fixed32` at 0xc0186ac: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `pb_encode_fixed64` at 0xc0186e0: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `pb_encode_submessage` at 0xc01879c: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `encode_field` at 0xc018a24: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `pb_encode` at 0xc018b74: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `monoctr_write` at 0xc01bbec: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `rdi_handler` at 0xc01bd48: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E where the source is calling systask_exit_fatal (**cverif-false-alarm**, thunk-compiler-builtins)
- `random_delays_init` at 0xc01bdd8: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE where the source is calling rng_fill_buffer (**cverif-false-alarm**, thunk-compiler-builtins)
- `system_exit_error` at 0xc01e618: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E where the source is calling strlen (**cverif-false-alarm**, thunk-compiler-builtins)
- `system_exit_fatal` at 0xc01e65a: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E where the source is calling strlen (**cverif-false-alarm**, thunk-compiler-builtins)
- `on_task_created` at 0xc021fc8: binary calls _ZN17compiler_builtins3mem6memset17h5d7a1df5f6c1e40bE where the source is calling systick_ms (**cverif-false-alarm**, thunk-compiler-builtins)
- `on_event_poll` at 0xc021fe8: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `flash_area_write_quadword` at 0xc022a90: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E where the source is calling flash_write_quadword (**cverif-false-alarm**, thunk-compiler-builtins)
- `flash_area_write_burst` at 0xc022ae8: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E where the source is calling flash_write_burst (**cverif-false-alarm**, thunk-compiler-builtins)
- `flash_area_write_block` at 0xc022b40: binary calls flash_write_quadword where the source is calling flash_write_block (**cverif-false-alarm**, thunk-c)
- `flash_area_write_data_padded` at 0xc022ba0: binary calls _ZN17compiler_builtins3mem6strlen17hc39c086e22025461E, which the source does not call at this point (**cverif-false-alarm**, thunk-compiler-builtins)
- `__aeabi_memcpy` at 0xc029b0e: memory at return: 1-byte value stored at r0: source gives 0x1, binary gives 0x0 for r0=0xffffffff r1=0x46281088 r2=0x1 mem[0x46281088]=0x01 mem[0xffffffff]=0x00 (**cverif-false-alarm**, aeabi-mem)
- `__aeabi_memcpy4` at 0xc029b32: memory at return: 1-byte value stored at r0: source gives 0x1, binary gives 0x0 for r0=0xffffffff r1=0x46281088 r2=0x1 mem[0x46281088]=0x01 mem[0xffffffff]=0x00 (**cverif-false-alarm**, aeabi-mem)
- `__aeabi_memclr` at 0xc029b70: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0x10 for r0=0xffffffff r1=0x1 mem[0xffffffff]=0x10 (**cverif-false-alarm**, aeabi-mem)
- `__aeabi_memclr4` at 0xc029b8a: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0x10 for r0=0xffffffff r1=0x1 mem[0xffffffff]=0x10 (**cverif-false-alarm**, aeabi-mem)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/trezor-storage.ct` (4 marks placed; 59 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 2 bounded, 1 inconclusive, 1 proved.


## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://data.trezor.io/bootloader/t3t1/bootloader-t3t1-2.1.16.bin`, sha256 `9e276650572519ce1524858527270e95eafa9fbf75773604e5977b8d776c3fb8` |
| header | the signed header's code hashes match the code |
| source | https://github.com/trezor/trezor-firmware.git, tag `core/bl2.1.16`, commit `764df17ae7827be6dfb19e545f2faa6685e96773` |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `c4c7acc56d15f43c7e61063d6a951212bb5cd50bcc31cb775988c4cdfb94b0f3`) |
| bundle | 166 translation units linked into the firmware; relink with a map identical; 15 linked inputs without source (toolchain libraries) |
| toolchain | arm-none-eabi-gcc (Arm GNU Toolchain 13.3.Rel1 (Build arm-13.24)) 13.3.1 20240614 |
| extract | code at 0xc010400, 129024 bytes; every published byte is in a section of the ELF verified |
| verify | cverif on the published bytes, 1 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link map. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | header | initialised data | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|---:|
| C | 75510 | 0 | 0 | 418 | 6126 | 82054 | 63.1% |
| Rust | 28166 | 0 | 0 | 4 | 17531 | 45701 | 35.1% |
| assembly | 624 | 0 | 1024 | 0 | 0 | 1648 | 1.3% |
| linker fill | 0 | 394 | 0 | 0 | 0 | 394 | 0.3% |
| toolchain libraries (newlib, libgcc) | 170 | 0 | 0 | 80 | 0 | 250 | 0.2% |
| total |  |  |  |  |  | 130047 | |
