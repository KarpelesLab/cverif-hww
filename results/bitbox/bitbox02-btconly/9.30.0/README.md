# bitbox/bitbox02-btconly 9.30.0

Verified on 2026-12-29 with cverif 0.2.9.

## Result

| | |
|---|---|
| functions | 460 proved, 90 bounded, 26 mismatch, 27 inconclusive, 143 unsupported |
| code bytes proved | 61778 of 500353 (12.3%) |
| source statements and branches proved | 6790 of 15007 (45.2%) |
| initialised data | 83 objects compared, 0 differ |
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

Verdicts: 26 cverif-false-alarm.

- `lv_font_get_glyph_dsc_fmt_txt` at 0x113e0: memory at return: 4-byte value stored at (r1 + 20): source gives 0x20, binary gives 0x0 for r0=0x20004a0c r1=0x79b0004 r2=0x9 mem[0x20021a4]=0x01 mem[0x20021a5]=0x00 mem[0x20021a6]=0x00 mem[0x20021a7]=0x00 mem[0x20021a8]=0xec mem[0x20021a9]=0xff mem[0x20021aa]=0x96 mem[0x20021ab]=0x07 (**cverif-false-alarm**, rust-aliasing-off)
- `util_utf8_copy` at 0x117e8: binary calls rust_util_bytes, which the source does not call at this point (**cverif-false-alarm**, lto-ipa-callers)
- `util_utf8_strlcpy` at 0x1184c: memory at return: 1-byte value stored at r0: source gives 0x3, binary gives 0x0 for r0=0x1bf7f r1=0x0 mem[0x1bf7f]=0x03 (**cverif-false-alarm**, lto-ipa-callers)
- `spi_mem_sector_erase` at 0x11ba0: binary writes 4 byte(s) of the peripheral register at 0x41008014 (instruction at 0x10366) where the source makes no such access (**cverif-false-alarm**, lto-ipa-callers)
- `sd_write_bin` at 0x11e80: binary executes `mrs primask` where the source is calling strlen (**cverif-false-alarm**, sd-strlen-pending)
- `sd_load_bin` at 0x11f04: binary executes `mrs primask` where the source is calling strlen (**cverif-false-alarm**, sd-strlen-pending)
- `sd_erase_file_in_subdir` at 0x12088: binary executes `mrs primask` where the source is calling strlen (**cverif-false-alarm**, sd-strlen-pending)
- `trinary_input_char_set_alphabet` at 0x14ecc: memory at call #1 to sniprintf: 2-byte value stored at (((((r0 - mem0.32[(r0 + 12)]) == 0x1e7) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x277) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x278) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x279) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x27a) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x273) ? 0 : (((r0 - mem0.32[(... + 12)]) == 0x274) ? 0 : (((r0 - mem0.32[...]) == 0x275) ? 0 : (((... - ...) == 0x276) ? 0 : ((... == ...) ? 0 : (... ? ... : ...))))))))))) :: ((((r0 - mem0.32[(r0 + 12)]) == 0x1e8) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x278) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x279) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x27a) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x27b) ? 0 : (((r0 - mem0.32[(... + 12)]) == 0x274) ? 0 : (((r0 - mem0.32[...]) == 0x275) ? 0 : (((... - ...) == 0x276) ? 0 : ((... == ...) ? 0 : (... ? ... : ...)))))))))) :: ((((r0 - mem0.32[(r0 + 12)]) == 0x1e9) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x279) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x27a) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x27b) ? 0 : (((r0 - mem0.32[(... + 12)]) == 0x27c) ? 0 : (((r0 - mem0.32[...]) == 0x275) ? 0 : (((... - ...) == 0x276) ? 0 : ((... == ...) ? 0 : (... ? ... : ...))))))))) :: (((r0 - mem0.32[(r0 + 12)]) == 0x1ea) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x27a) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x27b) ? 0 : (((r0 - mem0.32[(r0 + 12)]) == 0x27c) ? 0 : (((r0 - mem0.32[(... + 12)]) == 0x27d) ? 0 : (((r0 - mem0.32[...]) == 0x276) ? 0 : (((... - ...) == 0x277) ? 0 : ((... == ...) ? 0 : (... ? ... : ...)))))))))))) + 504): source gives 0x1, binary gives 0x0 for r0=0x102001e8 r1=0xaeefed24 ret1:strlen=0x0 mem[0x102001f4]=0x00 mem[0x102001f5]=0x00 mem[0x102001f6]=0x20 mem[0x102001f7]=0x10 (**cverif-false-alarm**, rust-aliasing-off)
- `trinary_choice_create` at 0x1668c: binary traps (the access at 0x166ac is at an address that is not a multiple of 4, which faults on every M-profile core) where the source is calling malloc (**cverif-false-alarm**, malloc-alignment)
- `mbedtls_md_starts` at 0x17854: return value: source gives 0xffffaf00, binary gives 0x0 for r0=0x0 mem[0x0]=0x00 mem[0x1]=0x00 mem[0x2]=0x00 mem[0x3]=0x80 mem[0x80000004]=0x05 (**cverif-false-alarm**, lto-ipa-callers)
- `atecc_monotonic_increments_remaining` at 0x1adc8: binary returns without calling calib_counter_read (**cverif-false-alarm**, lto-units-not-bundled)
- `atecc_model` at 0x1ae68: binary returns without calling calib_info (**cverif-false-alarm**, lto-units-not-bundled)
- `mbedtls_md_free` at 0x1bb48: memory at return: 4-byte value stored at r0: source gives 0x100, binary gives 0x0 for r0=0x0 mem[0x0]=0x00 mem[0x1]=0x01 mem[0x2]=0x00 mem[0x3]=0x00 (**cverif-false-alarm**, lto-ipa-callers)
- `optiga_crypt_hmac_verify` at 0x1d5ac: binary returns without calling pal_os_memset (**cverif-false-alarm**, lto-units-not-bundled)
- `calib_execute_command` at 0x1ed5c: binary returns without calling atwake (**cverif-false-alarm**, lto-units-not-bundled)
- `calib_random` at 0x1efd0: binary returns without calling atca_trace (**cverif-false-alarm**, lto-units-not-bundled)
- `secp256k1_fe_impl_from_storage` at 0x6d79a: memory at return: 4-byte value stored at (r0 + 4): source gives 0x23052c0, binary gives 0x23052e0 for r0=0x36188410 r1=0x36188410 mem[0x36188410]=0x00 mem[0x36188411]=0x00 mem[0x36188412]=0x00 mem[0x36188413]=0x80 mem[0x36188414]=0x4b mem[0x36188415]=0xc1 mem[0x36188416]=0x08 mem[0x36188417]=0x00 (**cverif-false-alarm**, rust-aliasing-off)
- `_rand_sync_read_data` at 0x76b9c: binary omits the source's 1-byte read of the volatile object at (mem0.32[r0] + 10) (**cverif-false-alarm**, unit-facts-arm-acle)
- `_usb_d_dev_ep_trans` at 0x77f8c: memory at `dmb` (event #4): 4-byte value stored at 0x20007e2c: source gives 0x51fd03ff, binary gives 0x11fd03ff for r0=0x20007e3c mem[0x20007e38]=0x35 mem[0x20007e39]=0x02 mem[0x20007e3a]=0x00 mem[0x20007e3b]=0x00 mem[0x20007e3c]=0xff mem[0x20007e3d]=0x03 mem[0x20007e3e]=0xfd mem[0x20007e3f]=0x11 (**cverif-false-alarm**, unit-facts-arm-acle)
- `_usb_d_dev_ep_get_status` at 0x780d0: memory at return: 4-byte value stored at r1: source gives 0x3f185148, binary gives 0x3f185948 for r1=0x20007e28 mem[0x20007e30]=0x48 mem[0x20007e31]=0x49 mem[0x20007e32]=0x18 mem[0x20007e33]=0x3f mem[0x20007e3f]=0x08 (**cverif-false-alarm**, unit-facts-arm-acle)
- `__NVIC_EnableIRQ` at 0x78328: memory at return: 4-byte value stored at (4*zext32(sext27(r0:16[15:5])) - 536813312): source gives 0x0, binary gives 0x1 for any input (**cverif-false-alarm**, unit-facts-arm-acle)
- `__NVIC_DisableIRQ` at 0x78340: binary executes `dsb`, which the source does not do at this point (**cverif-false-alarm**, unit-facts-arm-acle)
- `__NVIC_ClearPendingIRQ` at 0x78360: memory at return: 4-byte value stored at (4*zext32(sext27(r0:16[15:5])) - 536812928): source gives 0x0, binary gives 0x1 for any input (**cverif-false-alarm**, unit-facts-arm-acle)
- `usbdc_cb_ctl_done` at 0x78e44: memory at return: 1-byte value stored at 0x200080e6: source gives 0x3, binary gives 0x4 for r2=0x200080e4 mem[0x200080d8]=0x00 mem[0x200080d9]=0x00 mem[0x200080da]=0x00 mem[0x200080db]=0x00 mem[0x200080e4]=0x00 mem[0x200080e5]=0x09 mem[0x200080e6]=0x00 mem[0x200080e7]=0x80 (**cverif-false-alarm**, unit-facts-arm-acle)
- `usbdc_start` at 0x792ac: memory at return: 1-byte value stored at 0x200080e8: source gives 0xa4, binary gives 0x24 for r0=0x200080cc mem[0x200080cc]=0xf0 mem[0x200080cd]=0xff mem[0x200080ce]=0x00 mem[0x200080cf]=0x20 mem[0x200080d3]=0xa4 mem[0x200080e6]=0x00 mem[0x2000fff7]=0x24 (**cverif-false-alarm**, rust-aliasing-off)
- `_mci_sync_start_read_blocks` at 0x79a1c: binary reads 2 byte(s) of the volatile object at (mem0.32[r0] + 50) (instruction at 0x79974) where the source does not (**cverif-false-alarm**, rust-aliasing-off)

## Constant time

Functions marked constant time by the specs `ct/secp256k1-zkp.ct` (0 marks placed; 2 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.


## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://github.com/BitBoxSwiss/bitbox02-firmware/releases/download/firmware/v9.30.0/firmware-bitbox02-btconly.v9.30.0.signed.bin`, sha256 `6a70af6c83bcb047b431866b86c5a81dafdb859a17a486424ff9d63d2bfffa4c` |
| source | https://github.com/BitBoxSwiss/bitbox02-firmware.git, tag `firmware/v9.30.0`, commit `943f863a5e29fbd23788676dc75a106100789406` (the commit the vendor's release metadata names) |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `ff28d3eb0eaf3bdbb4440fe5a525e8ea5a1e0fbc3d8de345f3de16cdfea6f697`) |
| bundle | 146 translation units linked into the firmware (from the link map the build wrote); 40 linked inputs without C source (Rust, toolchain libraries, embedded binaries) |
| toolchain | arm-none-eabi-gcc (Arm GNU Toolchain 15.2.Rel1 (Build arm-15.86)) 15.2.1 20251203; arm-none-eabi-gcc (Arm GNU Toolchain 15.2.Rel1 (Build arm-15.86)) 15.2.1 20251203 |
| extract | code at 0x10000, 512156 bytes; every published byte is in a section of the ELF verified |
| verify | cverif on the published bytes, 1 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link map. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | initialised data | other | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|---:|
| Rust | 305286 | 0 | 562 | 0 | 45938 | 351786 | 68.7% |
| C, link-time optimised (-flto) | 61914 | 0 | 2234 | 612 | 12150 | 76910 | 15.0% |
| C | 64626 | 0 | 0 | 0 | 4837 | 69463 | 13.6% |
| toolchain libraries (newlib, libgcc) | 2866 | 0 | 80 | 8 | 5653 | 8607 | 1.7% |
| no source (libqtm_acq_samd51_0x000f.a(sam_acq_g_samd51.o)) | 2574 | 0 | 1 | 0 | 46 | 2621 | 0.5% |
| no source (libqtm_touch_key_cm4_0x0002.a(sam_touch_key_g_cm4.o)) | 1484 | 0 | 0 | 0 | 0 | 1484 | 0.3% |
| no source (libqtm_binding_layer_cm4_0x0005.a(sam_binding_layer_g_cm4.o)) | 612 | 0 | 0 | 0 | 0 | 612 | 0.1% |
| linker fill | 0 | 487 | 0 | 0 | 0 | 487 | 0.1% |
| no source (crtbegin.o) | 140 | 0 | 0 | 0 | 0 | 140 | 0.0% |
| no source (thumbv7em-none-eabi.o)) | 14 | 0 | 0 | 0 | 0 | 14 | 0.0% |
| embedded binary .fini | 0 | 0 | 0 | 12 | 0 | 12 | 0.0% |
| embedded binary .init | 0 | 0 | 0 | 12 | 0 | 12 | 0.0% |
| embedded binary .fini_array | 0 | 0 | 0 | 4 | 0 | 4 | 0.0% |
| embedded binary .init_array | 0 | 0 | 0 | 4 | 0 | 4 | 0.0% |
| total |  |  |  |  |  | 512156 | |

Binaries embedded in the image (the published bytes):

- `.init` at 0x8c520, 4 bytes, sha256 `49f493c919ad7ce5b02fc6c6c6d87d37947d03d1e7de7e5106a40897f39f3580`
- `.init` at 0x8c524, 8 bytes, sha256 `6b4fa78e4edaf0797a92d2ec59978befe7019efe201b7cad3d6ea81fb9173db3`
- `.init_array` at 0x8c52c, 4 bytes, sha256 `5dc5f7a552939ba5e9f34ab50be00feaf7e2b928955efcd0b2e89b071e47065b`
- `.fini` at 0x8c530, 4 bytes, sha256 `49f493c919ad7ce5b02fc6c6c6d87d37947d03d1e7de7e5106a40897f39f3580`
- `.fini` at 0x8c534, 8 bytes, sha256 `6b4fa78e4edaf0797a92d2ec59978befe7019efe201b7cad3d6ea81fb9173db3`
- `.fini_array` at 0x8c53c, 4 bytes, sha256 `9ebbc2a8fe509c8d6009c93b6b4bd4da621db6bc7b036a95407937d580d09927`
