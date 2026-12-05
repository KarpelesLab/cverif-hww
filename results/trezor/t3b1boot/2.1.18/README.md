# trezor/t3b1boot 2.1.18

Verified on 2026-12-05 with cverif 0.1.4.

## Result

| | |
|---|---|
| functions | 507 proved, 63 bounded, 37 mismatch, 7 inconclusive, 21 unsupported |
| code bytes proved | 48880 of 106757 (45.8%) |
| source statements and branches proved | 6517 of 9949 (65.5%) |
| initialised data | 36 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 37 cverif-false-alarm.

- `fw_check` at 0xc015fd8: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `fw_run_prepare` at 0xc016130: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `main` at 0xc0163c0: binary calls screen_boot_stage_1 where the source is calling erase_storage (**cverif-false-alarm**, boot-command-64bit)
- `fw_on_headers` at 0xc016860: binary calls secret_keys_present_any where the source is calling hash_processor_sha256_init (**cverif-false-alarm**, boot-command-64bit)
- `recv_msg_initialize` at 0xc017d78: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `recv_msg_get_features` at 0xc017dcc: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `recv_msg_wipe_device` at 0xc017e20: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `recv_msg_firmware_erase` at 0xc017ed8: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_varint32_eof` at 0xc018400: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `pb_read` at 0xc0184b0: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_varint` at 0xc018534: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_tag` at 0xc0185b0: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `pb_make_string_substream` at 0xc018694: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_bool` at 0xc018704: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_svarint` at 0xc018740: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_fixed32` at 0xc01878c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_fixed64` at 0xc0187c4: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `decode_basic_field` at 0xc018800: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `decode_field` at 0xc018b14: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `USBD_StdDevReq` at 0xc01b2c4: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `read_vendor_header` at 0xc01bf00: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `HAL_DMAEx_List_Start` at 0xc01dae8: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `HAL_DMAEx_List_Start_IT` at 0xc01db90: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `HAL_DMAEx_List_InsertNode_Tail` at 0xc01dda0: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `HAL_DMAEx_List_SetCircularMode` at 0xc01dee4: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `bootargs_set` at 0xc022314: memory at return: 4-byte value stored at 0x3002ff04: source gives 0x0, binary gives 0x80000006 for r1=0x80000006 mem[0x300325fc]=0x00 (**cverif-false-alarm**, boot-command-64bit)
- `bootargs_init` at 0xc0223b0: memory at return: 4-byte value stored at 0x3003262c: source gives 0x7fffffff, binary gives 0x80000000 for mem[0x3002ff04]=0x00 mem[0x3002ff05]=0x00 mem[0x3002ff06]=0x00 mem[0x3002ff07]=0x80 mem[0x3003262c]=0xff mem[0x3003262d]=0xff mem[0x3003262e]=0xff mem[0x3003262f]=0x7f (**cverif-false-alarm**, boot-command-64bit)
- `__assert_impl` at 0xc023554: argument 1 of call #1 to strlen: source gives 0x40000, binary gives 0xc029d42 for r0=0x40000 (**cverif-false-alarm**, icf-fatal-error)
- `curve25519_contract` at 0xc0251b0: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `ed25519_cosi_combine_publickeys` at 0xc0260c4: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `expand256_modm` at 0xc02680c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `__aeabi_memclr` at 0xc027b1e: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0x4 for r0=0xffffffff r1=0x1 mem[0xffffffff]=0x04 (**cverif-false-alarm**, aeabi-mem)
- `__aeabi_memclr4` at 0xc027b2a: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0x4 for r0=0xffffffff r1=0x1 mem[0xffffffff]=0x04 (**cverif-false-alarm**, aeabi-mem)
- `__aeabi_memcpy` at 0xc027b36: memory at return: 1-byte value stored at r0: source gives 0x20, binary gives 0xc for r0=0xffffffff r1=0xc6081048 r2=0x1 mem[0xc6081048]=0x20 mem[0xffffffff]=0x0c (**cverif-false-alarm**, aeabi-mem)
- `__aeabi_memcpy4` at 0xc027b42: memory at return: 1-byte value stored at r0: source gives 0x20, binary gives 0xc for r0=0xffffffff r1=0xc6081048 r2=0x1 mem[0xc6081048]=0x20 mem[0xffffffff]=0x0c (**cverif-false-alarm**, aeabi-mem)
- `memcpy` at 0xc027b7a: memory at return: 1-byte value stored at r0: source gives 0x28, binary gives 0x14 for r0=0xffffffff r1=0x40085048 r2=0x1 mem[0x40085048]=0x28 mem[0xffffffff]=0x14 (**cverif-false-alarm**, aeabi-mem)
- `memset` at 0xc027b86: memory at return: 1-byte value stored at r0: source gives 0x10, binary gives 0x1 for r0=0xffffffff r1=0x10 r2=0x1 mem[0xffffffff]=0x01 (**cverif-false-alarm**, aeabi-mem)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/trezor-storage.ct` (5 marks placed; 60 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 2 bounded, 2 proved, 1 violation.

- `memzero`: argument 1 of the call to explicit_bzero points to secret memory, and explicit_bzero is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/memzero.c:55) (**cverif-false-alarm**, ct-memzero)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://data.trezor.io/bootloader/t3b1/bootloader-t3b1-2.1.18.bin`, sha256 `92e0c8e10f1093e9be65cbb21c520d0643076ebc426cd36b67a822a84ec19db1` |
| header | the signed header's code hashes match the code |
| source | https://github.com/trezor/trezor-firmware.git, tag `core/bl2.1.18`, commit `57998a4f71472781387b03b1b7c2260e9d406557` |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `12623c97c27e6dd54a658a224ff5f82b815e53196ce00983cd176da74ee4bad3`) |
| bundle | 105 translation units linked into the firmware (from the link map the build wrote); 8 linked inputs without C source (Rust, toolchain libraries, embedded binaries) |
| toolchain | arm-none-eabi-gcc (Arm GNU Toolchain 13.3.Rel1 (Build arm-13.24)) 13.3.1 20240614 |
| extract | code at 0xc010400, 130048 bytes; every published byte is in a section of the ELF verified |
| verify | cverif on the published bytes, 6 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link map. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | header | initialised data | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|---:|
| C | 71844 | 0 | 0 | 318 | 5448 | 77610 | 59.2% |
| Rust | 22258 | 0 | 0 | 0 | 6642 | 28900 | 22.0% |
| linker fill | 0 | 21443 | 0 | 0 | 0 | 21443 | 16.4% |
| assembly | 624 | 0 | 1024 | 0 | 0 | 1648 | 1.3% |
| Rust compiler_builtins (toolchain) | 1352 | 0 | 0 | 0 | 0 | 1352 | 1.0% |
| toolchain libraries (newlib, libgcc) | 118 | 0 | 0 | 0 | 0 | 118 | 0.1% |
| total |  |  |  |  |  | 131071 | |
