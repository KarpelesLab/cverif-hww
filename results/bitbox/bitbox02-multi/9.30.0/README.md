# bitbox/bitbox02-multi 9.30.0

Verified on 2026-12-28 with cverif 0.2.9.

## Result

| | |
|---|---|
| functions | 469 proved, 90 bounded, 27 mismatch, 29 inconclusive, 169 unsupported |
| code bytes proved | 63362 of 643358 (9.8%) |
| source statements and branches proved | 6905 of 15299 (45.1%) |
| initialised data | 85 objects compared, 0 differ |
| source files cverif could not read | 37 (their functions are not verified; listed below) |

### Source files not read

- `/bb02/src/rust/../../external/vendor/bech32/src/lib.rs`: /bb02/src/rust/../../external/vendor/bech32/src/primitives/hrp.rs: unresolved attribute on macro 'define_hrp_const'
- `/bb02/src/rust/../../external/vendor/bitcoin-internals/src/lib.rs`: /bb02/src/rust/../../external/vendor/bitcoin-internals/src/error/input_string.rs: ambiguous Rust macro fragment boundary
- `/bb02/src/rust/../../external/vendor/bitfield/src/lib.rs`: /bb02/src/rust/../../external/vendor/bitfield/src/lib.rs: unresolved attribute on macro 'bitfield_fields'
- `/bb02/src/rust/../../external/vendor/der/src/lib.rs`: /bb02/src/rust/../../external/vendor/der/src/asn1/bit_string.rs: ambiguous Rust macro fragment
- `/bb02/src/rust/../../external/vendor/deranged/src/lib.rs`: /bb02/src/rust/../../external/vendor/deranged/src/lib.rs: incomplete Rust item on line 1831
- `/bb02/src/rust/../../external/vendor/noise-protocol/src/lib.rs`: /bb02/src/rust/../../external/vendor/noise-protocol/src/lib.rs: unsupported Rust #[macro_use] import
- `/bb02/src/rust/../../external/vendor/num-traits/src/lib.rs`: /bb02/src/rust/../../external/vendor/num-traits/src/lib.rs: unexpanded Rust attribute 'should_panic'
- `/bb02/src/rust/../../external/vendor/portable-atomic/src/lib.rs`: /bb02/src/rust/../../external/vendor/portable-atomic/src/lib.rs: unsupported Rust macro fragment 'vis'
- `/bb02/src/rust/../../external/vendor/time-core/src/lib.rs`: /bb02/src/rust/../../external/vendor/time-core/src/unit.rs: ambiguous Rust macro fragment boundary
- `/bb02/src/rust/../../external/vendor/typenum/src/lib.rs`: /bb02/src/rust/../../external/vendor/typenum/src/gen/op.rs: unresolved attribute on macro 'op'
- `/bb02/src/rust/../../external/vendor/zeroize/src/lib.rs`: /bb02/src/rust/../../external/vendor/zeroize/src/lib.rs: unsupported attributes on item macro 'impl_zeroize_with_default!'
- `/bb02/src/rust/../../external/vendor/hybrid-array/src/lib.rs`: /bb02/src/rust/../../external/vendor/hybrid-array/src/traits.rs: unsupported attribute path 'diagnostic::...'
- `/bb02/src/rust/../../external/vendor/time/src/lib.rs`: /bb02/src/rust/../../external/vendor/time/src/ext/numerical_duration.rs: unsupported attribute path 'diagnostic::...'
- `/bb02/src/rust/../../external/vendor/base58ck/src/lib.rs`: /bb02/src/rust/../../external/vendor/base58ck/src/lib.rs: unknown Rust macro dependency 'alloc'
- `/bb02/src/rust/../../external/vendor/bip39/src/lib.rs`: /bb02/src/rust/../../external/vendor/bip39/src/lib.rs: unexpanded Rust derive
- `/bb02/src/rust/../../external/vendor/bitcoin/src/lib.rs`: /bb02/src/rust/../../external/vendor/bitcoin/src/lib.rs: unknown Rust macro dependency 'alloc'
- `/bb02/src/rust/../../external/vendor/num-bigint/src/lib.rs`: /bb02/src/rust/../../external/vendor/num-bigint/src/lib.rs: unknown Rust macro dependency 'alloc'
- `/bb02/src/rust/util/src/lib.rs`: /bb02/src/rust/util/src/lib.rs: unsupported Rust #[macro_use] import
- `/bb02/src/rust/bitbox02/src/lib.rs`: /bb02/src/rust/bitbox02/src/lib.rs: unknown Rust macro dependency 'alloc'
- `/bb02/src/rust/bitbox02-rust-c/src/lib.rs`: /bb02/src/rust/bitbox02-rust-c/src/c_alloc.rs: unexpanded Rust attribute 'global_allocator'
- `/bb02/src/rust/../../external/vendor/bitcoin-units/src/lib.rs`: /bb02/src/rust/../../external/vendor/bitcoin-units/src/lib.rs: ambiguous Rust macro fragment boundary
- `/bb02/src/rust/../../external/vendor/hex-conservative-0.2.1/src/lib.rs`: /bb02/src/rust/../../external/vendor/hex-conservative-0.2.1/src/lib.rs: unresolved or private Rust glob import 'core::*'
- `/bb02/src/rust/../../external/vendor/pin-project-lite/src/lib.rs`: /bb02/src/rust/../../external/vendor/pin-project-lite/src/lib.rs: ambiguous Rust Drop import
- `/bb02/src/rust/bitbox-i18n/src/lib.rs`: /bb02/src/rust/bitbox-i18n/src/lib.rs: unsupported Rust item macro 'include!'
- `/bb02/src/rust/bitbox-securechip-sys/src/lib.rs`: /bb02/src/rust/bitbox-securechip-sys/src/lib.rs: a declaration on line 10 may shadow a primitive type
- `/bb02/src/rust/../../external/vendor/bitcoin_hashes/src/lib.rs`: /bb02/src/rust/../../external/vendor/bitcoin_hashes/src/lib.rs: unresolved or private Rust glob import 'core::*'
- `/bb02/src/rust/../../external/vendor/crc/src/lib.rs`: /bb02/src/rust/../../external/vendor/crc/src/lib.rs: unsupported Cargo glob item 'crc_catalog::Algorithm'
- `/bb02/src/rust/../../external/vendor/futures-lite/src/lib.rs`: /bb02/src/rust/../../external/vendor/futures-lite/src/lib.rs: unsupported Rust item macro 'pin_project!'
- `/bb02/src/rust/../../external/vendor/secp256k1/src/lib.rs`: /bb02/src/rust/../../external/vendor/secp256k1/src/lib.rs: cyclic Rust glob imports
- `/bb02/src/rust/../../external/vendor/cortex-m/src/lib.rs`: /bb02/src/rust/../../external/vendor/cortex-m/src/lib.rs: unsupported Cargo glob item 'embedded_hal::prelude::_embedded_hal_PwmPin'
- `/bb02/src/rust/../../external/vendor/hmac/src/lib.rs`: /bb02/src/rust/../../external/vendor/hmac/src/lib.rs: unsupported Rust macro fragment 'vis'
- `/bb02/src/rust/../../external/vendor/sha2/src/lib.rs`: /bb02/src/rust/../../external/vendor/sha2/src/lib.rs: unsupported Rust macro fragment 'vis'
- `/bb02/src/rust/../../external/vendor/poly1305/src/lib.rs`: /bb02/src/rust/../../external/vendor/poly1305/src/lib.rs: unsupported Rust type 'Poly1305'
- `/bb02/src/rust/../../external/vendor/x25519-dalek/src/lib.rs`: /bb02/src/rust/../../external/vendor/x25519-dalek/src/lib.rs: unsupported Rust type 'SharedSecret'
- `/bb02/src/rust/bitbox02-sys/src/lib.rs`: /bb02/src/rust/bitbox02-sys/src/lib.rs: a declaration on line 27 may shadow a primitive type
- `/bb02/src/rust/../../external/vendor/chacha20poly1305/src/lib.rs`: /bb02/src/rust/../../external/vendor/chacha20poly1305/src/lib.rs: expected a name, found '::'
- `/bb02/src/qtouch/qtouch.c`: /bb02/src/qtouch/qtouch.c:115: expected ']' but found '...'

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 27 cverif-false-alarm.

- `lv_font_get_glyph_dsc_fmt_txt` at 0x113e0: memory at return: 4-byte value stored at (r1 + 20): source gives 0x0, binary gives 0x80 for r0=0x115a60 r1=0x64204f8 r2=0x9 mem[0x24]=0x20 mem[0x25]=0x00 mem[0x26]=0x00 mem[0x27]=0x00 mem[0x28]=0xdf mem[0x29]=0x7f mem[0x2a]=0x7c mem[0x2b]=0xdc (**cverif-false-alarm**, rust-aliasing-off)
- `util_utf8_copy` at 0x117e8: binary calls rust_util_bytes, which the source does not call at this point (**cverif-false-alarm**, lto-ipa-callers)
- `util_utf8_strlcpy` at 0x1184c: memory at return: 1-byte value stored at r0: source gives 0x63, binary gives 0x0 for r0=0x1bf7f r1=0x0 mem[0x1bf7f]=0x63 (**cverif-false-alarm**, lto-ipa-callers)
- `spi_mem_sector_erase` at 0x11ba0: binary writes 4 byte(s) of the peripheral register at 0x41008014 (instruction at 0x10366) where the source makes no such access (**cverif-false-alarm**, lto-ipa-callers)
- `sd_write_bin` at 0x11ebc: binary executes `mrs primask` where the source is calling strlen (**cverif-false-alarm**, sd-strlen-pending)
- `sd_load_bin` at 0x11f40: binary executes `mrs primask` where the source is calling strlen (**cverif-false-alarm**, sd-strlen-pending)
- `sd_erase_file_in_subdir` at 0x120c4: binary executes `mrs primask` where the source is calling strlen (**cverif-false-alarm**, sd-strlen-pending)
- `trinary_input_char_set_alphabet` at 0x14f94: memory at call #1 to sniprintf: 2-byte value stored at (((((r0 - mem0.32[(r0 + 12)]) == 0x1e7) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x277) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x278) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x279) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x27a) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x273) ? 0 : (((r0 - mem0.32[(... + 12)]) == 0x274) ? 0 : (((r0 - mem0.32[...]) == 0x275) ? 0 : (((... - ...) == 0x276) ? 0 : ((... == ...) ? 0 : (... ? ... : ...))))))))))) :: ((((r0 - mem0.32[(r0 + 12)]) == 0x1e8) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x278) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x279) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x27a) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x27b) ? 0 : (((r0 - mem0.32[(... + 12)]) == 0x274) ? 0 : (((r0 - mem0.32[...]) == 0x275) ? 0 : (((... - ...) == 0x276) ? 0 : ((... == ...) ? 0 : (... ? ... : ...)))))))))) :: ((((r0 - mem0.32[(r0 + 12)]) == 0x1e9) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x279) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x27a) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x27b) ? 0 : (((r0 - mem0.32[(... + 12)]) == 0x27c) ? 0 : (((r0 - mem0.32[...]) == 0x275) ? 0 : (((... - ...) == 0x276) ? 0 : ((... == ...) ? 0 : (... ? ... : ...))))))))) :: (((r0 - mem0.32[(r0 + 12)]) == 0x1ea) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x27a) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x27b) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x27c) ? 0 : (((r0 - mem0.32[(... + 12)]) == 0x27d) ? 0 : (((r0 - mem0.32[...]) == 0x276) ? 0 : (((... - ...) == 0x277) ? 0 : ((... == ...) ? 0 : (... ? ... : ...)))))))))))) + 504): source gives 0x1, binary gives 0x0 for r0=0x5803fe4 r1=0x1c8dea75 ret1:strlen=0x0 mem[0x5803ff0]=0xfc mem[0x5803ff1]=0x3d mem[0x5803ff2]=0x80 mem[0x5803ff3]=0x05 (**cverif-false-alarm**, rust-aliasing-off)
- `trinary_choice_create` at 0x16754: binary traps (the access at 0x16774 is at an address that is not a multiple of 4, which faults on every M-profile core) where the source is calling malloc (**cverif-false-alarm**, malloc-alignment)
- `atecc_monotonic_increments_remaining` at 0x1b164: binary returns without calling calib_counter_read (**cverif-false-alarm**, lto-units-not-bundled)
- `atecc_model` at 0x1b288: binary returns without calling calib_info (**cverif-false-alarm**, lto-units-not-bundled)
- `optiga_crypt_hmac_verify` at 0x1d338: binary returns without calling pal_os_memset (**cverif-false-alarm**, lto-units-not-bundled)
- `mbedtls_md_starts` at 0x1f270: return value: source gives 0xffffaf00, binary gives 0x0 for r0=0x0 mem[0x0]=0x00 mem[0x1]=0x00 mem[0x2]=0x00 mem[0x3]=0x80 mem[0x80000004]=0x05 (**cverif-false-alarm**, lto-ipa-callers)
- `mbedtls_md_free` at 0x1fae8: memory at return: 4-byte value stored at r0: source gives 0x100, binary gives 0x0 for r0=0x0 mem[0x0]=0x00 mem[0x1]=0x01 mem[0x2]=0x00 mem[0x3]=0x00 (**cverif-false-alarm**, lto-ipa-callers)
- `calib_execute_command` at 0x202dc: binary returns without calling atwake (**cverif-false-alarm**, lto-units-not-bundled)
- `calib_random` at 0x20550: binary returns without calling atca_trace (**cverif-false-alarm**, lto-units-not-bundled)
- `calib_read_zone` at 0x205c8: binary returns without calling atca_trace (**cverif-false-alarm**, lto-units-not-bundled)
- `secp256k1_fe_impl_from_storage` at 0x827a2: memory at return: 4-byte value stored at (r0 + 4): source gives 0x3912180, binary gives 0x39121bd for r0=0xfd9120c r1=0xfd9120c mem[0xfd9120c]=0x00 mem[0xfd9120d]=0x00 mem[0xfd9120e]=0x00 mem[0xfd9120f]=0xf4 mem[0xfd91210]=0x86 mem[0xfd91211]=0x44 mem[0xfd91212]=0x0e mem[0xfd91213]=0x00 (**cverif-false-alarm**, rust-aliasing-off)
- `_rand_sync_read_data` at 0x8bd1c: binary omits the source's 1-byte read of the volatile object at (mem0.32[r0] + 10) (**cverif-false-alarm**, unit-facts-arm-acle)
- `_usb_d_dev_ep_trans` at 0x8d10c: memory at `dmb` (event #4): 4-byte value stored at 0x20009e40: source gives 0x51d703ff, binary gives 0x11d703ff for r0=0x20009e50 mem[0x20009e4c]=0x4c mem[0x20009e4d]=0x02 mem[0x20009e4e]=0x00 mem[0x20009e4f]=0x00 mem[0x20009e50]=0xff mem[0x20009e51]=0x03 mem[0x20009e52]=0xd7 mem[0x20009e53]=0x11 (**cverif-false-alarm**, unit-facts-arm-acle)
- `_usb_d_dev_ep_get_status` at 0x8d250: memory at return: 4-byte value stored at r1: source gives 0x258c1011, binary gives 0x258c1811 for r1=0x20009e3c mem[0x20009e44]=0x11 mem[0x20009e45]=0x18 mem[0x20009e46]=0x8c mem[0x20009e47]=0x25 mem[0x20009e53]=0x08 (**cverif-false-alarm**, unit-facts-arm-acle)
- `__NVIC_EnableIRQ` at 0x8d4a8: memory at return: 4-byte value stored at (4*zext32(sext27(r0:16[15:5])) - 536813312): source gives 0x0, binary gives 0x1 for any input (**cverif-false-alarm**, unit-facts-arm-acle)
- `__NVIC_DisableIRQ` at 0x8d4c0: binary executes `dsb`, which the source does not do at this point (**cverif-false-alarm**, unit-facts-arm-acle)
- `__NVIC_ClearPendingIRQ` at 0x8d4e0: memory at return: 4-byte value stored at (4*zext32(sext27(r0:16[15:5])) - 536812928): source gives 0x0, binary gives 0x1 for any input (**cverif-false-alarm**, unit-facts-arm-acle)
- `usbdc_cb_ctl_done` at 0x8dfc4: memory at return: 1-byte value stored at 0x2000a0fa: source gives 0x3, binary gives 0x4 for r2=0x2000a0f8 mem[0x2000a0ec]=0x00 mem[0x2000a0ed]=0x00 mem[0x2000a0ee]=0x00 mem[0x2000a0ef]=0x00 mem[0x2000a0f8]=0x00 mem[0x2000a0f9]=0x09 mem[0x2000a0fa]=0x00 mem[0x2000a0fb]=0x80 (**cverif-false-alarm**, unit-facts-arm-acle)
- `usbdc_start` at 0x8e42c: memory at return: 1-byte value stored at 0x2000a0fc: source gives 0xb0, binary gives 0xa0 for r0=0x2000a0e0 mem[0x2000a0e0]=0xda mem[0x2000a0e1]=0xa0 mem[0x2000a0e2]=0x00 mem[0x2000a0e3]=0x20 mem[0x2000a0e7]=0xb0 mem[0x2000a0fa]=0x00 (**cverif-false-alarm**, rust-aliasing-off)
- `_mci_sync_start_read_blocks` at 0x8eb9c: binary reads 2 byte(s) of the volatile object at (mem0.32[r0] + 50) (instruction at 0x8eaf4) where the source does not (**cverif-false-alarm**, rust-aliasing-off)

## Constant time

Functions marked constant time by the specs `ct/secp256k1-zkp.ct` (0 marks placed; 1 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.


## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://github.com/BitBoxSwiss/bitbox02-firmware/releases/download/firmware/v9.30.0/firmware-bitbox02-multi.v9.30.0.signed.bin`, sha256 `f2516d28ddcacc53b4d6a09fd84528033a8cd3059908086f5ce08224c96a0a46` |
| source | https://github.com/BitBoxSwiss/bitbox02-firmware.git, tag `firmware/v9.30.0`, commit `943f863a5e29fbd23788676dc75a106100789406` (the commit the vendor's release metadata names) |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `c9908014296631d01345891b7cbc40fcddb46e34ea1548710ddb8e99a2a0e7a0`) |
| bundle | 150 translation units linked into the firmware (from the link map the build wrote); 40 linked inputs without C source (Rust, toolchain libraries, embedded binaries) |
| toolchain | arm-none-eabi-gcc (Arm GNU Toolchain 15.2.Rel1 (Build arm-15.86)) 15.2.1 20251203; arm-none-eabi-gcc (Arm GNU Toolchain 15.2.Rel1 (Build arm-15.86)) 15.2.1 20251203 |
| extract | code at 0x10000, 656820 bytes; every published byte is in a section of the ELF verified |
| verify | cverif on the published bytes, 1 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link map. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | initialised data | other | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|---:|
| Rust | 385124 | 0 | 562 | 0 | 103194 | 488880 | 74.4% |
| C, link-time optimised (-flto) | 68020 | 0 | 2328 | 612 | 12540 | 83500 | 12.7% |
| C | 65002 | 0 | 0 | 0 | 4841 | 69843 | 10.6% |
| toolchain libraries (newlib, libgcc) | 2866 | 0 | 80 | 8 | 6154 | 9108 | 1.4% |
| no source (libqtm_acq_samd51_0x000f.a(sam_acq_g_samd51.o)) | 2574 | 0 | 1 | 0 | 46 | 2621 | 0.4% |
| no source (libqtm_touch_key_cm4_0x0002.a(sam_touch_key_g_cm4.o)) | 1484 | 0 | 0 | 0 | 0 | 1484 | 0.2% |
| no source (libqtm_binding_layer_cm4_0x0005.a(sam_binding_layer_g_cm4.o)) | 612 | 0 | 0 | 0 | 0 | 612 | 0.1% |
| linker fill | 0 | 586 | 0 | 0 | 0 | 586 | 0.1% |
| no source (crtbegin.o) | 140 | 0 | 0 | 0 | 0 | 140 | 0.0% |
| no source (thumbv7em-none-eabi.o)) | 14 | 0 | 0 | 0 | 0 | 14 | 0.0% |
| embedded binary .fini | 0 | 0 | 0 | 12 | 0 | 12 | 0.0% |
| embedded binary .init | 0 | 0 | 0 | 12 | 0 | 12 | 0.0% |
| embedded binary .fini_array | 0 | 0 | 0 | 4 | 0 | 4 | 0.0% |
| embedded binary .init_array | 0 | 0 | 0 | 4 | 0 | 4 | 0.0% |
| total |  |  |  |  |  | 656820 | |

Binaries embedded in the image (the published bytes):

- `.init` at 0xaf9d8, 4 bytes, sha256 `49f493c919ad7ce5b02fc6c6c6d87d37947d03d1e7de7e5106a40897f39f3580`
- `.init` at 0xaf9dc, 8 bytes, sha256 `6b4fa78e4edaf0797a92d2ec59978befe7019efe201b7cad3d6ea81fb9173db3`
- `.init_array` at 0xaf9e4, 4 bytes, sha256 `5dc5f7a552939ba5e9f34ab50be00feaf7e2b928955efcd0b2e89b071e47065b`
- `.fini` at 0xaf9e8, 4 bytes, sha256 `49f493c919ad7ce5b02fc6c6c6d87d37947d03d1e7de7e5106a40897f39f3580`
- `.fini` at 0xaf9ec, 8 bytes, sha256 `6b4fa78e4edaf0797a92d2ec59978befe7019efe201b7cad3d6ea81fb9173db3`
- `.fini_array` at 0xaf9f4, 4 bytes, sha256 `9ebbc2a8fe509c8d6009c93b6b4bd4da621db6bc7b036a95407937d580d09927`
