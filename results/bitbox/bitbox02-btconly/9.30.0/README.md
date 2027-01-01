# bitbox/bitbox02-btconly 9.30.0

Verified on 2027-01-02 with cverif 0.2.11.

## Result

| | |
|---|---|
| functions | 719 proved, 117 bounded, 23 mismatch, 27 inconclusive, 115 unsupported |
| code bytes proved | 109323 of 502461 (21.8%) |
| source statements and branches proved | 11961 of 18298 (65.4%) |
| initialised data | 256 objects compared, 0 differ |
| source files cverif could not read | 2 (their functions are not verified; listed below) |

### Source files not read

- `/bb02/src/rust/../../external/vendor/bip39/src/lib.rs`: /bb02/src/rust/../../external/vendor/bip39/src/lib.rs: unexpanded Rust derive 'Zeroize'
- `/bb02/src/qtouch/qtouch.c`: /bb02/src/qtouch/qtouch.c:115: expected ']' but found '...'

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 23 cverif-false-alarm.

- `util_utf8_copy` at 0x117e8: binary calls _RNvNtNtCs5vsvttNGqS8_4core3str8converts9from_utf8, which the source does not call at this point (**cverif-false-alarm**, lto-ipa-callers)
- `util_utf8_strlcpy` at 0x1184c: memory at return: 1-byte value stored at r0: source gives 0x80, binary gives 0x0 for r0=0x8000003e r1=0x0 r2=0x0 mem[0x200037d8]=0x00 mem[0x200037d9]=0x00 mem[0x200037da]=0x00 mem[0x200037db]=0x00 mem[0x8000003e]=0x80 (**cverif-false-alarm**, lto-ipa-callers)
- `spi_mem_sector_erase` at 0x11ba0: binary writes 4 byte(s) of the peripheral register at 0x41008014 (instruction at 0x10366) where the source makes no such access (**cverif-false-alarm**, lto-ipa-callers)
- `_gpio_set_pin_function` at 0x1279c: binary omits the source's 1-byte read of the volatile object at (zext32(r0[4:0]) + 128*zext32(r0[12:5]) + 1090551872) (**cverif-false-alarm**, lto-ipa-callers)
- `gpio_set_pin_direction` at 0x12818: memory at return: 4-byte value stored at (128*zext32(r0:8[7:5]) + 1090551812): source gives 0x0, binary gives 0x1 for mem[0x200037d8]=0x00 mem[0x200037d9]=0x00 mem[0x200037da]=0x00 mem[0x200037db]=0x00 (**cverif-false-alarm**, lto-ipa-callers)
- `screen_print_debug` at 0x12ed4: value written to the volatile object at 0xe000e014: source writes 0xa4cb80, binary writes 0xffffff (**cverif-false-alarm**, lto-ipa-callers)
- `hww_setup` at 0x133e4: binary traps (the access at 0x13436 is at an address that is not a multiple of 4, which faults on every M-profile core) where the source does not (**cverif-false-alarm**, malloc-alignment)
- `memory_multisig_set_by_hash` at 0x13724: binary calls memcmp where the source is calling strlen (**cverif-false-alarm**, strlens-folded)
- `_on_event` at 0x14db4: memory at the call of __stack_chk_fail: 4-byte value stored at (mem0.32[(r1 + 12)] + 506): source gives 0x0, binary gives 0x4 for r0=0xd4a0017c r1=0x53f00178 ret0:strlen=0x1 mem[0x20000e4c]=0xd8 mem[0x200037d8]=0x00 mem[0x200037d9]=0x00 mem[0x200037da]=0x00 mem[0x200037db]=0x00 mem[0x200062fc]=0xff mem[0x200062fc]=0xff mem[0x200062fd]=0xff (**cverif-false-alarm**, stack-guard-callee)
- `screen_process_waiting_switch_to_logo` at 0x1613c: memory at return: 4-byte value stored at (ret3:malloc + 8): source gives 0x0, binary gives 0x832e00 for ret2:malloc=0xef0 ret3:malloc=0x848080 mem[0xe064]=0x01 mem[0x848084]=0x00 mem[0x848085]=0x00 mem[0x848086]=0x00 mem[0x848087]=0x00 mem[0x848088]=0x3e mem[0x848089]=0x2e mem[0x84808a]=0x83 (**cverif-false-alarm**, malloc-overlap-static)
- `_ble_clear_product` at 0x1721c: binary calls rust_util_bytes_mut where the source is calling rust_da14531_set_product (**cverif-false-alarm**, rust-folded-bytes)
- `mbedtls_md_starts` at 0x17854: return value: source gives 0xffffaf00, binary gives 0x0 for r0=0x0 mem[0x0]=0x00 mem[0x1]=0x00 mem[0x2]=0x00 mem[0x3]=0x80 mem[0x200037d8]=0x00 mem[0x200037d9]=0x00 mem[0x200037da]=0x00 mem[0x200037db]=0x00 (**cverif-false-alarm**, lto-ipa-callers)
- `da14531_protocol_format` at 0x1934c: binary calls rust_util_bytes_mut where the source is calling rust_da14531_protocol_format (**cverif-false-alarm**, rust-folded-bytes)
- `atecc_setup` at 0x1a58c: memory at call #2 to malloc: 4-byte value stored at ret0:malloc: source gives 0x0, binary gives 0x20 for r0=0x8941a499 ret0:malloc=0x20000890 ret1:malloc=0x0 mem[0x20000890]=0x20 mem[0x20000891]=0x00 mem[0x20000892]=0x00 mem[0x20000893]=0x00 mem[0x200037d8]=0x00 mem[0x200037d9]=0x00 mem[0x200037da]=0x00 mem[0x200037db]=0x00 (**cverif-false-alarm**, malloc-block-unescaped)
- `mbedtls_md_free` at 0x1bb48: memory at return: 4-byte value stored at r0: source gives 0x10000, binary gives 0x0 for r0=0x0 mem[0x0]=0x00 mem[0x1]=0x00 mem[0x2]=0x01 mem[0x3]=0x00 mem[0x10004]=0xa1 mem[0x200037d8]=0x00 mem[0x200037d9]=0x00 mem[0x200037da]=0x00 (**cverif-false-alarm**, lto-ipa-callers)
- `mbedtls_md_update` at 0x1bcf0: return value: source gives 0xffffaf00, binary gives 0x0 for r0=0x0 r1=0xf62e5b3e r2=0x0 mem[0x0]=0x60 mem[0x1]=0xfb mem[0x2]=0x2e mem[0x3]=0x76 mem[0x200037d8]=0x00 mem[0x200037d9]=0x00 mem[0x200037da]=0x00 mem[0x200037db]=0x00 (**cverif-false-alarm**, lto-ipa-callers)
- `mbedtls_md_hmac_reset` at 0x1bd88: binary traps (the access at 0x17872 is at an address that is not a multiple of 4, which faults on every M-profile core) where the source does not (**cverif-false-alarm**, lto-ipa-callers)
- `mbedtls_md_finish` at 0x1bdb0: binary calls memset, which the source does not call at this point (**cverif-false-alarm**, lto-ipa-callers)
- `optiga_comms_transceive` at 0x1c944: binary calls <indirect call>, which the source does not call at this point (**cverif-false-alarm**, lto-ipa-callers)
- `optiga_ops_util_read_metadata_sync` at 0x1ce4c: return value: source gives 0x303, binary gives 0x305 for r0=0x7b8 r2=0x0 r3=0x1f003c22 mem[0x7cc]=0x0c mem[0x7cd]=0x54 mem[0x7ce]=0x2f mem[0x7cf]=0x00 mem[0x7d8]=0x01 mem[0x7d9]=0x00 mem[0x200037d8]=0x00 mem[0x200037d9]=0x00 (**cverif-false-alarm**, lto-ipa-callers)
- `optiga_ops_util_write_metadata_sync` at 0x1d0c8: return value: source gives 0x303, binary gives 0x305 for r0=0x40000070 r2=0x0 mem[0x200037d8]=0x00 mem[0x200037d9]=0x00 mem[0x200037da]=0x00 mem[0x200037db]=0x00 mem[0x40000084]=0x3c mem[0x40000085]=0x00 mem[0x40000086]=0x00 mem[0x40000087]=0x00 (**cverif-false-alarm**, lto-ipa-callers)
- `da14531_protocol_poll` at 0x1dad4: binary calls rust_util_bytes_mut where the source is calling rust_bytequeue_try_put_slice (**cverif-false-alarm**, rust-folded-bytes)
- `f_opendir` at 0x6babc: argument 2 of call #3 to clst2sect: source gives 0x401000, binary gives 0x40000000 for r0=0x1a06df9c r1=0xa4e81cc6 ret0:mount_volume=0x0 ret1:follow_path=0x0 ret2:clst2sect=0x0 ret2:move_window=0x0 ret3:ld_32=0x8000000 mem[0x1a06df9c]=0xbc mem[0x1a06df9d]=0xdf mem[0x1a06df9e]=0x06 mem[0x1a06df9f]=0x1a mem[0x1a06dfa2]=0x90 mem[0x1a06dfa4]=0x07 mem[0x1a06dfa5]=0x10 mem[0x1a06dfa6]=0x40 (**cverif-false-alarm**, fatfs-overlap)

## Constant time

Functions marked constant time by the specs `ct/secp256k1-zkp.ct` (0 marks placed; 2 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.


## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://github.com/BitBoxSwiss/bitbox02-firmware/releases/download/firmware/v9.30.0/firmware-bitbox02-btconly.v9.30.0.signed.bin`, sha256 `6a70af6c83bcb047b431866b86c5a81dafdb859a17a486424ff9d63d2bfffa4c` |
| source | https://github.com/BitBoxSwiss/bitbox02-firmware.git, tag `firmware/v9.30.0`, commit `943f863a5e29fbd23788676dc75a106100789406` (the commit the vendor's release metadata names) |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `ff28d3eb0eaf3bdbb4440fe5a525e8ea5a1e0fbc3d8de345f3de16cdfea6f697`) |
| bundle | 184 translation units linked into the firmware (from the link map the build wrote); 40 linked inputs without C source (Rust, toolchain libraries, embedded binaries) |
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
