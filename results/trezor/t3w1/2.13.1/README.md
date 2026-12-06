# trezor/t3w1 2.13.1

Verified on 2026-12-06 with cverif 0.1.5.

## Result

| | |
|---|---|
| functions | 2792 proved, 335 bounded, 67 mismatch, 24 inconclusive, 100 unsupported |
| code bytes proved | 627728 of 2437545 (25.8%) |
| source statements and branches proved | 39270 of 54283 (72.3%) |
| initialised data | 708 objects compared, 1 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 55 cverif-false-alarm, 1 real-difference, 11 unspecified-behaviour.

- `ble_write` at 0x809c2b4: argument 2 of call #3 to memcpy: source gives 0xc0000002, binary gives 0x20263838 for r0=0xc0000002 ret3:nrf_send_msg=0x0 ret4:tsqueue_enqueue=0x0 mem[0x2026332c]=0xa0 mem[0x2026332d]=0xab mem[0x2026332e]=0xfc mem[0x2026332f]=0x6d mem[0x20263836]=0x01 mem[0x2026383f]=0x01 mem[0x20263840]=0x01 mem[0x20263842]=0x01 (**cverif-false-alarm**, memory-builtin-calls)
- `fb_queue_take` at 0x809df8c: memory at `msr primask` (event #3): 2-byte value stored at (r0 + 2*zext32(mem2.8[(r0 + 4)])): source gives 0xff00, binary gives 0xff01 for r0=0xddfc mem[0xde00]=0x02 mem[0xde01]=0x7f mem[0x2026332c]=0xb4 mem[0x2026332d]=0xff mem[0x2026332e]=0x0d mem[0x2026332f]=0x0f (**unspecified-behaviour**, fb-queue-index)
- `haptic_init` at 0x80a058c: local haptic_init.GPIO_InitStructure#5@1 (offset 4) at call #28 to i2c_bus_submit: source gives 0x0, binary gives 0x20263308 for ret10:i2c_packet_wait=0x0 ret11:i2c_bus_submit=0x0 ret12:i2c_packet_wait=0x0 ret13:i2c_bus_submit=0x0 ret14:i2c_packet_wait=0x0 ret15:i2c_bus_submit=0x0 ret16:i2c_packet_wait=0x0 ret17:i2c_bus_submit=0x0 ret18:i2c_packet_wait=0x0 ret19:i2c_bus_submit=0x0 ret20:i2c_packet_wait=0x0 ret21:i2c_bus_submit=0x0 ret22:i2c_packet_wait=0x0 ret23:i2c_bus_submit=0x0 ret24:i2c_packet_wait=0x0 ret25:i2c_bus_submit=0x0 ret26:i2c_packet_wait=0x0 ret27:i2c_bus_submit=0x0 ret28:i2c_packet_wait=0x1 ret6:i2c_bus_open=0x80000000 ret7:i2c_bus_submit=0x0 ret8:i2c_packet_wait=0x0 ret9:i2c_bus_submit=0x0 mem[0x20263326]=0x04 mem[0x20263327]=0x00 mem[0x2026332c]=0xff mem[0x2026332d]=0xff mem[0x2026332e]=0xff mem[0x2026332f]=0x7f mem[0x20266b70]=0x00 (**cverif-false-alarm**, haptic-escaped-local)
- `npm1300_i2c_callback` at 0x80a26c4: local npm1300_i2c_callback.report#3@1 (offset 12) at call #2 to <indirect call>: source gives 0xc3b7f666, binary gives 0xc3b7f665 for r0=0x210 r1=0x200a8 ret0:logf=0x423c0000 mem[0x224]=0x15 mem[0x225]=0xd3 mem[0x226]=0x04 mem[0x227]=0xea mem[0x245]=0x09 mem[0x248]=0x44 mem[0x249]=0x16 mem[0x24a]=0x3c (**unspecified-behaviour**, fp-contract)
- `calc_ocv` at 0x80a541c: return value: source gives 0xb8800049, binary gives 0xb880004a for r0=0x40000c r1=0x4 s0=0x40400000 mem[0xc]=0x00 mem[0xd]=0x10 mem[0xe]=0x00 mem[0xf]=0x00 mem[0x10]=0x52 mem[0x11]=0x14 mem[0x12]=0x04 mem[0x13]=0x05 (**unspecified-behaviour**, fp-contract)
- `calc_soc_from_ocv` at 0x80a54a0: return value: source gives 0xb4c00a95, binary gives 0xb4c00a96 for r0=0x4 r1=0x10 s0=0xd040842e mem[0x8]=0x00 mem[0x9]=0x00 mem[0xa]=0x08 mem[0xb]=0x00 mem[0xc]=0x00 mem[0xd]=0x00 mem[0xe]=0x08 mem[0xf]=0x00 (**unspecified-behaviour**, fp-contract)
- `calc_ocv_slope` at 0x80a5540: return value: source gives 0x1c0ffbf4, binary gives 0x1c0ffbf6 for r0=0x4 r1=0x4 s0=0xc35e0000 mem[0x8]=0x41 mem[0x9]=0x5a mem[0xa]=0x18 mem[0xb]=0x58 mem[0xc]=0x4b mem[0xd]=0xd8 mem[0xe]=0x0c mem[0xf]=0x98 (**unspecified-behaviour**, fp-contract)
- `battery_rint` at 0x80a55c4: return value: source gives 0x3f199999, binary gives 0x3f19999a for r0=0x800080a8 s0=0xe41e56e6 mem[0x2026332c]=0x80 mem[0x2026332d]=0x80 mem[0x2026332e]=0x80 mem[0x2026332f]=0x80 mem[0x80008084]=0x05 mem[0x80008085]=0x00 mem[0x80008086]=0x00 mem[0x80008087]=0x80 (**unspecified-behaviour**, fp-contract)
- `battery_meas_to_ocv` at 0x80a56c4: return value: source gives 0x3aa3d70a, binary gives 0x3aa3d709 for r0=0x808080a4 s0=0x80800001 s1=0x3ff00000 s2=0x69de935e mem[0x2026332c]=0x80 mem[0x2026332d]=0x80 mem[0x2026332e]=0x80 mem[0x2026332f]=0x80 mem[0x80808080]=0x00 mem[0x80808081]=0x00 mem[0x80808082]=0x80 mem[0x80808083]=0x80 (**unspecified-behaviour**, fp-contract)
- `battery_ocv` at 0x80a5718: return value: source gives 0x3f800002, binary gives 0x3f800004 for r0=0x18 s0=0x3f000001 s1=0xe6d82ef0 mem[0xc]=0x01 mem[0xd]=0x00 mem[0xe]=0x00 mem[0xf]=0x00 mem[0x10]=0x00 mem[0x11]=0x00 mem[0x12]=0x80 mem[0x13]=0x00 (**unspecified-behaviour**, fp-contract)
- `battery_ocv_slope` at 0x80a584c: return value: source gives 0x133009cf, binary gives 0x133009d0 for r0=0x80089838 s0=0xc059a800 s1=0xa80f8800 mem[0x2026332c]=0xa8 mem[0x2026332d]=0x80 mem[0x2026332e]=0xf0 mem[0x2026332f]=0x0a mem[0x80089824]=0x11 mem[0x80089825]=0x80 mem[0x80089826]=0x00 mem[0x80089827]=0x80 (**unspecified-behaviour**, fp-contract)
- `battery_soc` at 0x80a5980: return value: source gives 0xc5b562ab, binary gives 0xc5b562aa for r0=0x617e08 s0=0xe5f9a6b6 s1=0xc1641e08 mem[0x617e0c]=0xa0 mem[0x617e0d]=0xa0 mem[0x617e0e]=0x80 mem[0x617e0f]=0x80 mem[0x617e10]=0x81 mem[0x617e11]=0x81 mem[0x617e12]=0x80 mem[0x617e13]=0x00 (**unspecified-behaviour**, fp-contract)
- `smcall_invoke1` at 0x80a9e70: binary calls __smcall_invoke_veneer where the source is calling smcall_invoke (**cverif-false-alarm**, cmse-veneer)
- `smcall_invoke0` at 0x80a9e92: binary calls __smcall_invoke_veneer where the source is calling smcall_invoke (**cverif-false-alarm**, cmse-veneer)
- `smcall_invoke3` at 0x80a9eb0: binary calls __smcall_invoke_veneer where the source is calling smcall_invoke (**cverif-false-alarm**, cmse-veneer)
- `smcall_invoke2` at 0x80a9ed0: binary calls __smcall_invoke_veneer where the source is calling smcall_invoke (**cverif-false-alarm**, cmse-veneer)
- `smcall_invoke4` at 0x80a9ef6: binary calls __smcall_invoke_veneer where the source is calling smcall_invoke (**cverif-false-alarm**, cmse-veneer)
- `optiga_sign` at 0x80aa190: binary calls __smcall_invoke_veneer where the source is calling smcall_invoke (**cverif-false-alarm**, cmse-veneer)
- `storage_change_wipe_code` at 0x80aa5d4: binary calls __smcall_invoke_veneer where the source is calling smcall_invoke (**cverif-false-alarm**, cmse-veneer)
- `init_linker_sections` at 0x80b445c: binary reads 4 byte(s) of the volatile object at 0x20269114 (instruction at 0x80b4464) where the source does not (**real-difference**, init-linker-canary)
- `systask_exit_fault_ex` at 0x80b5644: memory at call #2 to <indirect call>: 4-byte value stored at 0x202633a4: source gives 0x1, binary gives 0x0 for r0=0x1 r1=0x0 mem[0x20263370]=0x03 mem[0x20263371]=0x00 mem[0x20263372]=0x00 mem[0x20263373]=0x00 mem[0x20263388]=0x00 mem[0x20268cb8]=0x00 (**cverif-false-alarm**, cmse-predefine)
- `__assert_impl` at 0x80b6ae4: argument 1 of call #1 to strlen: source gives 0x40000, binary gives 0x80b825a for r0=0x40000 (**cverif-false-alarm**, icf-fatal-error)
- `__aeabi_memclr` at 0x80b7b24: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0x4 for r0=0xffffffff r1=0x1 mem[0xffffffff]=0x04 (**cverif-false-alarm**, rust-mem-thunks)
- `__aeabi_memclr4` at 0x80b7b30: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0x4 for r0=0xffffffff r1=0x1 mem[0xffffffff]=0x04 (**cverif-false-alarm**, rust-mem-thunks)
- `__aeabi_memclr8` at 0x80b7b3c: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0x4 for r0=0xffffffff r1=0x1 mem[0xffffffff]=0x04 (**cverif-false-alarm**, rust-mem-thunks)
- `__aeabi_memcpy` at 0x80b7b48: memory at return: 1-byte value stored at r0: source gives 0x5, binary gives 0x0 for r0=0xffffffff r1=0x56081048 r2=0x1 mem[0x56081048]=0x05 mem[0xffffffff]=0x00 (**cverif-false-alarm**, rust-mem-thunks)
- `__aeabi_memcpy4` at 0x80b7b54: memory at return: 1-byte value stored at r0: source gives 0x5, binary gives 0x0 for r0=0xffffffff r1=0x56081048 r2=0x1 mem[0x56081048]=0x05 mem[0xffffffff]=0x00 (**cverif-false-alarm**, rust-mem-thunks)
- `memcpy` at 0x80b7bc0: memory at return: 1-byte value stored at r0: source gives 0x20, binary gives 0x14 for r0=0xffffffff r1=0x92081048 r2=0x1 mem[0x92081048]=0x20 mem[0xffffffff]=0x14 (**cverif-false-alarm**, rust-mem-thunks)
- `memset` at 0x80b7bcc: memory at return: 1-byte value stored at r0: source gives 0x12, binary gives 0xc0 for r0=0xffffffff r1=0x12 r2=0x1 mem[0xffffffff]=0xc0 (**cverif-false-alarm**, rust-mem-thunks)
- `gfx_rgba8888_copy_rgba8888` at 0x80fafe4: memory at return: 4-byte value stored at (mem1.32[r0] + 4*zext32(mem1.16[(r0 + 6)]) + 4): source gives 0x80201e20, binary gives 0x80211e28 for r0=0x14219c mem[0x14219c]=0xc0 mem[0x14219d]=0xf8 mem[0x14219e]=0x10 mem[0x14219f]=0x00 mem[0x1421a0]=0x5f mem[0x1421a1]=0x02 mem[0x1421a2]=0x40 mem[0x1421a3]=0xca (**cverif-false-alarm**, char-alias-direction)
- `system_fault_message` at 0x80fc0a0: argument 3 of call #3 to cstr_append_uint32_hex: source gives 0x10000, binary gives 0xffff for r0=0x1c ret0:cstr_append=0x0 ret1:cstr_append=0x0 ret2:cstr_append_uint32_hex=0x0 mem[0x1c]=0x08 mem[0x1d]=0x00 mem[0x1e]=0x00 mem[0x1f]=0x00 mem[0x30]=0x00 mem[0x31]=0x00 mem[0x32]=0x01 mem[0x33]=0x00 (**cverif-false-alarm**, cmse-predefine)
- `__assert_impl` at 0x80fc3c8: argument 1 of call #1 to strlen: source gives 0x40000, binary gives 0x813ae66 for r0=0x40000 (**cverif-false-alarm**, icf-fatal-error)
- `mnemonic_to_seed` at 0x8100674: argument 2 of call #3 to memcpy: source gives 0x4293f7ee, binary gives 0x8143603 for r0=0x8000bffc r1=0x4293f7ee r2=0xc0000006 r3=0x80000000 ret1:strnlen=0x2 (**cverif-false-alarm**, memory-builtin-calls)
- `ed25519_sign_ext_keccak` at 0x8108454: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 1025)[31:4]) + 160): source gives 0x2, binary gives 0x0 for r0=0x95899f6e r2=0x3600000a r3=0xc0a00000 stk0=0x7fdfff77 mem[0x7ffffd20]=0x02 mem[0x7ffffd21]=0x00 mem[0x7ffffd22]=0x00 mem[0x7ffffd23]=0x00 (**cverif-false-alarm**, realigned-locals)
- `ed25519_cosi_commit` at 0x8108744: memory at call #1 to random_buffer: 4-byte value stored at (16*zext32((SP0 - 273)[31:4])): source gives 0x1, binary gives 0x0 for r0=0x22222a2e r1=0xc2038920 mem[0xacfe3130]=0x01 mem[0xacfe3131]=0x00 mem[0xacfe3132]=0x00 mem[0xacfe3133]=0x00 (**cverif-false-alarm**, realigned-locals)
- `ed25519_sign_ext` at 0x81088c4: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 833)[31:4]) + 160): source gives 0x77ac9c65, binary gives 0x0 for r0=0xaf9b8fdd r2=0x892ffff r3=0x67ffffde stk0=0x77e48587 mem[0x81b7d30]=0x65 mem[0x81b7d31]=0x9c mem[0x81b7d32]=0xac mem[0x81b7d33]=0x77 (**cverif-false-alarm**, realigned-locals)
- `curve25519_scalarmult_basepoint` at 0x8108d58: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 337)[31:4]) + 208): source gives 0x1, binary gives 0x0 for r0=0x60d8010e r1=0x50d00054 mem[0x70c000d0]=0x01 mem[0x70c000d1]=0x00 mem[0x70c000d2]=0x00 mem[0x70c000d3]=0x00 (**cverif-false-alarm**, realigned-locals)
- `shamir_interpolate` at 0x810e444: argument 1 of call #1 to memset: source passes the address of shamir_interpolate.<alloca>#1@1~0, binary passes a stack address outside its frame (**cverif-false-alarm**, memory-builtin-calls)
- `mod_trezorcrypto_Sha3_512_update` at 0x811b7bc: memory at call #1 to nlr_jump: 4-byte value stored at 0x201a3524: source gives 0x81c81c0, binary gives 0xfffffff4 for r0=0x92845ffe r1=0xf7fb7bbc mem[0x201a34f8]=0x00 mem[0x201a34f9]=0x80 mem[0x201a3528]=0xdc mem[0x201a3529]=0xff mem[0x201a352a]=0xff mem[0x201a352b]=0xff mem[0x201a3570]=0x0c mem[0x201a3571]=0x00 (**cverif-false-alarm**, emergency-exception-wrap)
- `mod_trezorcrypto_monero_bignum256modm_make_new` at 0x8120024: memory at call #1 to nlr_jump: 4-byte value stored at 0x201a3524: source gives 0x81c81c0, binary gives 0xfffffff4 for r0=0x3ffffe r2=0x1 r3=0x80000006 mem[0x201a34f8]=0x00 mem[0x201a34f9]=0x80 mem[0x201a3528]=0xdc mem[0x201a3529]=0xff mem[0x201a352a]=0xff mem[0x201a352b]=0xff mem[0x201a3570]=0x0c mem[0x201a3571]=0x00 (**cverif-false-alarm**, emergency-exception-wrap)
- `mp_cstack_check` at 0x8125e54: binary returns without calling nlr_jump (**unspecified-behaviour**, stack-depth-check)
- `mp_obj_float_divmod` at 0x812d354: binary returns without calling copysignf (**cverif-false-alarm**, copysignf-builtin)
- `__aeabi_memclr` at 0x813a550: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0x2 for r0=0xffffffff r1=0x1 mem[0xffffffff]=0x02 (**cverif-false-alarm**, rust-mem-thunks)
- `__aeabi_memclr4` at 0x813a55c: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0x2 for r0=0xffffffff r1=0x1 mem[0xffffffff]=0x02 (**cverif-false-alarm**, rust-mem-thunks)
- `__aeabi_memclr8` at 0x813a568: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0x2 for r0=0xffffffff r1=0x1 mem[0xffffffff]=0x02 (**cverif-false-alarm**, rust-mem-thunks)
- `__aeabi_memcpy` at 0x813a574: memory at return: 1-byte value stored at r0: source gives 0x48, binary gives 0x10 for r0=0xffffffff r1=0x42400008 r2=0x1 mem[0x42400008]=0x48 mem[0xffffffff]=0x10 (**cverif-false-alarm**, rust-mem-thunks)
- `__aeabi_memcpy4` at 0x813a580: memory at return: 1-byte value stored at r0: source gives 0x48, binary gives 0x10 for r0=0xffffffff r1=0x42400008 r2=0x1 mem[0x42400008]=0x48 mem[0xffffffff]=0x10 (**cverif-false-alarm**, rust-mem-thunks)
- `__aeabi_memcpy8` at 0x813a58c: memory at return: 1-byte value stored at r0: source gives 0x48, binary gives 0x10 for r0=0xffffffff r1=0x42400008 r2=0x1 mem[0x42400008]=0x48 mem[0xffffffff]=0x10 (**cverif-false-alarm**, rust-mem-thunks)
- `__aeabi_memset4` at 0x813a5bc: memory at return: 1-byte value stored at r0: source gives 0x4, binary gives 0x2 for r0=0xffffffff r1=0x1 r2=0x4 mem[0xffffffff]=0x02 (**cverif-false-alarm**, rust-mem-thunks)
- `memcpy` at 0x813a600: memory at return: 1-byte value stored at r0: source gives 0x11, binary gives 0x8 for r0=0xffffffff r1=0x46500008 r2=0x1 mem[0x46500008]=0x11 mem[0xffffffff]=0x08 (**cverif-false-alarm**, rust-mem-thunks)
- `memmove` at 0x813a60c: memory at return: 1-byte value stored at r0: source gives 0x80, binary gives 0x7f for r0=0xffffffff r1=0xd560822 r2=0x1 mem[0xd560822]=0x80 mem[0xffffffff]=0x7f (**cverif-false-alarm**, rust-mem-thunks)
- `memset` at 0x813a618: memory at return: 1-byte value stored at r0: source gives 0x8, binary gives 0x2 for r0=0xffffffff r1=0x8 r2=0x1 mem[0xffffffff]=0x02 (**cverif-false-alarm**, rust-mem-thunks)
- `storage_callback_wrapper` at 0xc05f4a8: binary calls __gnu_cmse_nonsecure_call where the source is calling <indirect call> (**cverif-false-alarm**, cmse-nonsecure-call)
- `parse_boardloader_capabilities` at 0xc0602f4: call #3 to mpu_restore: local parse_boardloader_capabilities.#3@1 lies below the stack pointer (**cverif-false-alarm**, tailcall-escaped-local)
- `tropic_get_config_from_versioned_configs` at 0xc06868c: return value: source gives 0x0, binary gives 0x1 for r0=0x80000006 r1=0x2 r3=0x0 mem[0x300c0004]=0x98 mem[0x300c0005]=0xfe mem[0x300c0006]=0xff mem[0x300c0007]=0x97 mem[0x300c16cc]=0x08 mem[0x300c16cd]=0x3f mem[0x300c16ce]=0x1a mem[0x300c16cf]=0x7a (**cverif-false-alarm**, static-nonnull)
- `bootargs_set` at 0xc072f20: memory at return: 4-byte value stored at 0x30000004: source gives 0x0, binary gives 0x80000006 for r1=0x80000006 mem[0x300c2f7c]=0x00 (**cverif-false-alarm**, boot-command-64bit)
- `reboot_and_upgrade` at 0xc073068: memory at call #1 to call_with_new_stack: 4-byte value stored at 0x30000024: source gives 0x20000, binary gives 0x0 for r0=0x2fffffe8 mem[0x30000004]=0x00 mem[0x30000005]=0x00 mem[0x30000006]=0x02 mem[0x30000007]=0x00 mem[0x300c2f7c]=0x00 (**cverif-false-alarm**, boot-command-64bit)
- `reboot_to_off` at 0xc0730c8: memory at call #1 to call_with_new_stack: 4-byte value stored at 0x30000004: source gives 0x0, binary gives 0x2 for mem[0x300c2f7c]=0x00 (**cverif-false-alarm**, boot-command-64bit)
- `reboot_with_rsod` at 0xc0730f8: memory at call #1 to call_with_new_stack: 4-byte value stored at 0x300000c8: source gives 0x1, binary gives 0x0 for r0=0x2fffff44 mem[0x30000004]=0x01 mem[0x30000005]=0x00 mem[0x30000006]=0x00 mem[0x30000007]=0x00 mem[0x300c2f7c]=0x00 (**cverif-false-alarm**, boot-command-64bit)
- `reboot_and_wipe` at 0xc073128: memory at call #1 to call_with_new_stack: 4-byte value stored at 0x300000c4: source gives 0x80841, binary gives 0x0 for r0=0x2fffff48 mem[0x30000004]=0x41 mem[0x30000005]=0x08 mem[0x30000006]=0x08 mem[0x30000007]=0x00 mem[0x300c2f7c]=0x00 (**cverif-false-alarm**, boot-command-64bit)
- `__assert_impl` at 0xc074510: argument 1 of call #1 to strlen: source gives 0x40000, binary gives 0xc0880b8 for r0=0x40000 (**cverif-false-alarm**, icf-fatal-error)
- `curve25519_scalarmult_basepoint` at 0xc07c2fc: memory at call #1 to explicit_bzero: 4-byte value stored at (16*zext32((SP0 - 337)[31:4]) + 208): source gives 0x1, binary gives 0x0 for r0=0x60d8010e r1=0x50d00054 mem[0x70c000d0]=0x01 mem[0x70c000d1]=0x00 mem[0x70c000d2]=0x00 mem[0x70c000d3]=0x00 (**cverif-false-alarm**, realigned-locals)
- `SPX_hash_message` at 0xc0813c0: argument 2 of call #1 to memcpy: source gives 0x7393db00, binary gives 0xae9eb280 for r0=0xe r1=0xe0aa150 r2=0x4faa60fc r3=0xae9eb280 stk0=0xd1614d99 stk12=0x0 stk16=0x55f54eff stk4=0x7393db00 stk8=0x2 (**cverif-false-alarm**, memory-builtin-calls)
- `SPX_thash` at 0xc083714: argument 1 of call #1 to memset: source passes the address of SPX_thash.<alloca>#1@1~0, binary passes a stack address outside its frame (**cverif-false-alarm**, memory-builtin-calls)
- `memcpy` at 0xc087520: memory at return: 1-byte value stored at r0: source gives 0xa, binary gives 0x55 for r0=0xffffffff r1=0xaa681008 r2=0x1 mem[0xaa681008]=0x0a mem[0xffffffff]=0x55 (**cverif-false-alarm**, rust-mem-thunks)
- `memmove` at 0xc08752c: memory at return: 1-byte value stored at r0: source gives 0x80, binary gives 0x7f for r0=0xffffffff r1=0x20f r2=0x1 mem[0x20f]=0x80 mem[0xffffffff]=0x7f (**cverif-false-alarm**, rust-mem-thunks)
- `memset` at 0xc087538: memory at return: 1-byte value stored at r0: source gives 0x8, binary gives 0x4 for r0=0xffffffff r1=0x8 r2=0x1 mem[0xffffffff]=0x04 (**cverif-false-alarm**, rust-mem-thunks)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/trezor-storage.ct` (64 marks placed; 15 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 11 bounded, 4 inconclusive, 68 proved, 6 unsupported, 199 violation.

- `aes_encrypt_key128`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:99) (**timing-leak**, ct-aes-key-expansion)
- `memzero`: argument 1 of the call to explicit_bzero depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/memzero.c:55) (**cverif-false-alarm**, ct-explicit-bzero)
- `ECRYPT_encrypt_bytes`: `ldr r3, [sp, #16]` in an IT block is conditional on secrets and does not take the same time executed or not on the Cortex-M33 (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/chacha20poly1305/chacha_merged.c:164) (**spec-too-broad**, ct-chacha-counter)
- `rfc7539_init`: not constant time (**spec-too-broad**, ct-chacha-counter)
- `sha256_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Update`: the condition of the branch `beq 0xc07f198` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:860) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Final`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:916) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Raw`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `hmac_sha256_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha256_Final`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha256`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `curve25519_scalarmult`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `curve25519_scalar_product`: `umull r3, r5, r2, r3` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:98) (**cverif-false-alarm**, ct-umull-m33)
- `curve25519_mul`: `umull r1, r4, r2, r10` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:192) (**cverif-false-alarm**, ct-umull-m33)
- `curve25519_square`: `umull r2, r1, r3, r10` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:285) (**cverif-false-alarm**, ct-umull-m33)
- `curve25519_scalarmult_donna`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `storage_wipe`: the call to mpu_reconfig may read secrets from memory (stored there by this function, or by a call it gave secrets to), and mpu_reconfig is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:1803) (**cverif-false-alarm**, ct-coarse-memory)
- `storage_pin_fails_increase`: the condition of the branch `bne 0xc06691c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:982) (**cverif-false-alarm**, ct-coarse-memory)
- `wait_random`: the condition of the branch `blt 0xc064300` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/random_delays/stm32/random_delays.c:191) (**declassified-by-design**, ct-randomness)
- `rng_fill_buffer_strong`: the call to rng_use_flags_clear may read secrets from memory (stored there by this function, or by a call it gave secrets to), and rng_use_flags_clear is not checked as constant time for that (/reproducible-build/trezor-firmware/core/embed/sec/rng/rng_strong.c:39) (**cverif-false-alarm**, ct-coarse-memory)
- `lt_random_value_get`: the condition of the branch `bne 0xc06b448` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/libtropic.c:1144) (**cverif-false-alarm**, ct-tropic-channel)
- `tropic_random_buffer`: the condition of the branch `cbz r0, 0xc069d10` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/tropic/tropic.c:1559) (**cverif-false-alarm**, ct-tropic-channel)
- `secure_aes_ecb_encrypt_hw`: the call to HAL_CRYP_Init may read secrets from memory (stored there by this function, or by a call it gave secrets to), and HAL_CRYP_Init is not checked as constant time for that (/reproducible-build/trezor-firmware/core/embed/sec/secure_aes/stm32u5/secure_aes.c:110) (**cverif-false-alarm**, ct-unmarked-callees)
- `norcow_wipe`: argument 1 of the call to flash_area_erase depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:94) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_set`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_set_ex`: the condition of the branch `beq 0xc0650c2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:163) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_delete`: the condition of the branch `beq 0xc0650c2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:163) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_update_bytes`: the condition of the branch `beq 0xc0650c2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:163) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_ptr`: the condition of the branch `bls 0xc064efa` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:79) (**cverif-false-alarm**, ct-coarse-memory)
- `read_item`: the condition of the branch `cbnz r0, 0xc064fce` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow_blockwise.h:129) (**cverif-false-alarm**, ct-coarse-memory)
- `norcow_delete_item`: the call to flash_unlock_write may read secrets from memory (stored there by this function, or by a call it gave secrets to), and flash_unlock_write is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow_blockwise.h:189) (**cverif-false-alarm**, ct-coarse-memory)
- `find_start_offset`: the condition of the branch `cbz r0, 0xc064f60` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:136) (**cverif-false-alarm**, ct-coarse-memory)
- `find_free_offset`: the condition of the branch `bne 0xc06516c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/norcow.c:189) (**cverif-false-alarm**, ct-coarse-memory)
- `storage_set_encrypted`: the condition of the branch `bne 0xc065f52` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:277) (**cverif-false-alarm**, ct-coarse-memory)
- `pin_fails_increase`: the condition of the branch `bne 0xc0668c8` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/pinlogs_blockwise.h:80) (**cverif-false-alarm**, ct-coarse-memory)
- `auth_update`: the call to hmac_sha256 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and hmac_sha256 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:261) (**cverif-false-alarm**, ct-coarse-memory)
- `is_not_wipe_code`: the call to hmac_sha256 may read secrets from memory (stored there by this function, or by a call it gave secrets to), and hmac_sha256 is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:449) (**cverif-false-alarm**, ct-coarse-memory)
- `ui_progress`: the call to systick_ms may read secrets from memory (stored there by this function, or by a call it gave secrets to), and systick_ms is not checked as constant time for that (../sys/time/inc/sys/systick.h:95) (**cverif-false-alarm**, ct-coarse-memory)
- `ui_progress_finish`: the condition of the branch `cbz r3, 0xc065b80` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:561) (**cverif-false-alarm**, ct-coarse-memory)
- `set_pin`: argument 2 of the call to pbkdf2_hmac_sha256_Init depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-storage/storage.c:648) (**cverif-false-alarm**, ct-coarse-memory)
- `lt_port_spi_csn_low`: the call to HAL_GPIO_WritePin may read secrets from memory (stored there by this function, or by a call it gave secrets to), and HAL_GPIO_WritePin is not checked as constant time for that (/reproducible-build/trezor-firmware/core/embed/sec/tropic/stm32/tropic01.c:165) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_port_spi_csn_high`: the call to HAL_GPIO_WritePin may read secrets from memory (stored there by this function, or by a call it gave secrets to), and HAL_GPIO_WritePin is not checked as constant time for that (/reproducible-build/trezor-firmware/core/embed/sec/tropic/stm32/tropic01.c:174) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_port_spi_transfer`: the condition of the branch `bge 0xc06848c` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/tropic/stm32/tropic01.c:183) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_port_delay`: the call to systick_delay_ms may read secrets from memory (stored there by this function, or by a call it gave secrets to), and systick_delay_ms is not checked as constant time for that (/reproducible-build/trezor-firmware/core/embed/sec/tropic/stm32/tropic01.c:198) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_secure_memzero`: the call to memzero may read secrets from memory (stored there by this function, or by a call it gave secrets to), and memzero is not checked as constant time for that (/reproducible-build/trezor-firmware/core/embed/sec/tropic/stm32/tropic01.c:216) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l3_encrypt_request`: the condition of the branch `cbz r0, 0xc06d414` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/lt_l3_process.c:81) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l3_decrypt_response`: the condition of the branch `bls 0xc06d46e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/lt_l3_process.c:99) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l3_invalidate_host_session_data`: not constant time (**cverif-false-alarm**, ct-tropic-channel)
- `tropic_session_start`: the condition of the branch `cbz r4, 0xc06950e` depends on secrets (/reproducible-build/trezor-firmware/core/embed/sec/tropic/tropic.c:427) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_aesgcm_encrypt`: the condition of the branch `bls 0xc06a5a6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/cal/trezor_crypto/lt_trezor_crypto_aesgcm.c:72) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_aesgcm_decrypt`: the condition of the branch `bls 0xc06a624` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/cal/trezor_crypto/lt_trezor_crypto_aesgcm.c:105) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_aesgcm_encrypt_deinit`: argument 1 of the call to gcm_end depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/cal/trezor_crypto/lt_trezor_crypto_aesgcm.c:43) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_aesgcm_decrypt_deinit`: argument 1 of the call to gcm_end depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/cal/trezor_crypto/lt_trezor_crypto_aesgcm.c:43) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_crypto_ctx_deinit`: not constant time (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l2_send`: not constant time (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l2_resend_response`: the condition of the branch `cbnz r0, 0xc06b958` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/libtropic_l2.c:49) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l2_send_encrypted_cmd`: the condition of the branch `bhi 0xc06bbb2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/libtropic_l2.c:165) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l2_recv_encrypted_res`: the condition of the branch `bhi 0xc06bc96` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/libtropic_l2.c:282) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_out__random_value_get`: the condition of the branch `bne 0xc06ca2a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/libtropic_l3.c:935) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_in__random_value_get`: the condition of the branch `bne 0xc06ca9a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/libtropic_l3.c:955) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l1_read`: the condition of the branch `cbnz r0, 0xc06d162` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/lt_l1.c:66) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l1_write`: the condition of the branch `cbnz r0, 0xc06d22c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/lt_l1.c:192) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l1_spi_csn_low`: not constant time (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l1_spi_csn_high`: not constant time (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l1_spi_transfer`: not constant time (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l1_delay`: not constant time (**cverif-false-alarm**, ct-tropic-channel)
- `crc16`: the condition of the branch `bge 0xc06d004` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/lt_crc16.c:49) (**cverif-false-alarm**, ct-tropic-channel)
- `add_crc`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/lt_crc16.c:66) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l2_frame_check`: the condition of the branch `bhi 0xc06d318` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/lt_l2_frame_check.c:26) (**cverif-false-alarm**, ct-tropic-channel)
- `lt_l3_nonce_increase`: the condition of the branch `beq 0xc06d362` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/libtropic/src/lt_l3_process.c:33) (**cverif-false-alarm**, ct-tropic-channel)
- `memzero`: argument 1 of the call to explicit_bzero points to secret memory, and explicit_bzero is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/memzero.c:55) (**cverif-false-alarm**, ct-explicit-bzero)
- `bn_cmov`: the condition of the branch `beq 0x80ff1cc` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:308) (**timing-leak**, ct-assert-branch)
- `bn_cnegate`: the condition of the branch `beq 0x80ff960` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:328) (**timing-leak**, ct-assert-branch)
- `bn_mult_k`: the condition of the branch `bls 0x80ff54e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:530) (**cverif-false-alarm**, ct-coarse-memory)
- `bn_mod`: not constant time (**timing-leak**, ct-assert-branch)
- `bn_multiply`: the address of a 4-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:570) (**timing-leak**, ct-table-index)
- `bn_reduce`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `bn_fast_mod`: `umull r5, r8, r7, r5` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:787) (**cverif-false-alarm**, ct-umull-m33)
- `bn_addmod`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `bn_subi`: the condition of the branch `bhi 0x80ff7f4` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:1492) (**cverif-false-alarm**, ct-coarse-memory)
- `sha3_Update`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `keccak_Final`: the condition of the branch `blt 0x810ddfe` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha3.c:380) (**cverif-false-alarm**, ct-coarse-memory)
- `keccak_512`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `aes_encrypt_key128`: the address of a 1-byte load depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aeskey.c:99) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt`: the condition of the branch `beq 0x80fd9d2` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_cbc_encrypt`: the condition of the branch `bne 0x80fccf8` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aes_modes.c:354) (**spec-too-broad**, ct-aes-encrypt-length)
- `aes_cbc_decrypt`: the condition of the branch `bne 0x80fce72` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/aes/aes_modes.c:447) (**spec-too-broad**, ct-aes-encrypt-length)
- `sha256_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Init_ex`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha256_Update`: the condition of the branch `beq 0x810cc4c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:860) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Final`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:916) (**cverif-false-alarm**, ct-coarse-memory)
- `sha256_Raw`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha512_Update`: the condition of the branch `beq 0x810d3ae` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:1174) (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Final`: the address of a 1-byte store depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha2.c:1228) (**cverif-false-alarm**, ct-coarse-memory)
- `sha512_Raw`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `memzero`: argument 1 of the call to explicit_bzero depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/memzero.c:55) (**cverif-false-alarm**, ct-explicit-bzero)
- `bn_multiply_reduce_step`: `umull r3, r9, r0, r3` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/bignum.c:650) (**cverif-false-alarm**, ct-umull-m33)
- `point_add`: the condition of the branch `cbnz r0, 0x8103cc0` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:51) (**cverif-false-alarm**, ct-coarse-memory)
- `point_double`: the condition of the branch `cbnz r0, 0x8103a4e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:97) (**cverif-false-alarm**, ct-coarse-memory)
- `point_multiply`: the condition of the branch `beq 0x8104412` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:416) (**declassified-by-design**, ct-key-validity)
- `point_is_infinity`: the condition of the branch `cbz r0, 0x81039e6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:147) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_equal`: the condition of the branch `cbz r0, 0x8103bd4` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:152) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_negative_of`: the condition of the branch `cbnz r0, 0x8103c1a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:159) (**cverif-false-alarm**, ct-coarse-memory)
- `scalar_multiply`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdh_multiply`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdsa_sign_digest`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdsa_get_public_key33`: not constant time (**declassified-by-design**, ct-key-validity)
- `ecdsa_get_public_key65`: not constant time (**declassified-by-design**, ct-key-validity)
- `ed25519_publickey`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ed25519_sign`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `curve25519_scalarmult`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ed25519_cosi_sign`: the condition of the branch `cbnz r0, 0x8108860` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/ed25519.c:81) (**declassified-by-design**, ct-key-validity)
- `hmac_sha256_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha512_Init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha512_Final`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_sha512`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `ed25519_publickey_keccak`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ed25519_sign_keccak`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `ECRYPT_encrypt_bytes`: `ldr r3, [sp, #16]` in an IT block is conditional on secrets and does not take the same time executed or not on the Cortex-M33 (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/chacha20poly1305/chacha_merged.c:164) (**spec-too-broad**, ct-chacha-counter)
- `rfc7539_init`: not constant time (**spec-too-broad**, ct-chacha-counter)
- `hmac_drbg_init`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_drbg_reseed`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `hmac_drbg_generate`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `init_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_k_rfc6979`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `zkp_ecdsa_get_public_key33`: the condition of the branch `bne 0x811910a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_ecdsa.c:85) (**declassified-by-design**, ct-key-validity)
- `zkp_ecdsa_get_public_key65`: the condition of the branch `bne 0x81191d4` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_ecdsa.c:142) (**declassified-by-design**, ct-key-validity)
- `zkp_ecdsa_sign_digest`: the condition of the branch `beq 0x81192e8` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_ecdsa.c:229) (**declassified-by-design**, ct-key-validity)
- `zkp_ecdh_multiply`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `generate_k_random`: the call to random_buffer may read secrets from memory (stored there by this function, or by a call it gave secrets to), and random_buffer is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/rand.h:38) (**declassified-by-design**, ct-randomness)
- `curve_to_jacobian`: not constant time (**timing-leak**, ct-table-index)
- `point_jacobian_add`: the condition of the branch `bls 0x8103f6e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:230) (**cverif-false-alarm**, ct-coarse-memory)
- `point_jacobian_double`: the condition of the branch `bls 0x81041cc` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:344) (**cverif-false-alarm**, ct-coarse-memory)
- `tc_ecdh_multiply`: the condition of the branch `cbz r0, 0x8104cee` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:647) (**declassified-by-design**, ct-key-validity)
- `tc_ecdsa_get_public_key33`: the condition of the branch `cbz r0, 0x81047d6` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:796) (**declassified-by-design**, ct-key-validity)
- `tc_ecdsa_get_public_key65`: the condition of the branch `cbz r0, 0x810488e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ecdsa.c:822) (**declassified-by-design**, ct-key-validity)
- `curve25519_scalar_product`: `umull r3, r5, r2, r3` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:98) (**cverif-false-alarm**, ct-umull-m33)
- `curve25519_mul`: `umull r1, r4, r2, r10` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:192) (**cverif-false-alarm**, ct-umull-m33)
- `curve25519_square`: `umull r2, r1, r3, r10` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/curve25519-donna-32bit.c:285) (**cverif-false-alarm**, ct-umull-m33)
- `barrett_reduce256_modm`: `umull r3, r2, r3, r9` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:76) (**cverif-false-alarm**, ct-umull-m33)
- `mul256_modm`: `umull r6, r7, r8, lr` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:200) (**cverif-false-alarm**, ct-umull-m33)
- `expand256_modm`: the call to U8TO32_LE may read secrets from memory (stored there by this function, or by a call it gave secrets to), and U8TO32_LE is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:244) (**cverif-false-alarm**, ct-byte-helpers)
- `expand_raw256_modm`: argument 1 of the call to U8TO32_LE points to secret memory, and U8TO32_LE is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:293) (**cverif-false-alarm**, ct-byte-helpers)
- `contract256_modm`: argument 2 of the call to U32TO8_LE depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/ed25519-donna/modm-donna-32bit.c:326) (**cverif-false-alarm**, ct-byte-helpers)
- `curve25519_scalarmult_donna`: not constant time (**cverif-false-alarm**, ct-umull-m33)
- `update_k`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `sha3_process_block`: the condition of the branch `bls 0x810d712` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/sha3.c:256) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_ec_pubkey_serialize`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:274) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_ec_pubkey_create`: argument 3 of the call to secp256k1_memczero depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:624) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_context_randomize`: the condition of the branch `cbnz r4, 0x811848e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:757) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_fe_impl_normalize_var`: the condition of the branch `beq 0x811174e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/field_10x26_impl.h:155) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_scalar_clear`: the call to secp256k1_memzero_explicit may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_memzero_explicit is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:258) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_scalar_set_b32`: argument 1 of the call to secp256k1_read_be32 points to secret memory, and secp256k1_read_be32 is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/scalar_8x32_impl.h:178) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_scalar_set_b32_seckey`: not constant time (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_scalar_get_b32`: argument 1 of the call to secp256k1_write_be32 points to secret memory, and secp256k1_write_be32 is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/scalar_8x32_impl.h:197) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_scalar_mul`: `umull r2, lr, r6, r2` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/scalar_8x32_impl.h:426) (**cverif-false-alarm**, ct-umull-m33)
- `secp256k1_scalar_mul_512`: `umull r3, r4, r3, r4` gets an operand that depends on secrets; on the Cortex-M33 it takes a number of cycles that nothing documents as fixed (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/scalar_8x32_impl.h:553) (**cverif-false-alarm**, ct-umull-m33)
- `secp256k1_ge_set_gej`: the call to secp256k1_fe_sqr_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_sqr_inner is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/field_10x26_impl.h:1011) (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_gej_double`: the call to secp256k1_fe_mul_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_mul_inner is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/field_10x26_impl.h:1007) (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_gej_add_ge`: the call to secp256k1_fe_sqr_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_sqr_inner is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/field_10x26_impl.h:1011) (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_gej_rescale`: the call to secp256k1_fe_sqr_inner may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_fe_sqr_inner is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/field_10x26_impl.h:1011) (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_ecmult`: the condition of the branch `cbnz r0, 0x8117268` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/ecmult_impl.h:270) (**declassified-by-design**, ct-key-validity)
- `secp256k1_ecmult_const`: the condition of the branch `cbz r4, 0x8116c86` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/ecmult_const_impl.h:200) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_ecmult_gen`: not constant time (**cverif-false-alarm**, ct-field-asm)
- `secp256k1_sha256_write`: the condition of the branch `bls 0x8113720` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/hash_impl.h:130) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_sha256_finalize`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_hmac_sha256_finalize`: the call to secp256k1_memzero_explicit may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_memzero_explicit is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:258) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_rfc6979_hmac_sha256_initialize`: argument 1 (a pointer) of the call to memcpy depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/hash_impl.h:133) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_sha256_initialize_tagged`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_pubkey_load`: the condition of the branch `bne 0x8115602` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:242) (**declassified-by-design**, ct-libsecp-by-design)
- `nonce_function_rfc6979`: the condition of the branch `cbz r3, 0x8116854` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/hash_impl.h:255) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_ecdsa_sign_inner`: argument 3 of the call to <indirect call> points to secret memory, and <indirect call> is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:540) (**cverif-false-alarm**, ct-indirect-callback)
- `secp256k1_ec_pubkey_create_helper`: the call to secp256k1_memzero_explicit may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_memzero_explicit is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:258) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_ec_seckey_tweak_add_helper`: not constant time (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_ec_pubkey_tweak_add_helper`: the condition of the branch `cbz r3, 0x811753c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/secp256k1.c:692) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_ecdh`: the call to secp256k1_memzero_explicit may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_memzero_explicit is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:258) (**cverif-false-alarm**, ct-explicit-bzero)
- `ecdh_hash_function_sha256`: the call to secp256k1_memzero_explicit may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_memzero_explicit is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:258) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_ecdsa_recoverable_signature_serialize_compact`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/recovery/main_impl.h:65) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_ecdsa_sign_recoverable`: the condition of the branch `cbnz r7, 0x811870c` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/recovery/main_impl.h:127) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_xonly_pubkey_serialize`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:50) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_xonly_pubkey_from_pubkey`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:105) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_keypair_create`: argument 3 of the call to secp256k1_memczero depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:208) (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_keypair_sec`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:218) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_keypair_xonly_pub`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:241) (**cverif-false-alarm**, ct-coarse-memory)
- `secp256k1_keypair_xonly_tweak_add`: argument 1 of the call to secp256k1_callback_call depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:263) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_extrakeys_ge_even_y`: the condition of the branch `beq 0x81160ea` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:92) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_keypair_load`: the condition of the branch `cbz r0, 0x811564a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/extrakeys/main_impl.h:185) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_schnorrsig_sign32`: not constant time (**declassified-by-design**, ct-libsecp-by-design)
- `nonce_function_bip340`: the call to secp256k1_memzero_explicit may read secrets from memory (stored there by this function, or by a call it gave secrets to), and secp256k1_memzero_explicit is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/util.h:258) (**cverif-false-alarm**, ct-explicit-bzero)
- `secp256k1_schnorrsig_challenge`: not constant time (**cverif-false-alarm**, ct-byte-helpers)
- `secp256k1_schnorrsig_sign_internal`: the condition of the branch `cbnz r3, 0x8117c0e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/secp256k1-zkp/src/modules/schnorrsig/main_impl.h:148) (**declassified-by-design**, ct-libsecp-by-design)
- `secp256k1_context_writable_randomize`: the call to random_buffer may read secrets from memory (stored there by this function, or by a call it gave secrets to), and random_buffer is not checked as constant time for that (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_context.c:46) (**declassified-by-design**, ct-randomness)
- `zkp_context_get_read_only`: the condition of the branch `cbnz r0, 0x8118f1e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_context.c:100) (**cverif-false-alarm**, ct-coarse-memory)
- `zkp_context_release_writable`: the condition of the branch `cbnz r3, 0x8118fba` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_context.c:118) (**cverif-false-alarm**, ct-coarse-memory)
- `zkp_bip340_get_public_key`: the condition of the branch `cbnz r4, 0x81197b8` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_bip340.c:79) (**declassified-by-design**, ct-key-validity)
- `zkp_bip340_sign_digest`: the condition of the branch `beq 0x811982e` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_bip340.c:126) (**declassified-by-design**, ct-key-validity)
- `zkp_bip340_tweak_private_key`: the condition of the branch `bne 0x8119c1a` depends on secrets (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/zkp_bip340.c:312) (**declassified-by-design**, ct-key-validity)
- mark dropped: `memzero`: cverif: --constant-time: no function memzero in the sources (a mark of the symbol table)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://data.trezor.io/firmware/t3w1/trezor-t3w1-2.13.1.bin`, sha256 `43d9a49704f6fdc518393e1352ea23b7c2d9d01947c663d7d0257a20965589da` |
| fingerprint | the header's fingerprint `a1de874dc56c809dda661045f9389b661fd09f12c69e9cde45fc68d74976dbb0` is the one the vendor's release metadata gives |
| header | the signed header's code hashes match the code |
| source | https://github.com/trezor/trezor-firmware.git, tag `core/v2.13.1`, commit `4289e23b317e98ab6a5e8237723e0cd57f44934c` (the commit the vendor's release metadata names) |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `621bce83d69ff7ffa1a537cfa444d198441db504a8e4b0d7f34de67f7796c472`) |
| bundle | 436 translation units linked into the firmware (parts: secmon, kernel, firmware) (from the link map the build wrote); 22 linked inputs without C source (Rust, toolchain libraries, embedded binaries) |
| toolchain | arm-none-eabi-gcc (Arm GNU Toolchain 13.3.Rel1 (Build arm-13.24)) 13.3.1 20240614; arm-none-eabi-gcc (Arm GNU Toolchain 13.3.Rel1 (Build arm-13.24)) 13.3.1 20240614 |
| extract | code at 0x805e800, 2367488 bytes; every published byte is in a section of the ELF verified |
| verify | cverif on the published bytes, 19 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link maps. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | header | initialised data | other | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Rust | 276076 | 0 | 0 | 1029 | 0 | 494243 | 771348 | 32.6% |
| C | 540368 | 0 | 0 | 957 | 0 | 220786 | 762111 | 32.2% |
| MicroPython frozen bytecode (generated C) | 0 | 0 | 0 | 0 | 0 | 373256 | 373256 | 15.8% |
| embedded binary .bootloader | 0 | 0 | 0 | 0 | 262144 | 0 | 262144 | 11.1% |
| embedded binary .nrf_app | 0 | 0 | 0 | 0 | 174021 | 0 | 174021 | 7.3% |
| Rust compiler_builtins (toolchain) | 9900 | 0 | 0 | 0 | 0 | 544 | 10444 | 0.4% |
| linker fill | 0 | 8467 | 0 | 0 | 0 | 0 | 8467 | 0.4% |
| assembly | 3908 | 0 | 1060 | 0 | 512 | 0 | 5480 | 0.2% |
| embedded binary .vendorheader | 0 | 0 | 1024 | 0 | 0 | 0 | 1024 | 0.0% |
| toolchain libraries (newlib, libgcc) | 668 | 0 | 0 | 0 | 0 | 0 | 668 | 0.0% |
| embedded binary .secmon | 0 | 0 | 0 | 0 | 532 | 0 | 532 | 0.0% |
| linker veneers | 8 | 0 | 0 | 0 | 8 | 0 | 16 | 0.0% |
| total |  |  |  |  |  |  | 2369511 | |

Binaries embedded in the image (the published bytes):

- `.vendorheader` at 0x805e000, 1024 bytes, sha256 `7780cd1d99e6cb7c0397c1a91f969c46e14a82929932848c74dd14e0d9868367`; a `TRZV` image
- `.secmon` at 0x805e800, 532 bytes, sha256 `2b25121857c814078818103774bd651202def191f186f3666f6de65a3226b6b4`
- `.nrf_app` at 0x8235d1c, 174021 bytes, sha256 `fb25b6df847bfbf06b74ae172a2aa217374416653b4acd76888b5b63444ba862`
- `.bootloader` at 0x82604e4, 262144 bytes, sha256 `44fc92abe00b88de59da861b1b929bba131762abe07740477f09441447b94326`; a `TRZQ` image
