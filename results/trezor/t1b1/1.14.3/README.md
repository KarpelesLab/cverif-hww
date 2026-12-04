# trezor/t1b1 1.14.3

Verified on 2026-12-05 with cverif 0.1.3.

## Result

| | |
|---|---|
| functions | 679 proved, 399 bounded, 119 mismatch, 42 inconclusive, 10 unsupported |
| code bytes proved | 282727 of 498836 (56.7%) |
| source statements and branches proved | 10889 of 25357 (42.9%) |
| initialised data | 700 objects compared, 1 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 107 cverif-false-alarm, 1 unspecified-behaviour, 11 untriaged.

- `secp256k1_memzero_explicit` at 0x8015a04: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `secp256k1_ec_pubkey_parse` at 0x80182d4: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `secp256k1_ec_pubkey_serialize` at 0x80183e4: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `secp256k1_ec_pubkey_tweak_add` at 0x80187b0: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `secp256k1_ecdsa_recoverable_signature_parse_compact` at 0x8018970: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `secp256k1_keypair_sec` at 0x8018f5c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `zkp_context_destroy` at 0x80196e4: binary executes `dmb` where the source is calling __atomic_clear (**cverif-false-alarm**, atomics)
- `zkp_context_init` at 0x8019738: binary executes `dmb` where the source is calling __atomic_clear (**cverif-false-alarm**, atomics)
- `zkp_context_acquire_writable` at 0x80197d4: binary executes `dmb` where the source is calling __atomic_test_and_set (**cverif-false-alarm**, atomics)
- `zkp_context_release_writable` at 0x801982c: binary executes `dmb` where the source is calling __atomic_clear (**cverif-false-alarm**, atomics)
- `plain_hash_function` at 0x80198b0: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `hid_control_request` at 0x8019fec: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `msg_read_common` at 0x801aa7c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `session_clearCache` at 0x801acf0: binary calls __stack_chk_fail where the source is calling explicit_bzero (**untriaged**)
- `config_get_bool` at 0x801ad40: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `config_get_string` at 0x801ada0: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `config_get_uint32` at 0x801adf0: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `config_setCoinJoinAuthorization` at 0x801b15c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `op_push` at 0x8021670: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `op_return_to_script_pubkey` at 0x8021874: binary calls __stack_chk_fail where the source is calling memcpy (**untriaged**)
- `compile_script_sig` at 0x80218c4: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `serialize_p2tr_witness` at 0x8021e80: binary calls __stack_chk_fail where the source is calling memcpy (**untriaged**)
- `tx_serialize_footer` at 0x8022670: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `tx_input_verify_nonownership` at 0x8022cd8: binary calls memcmp, which the source does not call at this point (**untriaged**)
- `layoutXPUB` at 0x802435c: call #19 to oledRefresh: local layoutXPUB.desc#3@1 lies below the stack pointer (**untriaged**)
- `layoutSignIdentity` at 0x8025258: binary calls strchr where the source is calling oledSwipeLeft (**untriaged**)
- `next_word` at 0x8026588: call #8 to explicit_bzero: local next_word.desc#0@1 lies below the stack pointer (**untriaged**)
- `recovery_word` at 0x8026874: binary calls memcpy where the source is calling strlen (**cverif-false-alarm**, strlen-reused)
- `extract_input_bip32_path` at 0x802802c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `ser_length` at 0x802c35c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `change_output_to_input_script_type` at 0x802d370: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `queue_u2f_pkt` at 0x802d994: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `ethereum_parse` at 0x802f610: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `address_write_prefix_bytes` at 0x8034274: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_copy_lower` at 0x803443c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_read_uint32` at 0x8034520: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_read_uint64` at 0x8034564: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_one` at 0x80345e0: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_cmov` at 0x8034740: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_lshift` at 0x803478c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_rshift` at 0x80347d8: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_mult_half` at 0x8034824: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_multiply_reduce_step` at 0x803491c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_fast_mod` at 0x8034a3c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_divide_base` at 0x8034bd8: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_add` at 0x8034c64: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_addi` at 0x8034cf4: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_subi` at 0x8034d34: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_subtract` at 0x8034dd4: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_long_division` at 0x8034f70: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_format` at 0x8035014: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `ecdsa_sig_from_der` at 0x8036c8c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `random_permute` at 0x803784c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `curve25519_copy` at 0x80378c0: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `curve25519_add` at 0x8037910: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `curve25519_scalar_product` at 0x8037b54: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `curve25519_neg` at 0x8037d7c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `curve25519_expand` at 0x8038950: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `reduce256_modm` at 0x8039008: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `expand256_modm` at 0x8039bcc: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `expand_raw256_modm` at 0x8039d9c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `ge25519_set_neutral` at 0x803a928: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `ed25519_cosi_combine_publickeys` at 0x803b0f4: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `curve25519_scalarmult_basepoint` at 0x803b1c4: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 337)[31:4]) + 208): source gives 0x7000227, binary gives 0x0 for r0=0x9ffdff9e r1=0x37fe2040 mem[0x20002678]=0x2b mem[0x20002679]=0x5a mem[0x2000267a]=0x01 mem[0x2000267b]=0x00 mem[0x200026f0]=0x68 mem[0x200026f1]=0x11 mem[0x200026f2]=0x08 mem[0x200026f3]=0x70 (**untriaged**)
- `ed25519_scalarmult_keccak` at 0x803ba80: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 441)[31:4]) + 160): source gives 0x8000202, binary gives 0x0 for r0=0xcbbdec01 r1=0xe83a1fe2 r2=0x7fefef22 ret5:ge25519_unpack_negative_vartime=0x0 mem[0x20002678]=0xab mem[0x20002679]=0xaa mem[0x2000267a]=0x06 mem[0x2000267b]=0x00 mem[0x200026f0]=0x00 mem[0x200026f1]=0x00 mem[0x200026f2]=0x00 mem[0x200026f3]=0x00 (**untriaged**)
- `hdnode_get_shared_key` at 0x803cfc4: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `hdnode_from_seed` at 0x803d324: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `pbkdf2_hmac_sha256_Update` at 0x803dee8: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `pbkdf2_hmac_sha512_Update` at 0x803e0b0: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `b58tobin` at 0x803e604: binary calls memset where the source is calling strlen (**cverif-false-alarm**, auto-var-init-memset)
- `b58enc` at 0x803e7e8: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `base58_encode_check` at 0x803e908: binary calls memset where the source is calling memcpy (**cverif-false-alarm**, auto-var-init-memset)
- `base58_decode_check` at 0x803e9a8: binary calls memset where the source is calling strlen (**cverif-false-alarm**, auto-var-init-memset)
- `bech32_decode` at 0x803ebc8: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `ripemd160_init` at 0x803f360: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `ripemd160_process` at 0x803f3c8: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `sha256_Init` at 0x803f524: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `sha256_Init_ex` at 0x803f57c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `sha512_Init` at 0x803fce8: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `blake256_Init` at 0x8041704: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `blake256_Update` at 0x8041788: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `blake2b_Update` at 0x8041ef0: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `blake2s_Update` at 0x804319c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `groestl512_Init` at 0x8043944: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `hasher_InitParam` at 0x8043a4c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `nem_transaction_start` at 0x8045b98: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `erase_sector` at 0x8049934: binary returns without executing `svc 0` (**untriaged**)
- `pb_read` at 0x804ac70: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `pb_decode_varint` at 0x804ad70: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `pb_skip_field` at 0x804ae44: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `pb_make_string_substream` at 0x804aef0: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `pb_close_string_substream` at 0x804af50: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `pb_decode_bool` at 0x804af98: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `pb_decode_svarint` at 0x804afd4: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `pb_decode_fixed32` at 0x804b020: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `pb_decode_fixed64` at 0x804b058: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `pb_write` at 0x804bb24: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `pb_encode_tag_for_field` at 0x804bd20: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `pb_encode_submessage` at 0x804bdec: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `pb_get_encoded_size` at 0x804c334: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `cash_decode` at 0x804c4fc: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `flash_write_byte` at 0x804cf60: binary reads 1 byte(s) of the volatile object at (r1 + mem0.32[(4*zext32(r0:16) + 134754284)]) (instruction at 0x804cf88) where the source does not (**cverif-false-alarm**, flash-readback)
- `flash_write_word` at 0x804cfc0: binary reads 4 byte(s) of the volatile object at (r1 + mem0.32[(4*zext32(r0:16) + 134754284)]) (instruction at 0x804cfee) where the source does not (**cverif-false-alarm**, flash-readback)
- `flash_write_block` at 0x804d024: binary reads 4 byte(s) of the volatile object at (r1 + mem0.32[(4*zext32(r0:16) + 134754284)]) (instruction at 0x804d054) where the source does not (**cverif-false-alarm**, flash-readback)
- `random_buffer` at 0x804e98c: binary calls memzero, which the source does not call at this point (**cverif-false-alarm**, stack-protector-misnamed)
- `svc_handler_main` at 0x804ea20: binary calls memzero, which the source does not call at this point (**cverif-false-alarm**, stack-protector-misnamed)
- `usb21_standard_get_descriptor` at 0x804ebc8: binary calls memzero, which the source does not call at this point (**cverif-false-alarm**, stack-protector-misnamed)
- `usb_standard_set_address` at 0x804ed3c: binary calls memzero, which the source does not call at this point (**cverif-false-alarm**, stack-protector-misnamed)
- `usb_standard_get_configuration` at 0x804ee58: binary calls memzero, which the source does not call at this point (**cverif-false-alarm**, stack-protector-misnamed)
- `usb_standard_get_interface` at 0x804eea8: binary calls memzero, which the source does not call at this point (**cverif-false-alarm**, stack-protector-misnamed)
- `usb_standard_device_get_status` at 0x804ef18: binary calls memzero, which the source does not call at this point (**cverif-false-alarm**, stack-protector-misnamed)
- `usb_standard_endpoint_get_status` at 0x804ef58: binary calls memzero, which the source does not call at this point (**cverif-false-alarm**, stack-protector-misnamed)
- `usb_standard_set_interface` at 0x804f018: binary calls memzero, which the source does not call at this point (**cverif-false-alarm**, stack-protector-misnamed)
- `usb_standard_get_descriptor` at 0x804f098: binary calls memzero, which the source does not call at this point (**cverif-false-alarm**, stack-protector-misnamed)
- `usb_standard_interface_get_status` at 0x804f390: binary calls memzero, which the source does not call at this point (**cverif-false-alarm**, stack-protector-misnamed)
- `usbd_register_set_config_callback` at 0x804f3d0: binary calls memzero, which the source does not call at this point (**cverif-false-alarm**, stack-protector-misnamed)
- `data2hex` at 0x804f588: binary calls memzero, which the source does not call at this point (**cverif-false-alarm**, stack-protector-misnamed)
- `webusb_control_vendor_request` at 0x804f624: argument 2 of call #2 to memcpy: source gives 0x0, binary gives 0x2422c101 for r0=0x455fc r1=0x1f262fee r2=0x1f266ff0 r3=0xcce02006 ret0:strlen=0x9 ret1:memcpy=0x80000003 stk0=0x7febafe7 mem[0x1f262fef]=0x01 mem[0x1f262ff0]=0x01 mem[0x1f262ff1]=0x00 mem[0x1f262ff2]=0x02 mem[0x1f262ff3]=0x00 mem[0x1f266ff0]=0x00 mem[0x1f266ff1]=0x00 mem[0x1f266ff2]=0x00 (**untriaged**)
- `flash_area_erase` at 0x804faa8: argument 2 of call #1 to <indirect call>: source gives 0x1, binary gives 0x0 for r0=0x10012 r1=0xa68001cc mem[0x10014]=0x00 mem[0x10015]=0x00 mem[0x10018]=0x00 mem[0x10019]=0x00 mem[0x1001c]=0x00 mem[0x1001d]=0x00 mem[0x10020]=0x00 mem[0x10021]=0x00 (**unspecified-behaviour**, flash-area-oob)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/trezor-storage.ct` (46 marks placed; 19 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 70 bounded, 1 inconclusive, 1 proved, 11 violation.

- `zkp_bip340_sign_digest`: argument 3 of the call to secp256k1_keypair_create points to secret memory, and secp256k1_keypair_create is not known to be constant time (../vendor/trezor-crypto/zkp_bip340.c:126) (**untriaged**)
- `zkp_bip340_tweak_private_key`: argument 3 of the call to secp256k1_keypair_create points to secret memory, and secp256k1_keypair_create is not known to be constant time (../vendor/trezor-crypto/zkp_bip340.c:298) (**untriaged**)
- `ecdsa_sign_digest`: not constant time (**untriaged**)
- `zkp_ecdsa_get_public_key33`: argument 3 of the call to secp256k1_ec_pubkey_create points to secret memory, and secp256k1_ec_pubkey_create is not known to be constant time (../vendor/trezor-crypto/zkp_ecdsa.c:85) (**untriaged**)
- `zkp_ecdsa_get_public_key65`: argument 3 of the call to secp256k1_ec_pubkey_create points to secret memory, and secp256k1_ec_pubkey_create is not known to be constant time (../vendor/trezor-crypto/zkp_ecdsa.c:142) (**untriaged**)
- `zkp_ecdsa_sign_digest`: argument 4 of the call to secp256k1_ecdsa_sign_recoverable points to secret memory, and secp256k1_ecdsa_sign_recoverable is not known to be constant time (../vendor/trezor-crypto/zkp_ecdsa.c:229) (**untriaged**)
- `zkp_ecdh_multiply`: argument 4 of the call to secp256k1_ecdh points to secret memory, and secp256k1_ecdh is not known to be constant time (../vendor/trezor-crypto/zkp_ecdsa.c:462) (**untriaged**)
- `aes_cbc_decrypt`: the condition of the branch `bne 0x8044942` depends on secrets (../vendor/trezor-crypto/aes/aes_modes.c:447) (**spec-too-broad**, ct-aes-cbc-status)
- `secp256k1_ecdh`: the call to <indirect call> may read secrets from memory (stored there by this function, or by a call it gave secrets to), and <indirect call> is not checked as constant time for that (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/modules/ecdh/main_impl.h:63) (**untriaged**)
- `secp256k1_ecdsa_sign_recoverable`: argument 3 of the call to <indirect call> points to secret memory, and <indirect call> is not known to be constant time (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/secp256k1.c:540) (**untriaged**)
- `secp256k1_keypair_xonly_tweak_add`: the condition of the branch `bne 0x80190a6` depends on secrets (/reproducible-build/trezor-firmware/legacy/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:269) (**declassified-by-design**, ct-xonly-parity)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://data.trezor.io/firmware/t1b1/trezor-t1b1-1.14.3.bin`, sha256 `617f97211c1e605edc3dc2ebcf00e162f086ab13d596b37acf0932da7e3c748a` |
| header | the signed header's code hashes match the code |
| source | https://github.com/trezor/trezor-firmware.git, tag `legacy/v1.14.3`, commit `4289e23b317e98ab6a5e8237723e0cd57f44934c` (the commit the vendor's release metadata names) |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `70441570da5423051ae7e4e142ae1894748bf0b8d05356e2f9ecb59f991dede2`) |
| bundle | 139 translation units linked into the firmware; relink with a map identical; 120 linked inputs without source (toolchain libraries) |
| toolchain | arm-none-eabi-gcc (Arm GNU Toolchain 13.3.Rel1 (Build arm-13.24)) 13.3.1 20240614 |
| extract | code at 0x8010400, 504024 bytes; every published byte is in a section of the ELF verified |
| verify | cverif on the published bytes, 5 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).
