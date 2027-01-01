# bitbox/bitbox02-multi 9.30.0

Verified on 2027-01-02 with cverif 0.2.11.

## Result

| | |
|---|---|
| functions | 766 proved, 128 bounded, 23 mismatch, 28 inconclusive, 149 unsupported |
| code bytes proved | 115226 of 645495 (17.9%) |
| source statements and branches proved | 12443 of 19026 (65.4%) |
| initialised data | 280 objects compared, 0 differ |
| source files cverif could not read | 2 (their functions are not verified; listed below) |

### Source files not read

- `/bb02/src/rust/../../external/vendor/bip39/src/lib.rs`: /bb02/src/rust/../../external/vendor/bip39/src/lib.rs: unexpanded Rust derive 'Zeroize'
- `/bb02/src/qtouch/qtouch.c`: /bb02/src/qtouch/qtouch.c:115: expected ']' but found '...'

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 23 cverif-false-alarm.

- `util_utf8_copy` at 0x117e8: binary calls _RNvNtNtCs5vsvttNGqS8_4core3str8converts9from_utf8, which the source does not call at this point (**cverif-false-alarm**, lto-ipa-callers)
- `util_utf8_strlcpy` at 0x1184c: memory at return: 1-byte value stored at r0: source gives 0x80, binary gives 0x0 for r0=0x8000003e r1=0x0 r2=0x0 mem[0x20008c88]=0x00 mem[0x20008c89]=0x00 mem[0x20008c8a]=0x00 mem[0x20008c8b]=0x00 mem[0x8000003e]=0x80 (**cverif-false-alarm**, lto-ipa-callers)
- `spi_mem_sector_erase` at 0x11ba0: binary writes 4 byte(s) of the peripheral register at 0x41008014 (instruction at 0x10366) where the source makes no such access (**cverif-false-alarm**, lto-ipa-callers)
- `_gpio_set_pin_function` at 0x127ec: binary omits the source's 1-byte read of the volatile object at (zext32(r0[4:0]) + 128*zext32(r0[12:5]) + 1090551872) (**cverif-false-alarm**, lto-ipa-callers)
- `gpio_set_pin_direction` at 0x12868: memory at return: 4-byte value stored at (128*zext32(r0:8[7:5]) + 1090551812): source gives 0x0, binary gives 0x1 for mem[0x20008c88]=0x00 mem[0x20008c89]=0x00 mem[0x20008c8a]=0x00 mem[0x20008c8b]=0x00 (**cverif-false-alarm**, lto-ipa-callers)
- `screen_print_debug` at 0x12f68: value written to the volatile object at 0xe000e014: source writes 0x203cc0, binary writes 0xffffff (**cverif-false-alarm**, lto-ipa-callers)
- `memory_multisig_set_by_hash` at 0x13730: binary calls memcmp where the source is calling strlen (**cverif-false-alarm**, strlens-folded)
- `_on_event` at 0x14e7c: memory at the call of __stack_chk_fail: 4-byte value stored at (mem0.32[(r1 + 12)] + 506): source gives 0x0, binary gives 0x1 for r0=0x81fbffc r1=0x9cfbefc ret0:strlen=0x1 mem[0x81fbffc]=0x03 mem[0x81fc000]=0x10 mem[0x81fc004]=0x18 mem[0x81fc005]=0x00 mem[0x9cfbd00]=0x10 mem[0x9cfbef6]=0x01 mem[0x9cfbef7]=0x00 mem[0x9cfbef8]=0x00 (**cverif-false-alarm**, stack-guard-callee)
- `screen_process_waiting_switch_to_logo` at 0x16204: memory at return: 4-byte value stored at (ret3:malloc + 8): source gives 0x0, binary gives 0x80080 for ret2:malloc=0x30e504a8 ret3:malloc=0x2288 mem[0x228c]=0x00 mem[0x228d]=0x00 mem[0x228e]=0x04 mem[0x228f]=0xa2 mem[0x2290]=0xbe mem[0x2291]=0x00 mem[0x2292]=0x08 mem[0x2293]=0x00 (**cverif-false-alarm**, malloc-overlap-static)
- `_ble_clear_product` at 0x172e4: binary calls rust_util_bytes_mut where the source is calling rust_da14531_set_product (**cverif-false-alarm**, rust-folded-bytes)
- `usb_frame_process` at 0x17e04: memory at return: 1-byte value stored at (r1 + 7620): source gives 0x0, binary gives 0x2 for r0=0x7fffefcc r1=0x80000000 ret0:memset=0x80000000 ret1:memcpy=0x80000000 mem[0x20007464]=0x00 mem[0x20007465]=0x00 mem[0x20007466]=0x00 mem[0x20007467]=0x10 mem[0x2000746c]=0x00 mem[0x2000746d]=0x00 mem[0x2000746e]=0x00 mem[0x2000746f]=0x00 (**cverif-false-alarm**, memset-over-1024)
- `da14531_protocol_format` at 0x19638: binary calls rust_util_bytes_mut where the source is calling rust_da14531_protocol_format (**cverif-false-alarm**, rust-folded-bytes)
- `atecc_setup` at 0x1ab04: memory at call #2 to malloc: 4-byte value stored at ret0:malloc: source gives 0x0, binary gives 0x8 for r0=0x400031f1 ret0:malloc=0x20000af8 ret1:malloc=0x0 mem[0x20000af8]=0x08 mem[0x20000af9]=0x00 mem[0x20000afa]=0x00 mem[0x20000afb]=0x00 mem[0x200087b8]=0x00 mem[0x200087b9]=0x00 mem[0x200087ba]=0x00 mem[0x200087bb]=0x00 (**cverif-false-alarm**, malloc-block-unescaped)
- `optiga_comms_transceive` at 0x1c6d0: binary calls <indirect call>, which the source does not call at this point (**cverif-false-alarm**, lto-ipa-callers)
- `optiga_ops_util_read_metadata_sync` at 0x1cbd8: return value: source gives 0x303, binary gives 0x305 for r0=0x69f00004 r2=0x0 r3=0x223db38 mem[0x20008c88]=0x00 mem[0x20008c89]=0x00 mem[0x20008c8a]=0x00 mem[0x20008c8b]=0x00 mem[0x69f00018]=0x00 mem[0x69f00019]=0x00 mem[0x69f0001a]=0xf0 mem[0x69f0001b]=0x69 (**cverif-false-alarm**, lto-ipa-callers)
- `optiga_ops_util_write_metadata_sync` at 0x1ce54: return value: source gives 0x303, binary gives 0x305 for r0=0x40000040 r2=0x0 mem[0x20008c88]=0x00 mem[0x20008c89]=0x00 mem[0x20008c8a]=0x00 mem[0x20008c8b]=0x00 mem[0x40000054]=0xcc mem[0x40000055]=0x15 mem[0x40000056]=0x0d mem[0x40000057]=0x48 (**cverif-false-alarm**, lto-ipa-callers)
- `da14531_protocol_poll` at 0x1d698: binary calls rust_util_bytes_mut where the source is calling rust_bytequeue_try_put_slice (**cverif-false-alarm**, rust-folded-bytes)
- `mbedtls_md_starts` at 0x1f270: return value: source gives 0xffffaf00, binary gives 0x0 for r0=0x0 mem[0x0]=0x00 mem[0x1]=0x00 mem[0x2]=0x00 mem[0x3]=0x80 mem[0x20008c88]=0x00 mem[0x20008c89]=0x00 mem[0x20008c8a]=0x00 mem[0x20008c8b]=0x00 (**cverif-false-alarm**, lto-ipa-callers)
- `mbedtls_md_free` at 0x1fae8: memory at return: 4-byte value stored at r0: source gives 0x10000, binary gives 0x0 for r0=0x0 mem[0x0]=0x00 mem[0x1]=0x00 mem[0x2]=0x01 mem[0x3]=0x00 mem[0x10004]=0x89 mem[0x20008c88]=0x00 mem[0x20008c89]=0x00 mem[0x20008c8a]=0x00 (**cverif-false-alarm**, lto-ipa-callers)
- `mbedtls_md_update` at 0x1fc90: return value: source gives 0xffffaf00, binary gives 0x0 for r0=0x0 r1=0x7f218a20 r2=0x0 mem[0x0]=0x8c mem[0x1]=0x8a mem[0x2]=0x21 mem[0x3]=0xff mem[0x20008c88]=0x00 mem[0x20008c89]=0x00 mem[0x20008c8a]=0x00 mem[0x20008c8b]=0x00 (**cverif-false-alarm**, lto-ipa-callers)
- `mbedtls_md_hmac_reset` at 0x1fd28: binary traps (the access at 0x1f28e is at an address that is not a multiple of 4, which faults on every M-profile core) where the source does not (**cverif-false-alarm**, lto-ipa-callers)
- `mbedtls_md_finish` at 0x1fd50: binary calls memset, which the source does not call at this point (**cverif-false-alarm**, lto-ipa-callers)
- `ifx_i2c_dl_send_frame_internal` at 0x1ff34: memory at return: 1-byte value stored at mem0.32[(r0 + 280)]: source gives 0xce, binary gives 0x0 for r0=0x82034010 mem[0x20008c88]=0x00 mem[0x20008c89]=0x00 mem[0x20008c8a]=0x00 mem[0x20008c8b]=0x00 mem[0x82034128]=0x00 mem[0x82034129]=0x00 mem[0x8203412a]=0x00 mem[0x8203412b]=0x40 (**cverif-false-alarm**, lto-ipa-callers)

## Constant time

Functions marked constant time by the specs `ct/secp256k1-zkp.ct` (0 marks placed; 1 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.


## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://github.com/BitBoxSwiss/bitbox02-firmware/releases/download/firmware/v9.30.0/firmware-bitbox02-multi.v9.30.0.signed.bin`, sha256 `f2516d28ddcacc53b4d6a09fd84528033a8cd3059908086f5ce08224c96a0a46` |
| source | https://github.com/BitBoxSwiss/bitbox02-firmware.git, tag `firmware/v9.30.0`, commit `943f863a5e29fbd23788676dc75a106100789406` (the commit the vendor's release metadata names) |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `c9908014296631d01345891b7cbc40fcddb46e34ea1548710ddb8e99a2a0e7a0`) |
| bundle | 187 translation units linked into the firmware (from the link map the build wrote); 40 linked inputs without C source (Rust, toolchain libraries, embedded binaries) |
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
