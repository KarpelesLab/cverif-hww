# trezor/t2b1boot 2.1.18

Verified on 2026-12-05 with cverif 0.1.4.

## Result

| | |
|---|---|
| functions | 455 proved, 65 bounded, 35 mismatch, 5 inconclusive, 16 unsupported |
| code bytes proved | 39473 of 97859 (40.3%) |
| source statements and branches proved | 5273 of 8983 (58.7%) |
| initialised data | 36 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 35 cverif-false-alarm.

- `fw_check` at 0x8025f2c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `fw_run_prepare` at 0x8026084: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `main` at 0x8026314: binary calls screen_boot_stage_1 where the source is calling erase_storage (**cverif-false-alarm**, boot-command-64bit)
- `fw_on_headers` at 0x80267a4: binary calls secret_bootloader_locked where the source is calling blake2s_Init (**cverif-false-alarm**, boot-command-64bit)
- `recv_msg_initialize` at 0x8027cd0: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `recv_msg_get_features` at 0x8027d24: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `recv_msg_wipe_device` at 0x8027d78: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `recv_msg_firmware_erase` at 0x8027e30: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_varint32_eof` at 0x8028354: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `pb_read` at 0x8028404: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_varint` at 0x8028488: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_tag` at 0x8028504: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `pb_make_string_substream` at 0x80285e8: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_bool` at 0x8028658: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_svarint` at 0x8028694: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_fixed32` at 0x80286e0: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_fixed64` at 0x8028718: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `decode_basic_field` at 0x8028754: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `decode_field` at 0x8028a6c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `USBD_StdDevReq` at 0x802b280: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `read_vendor_header` at 0x802bc68: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `drbg_random8` at 0x802c084: binary executes `dmb` where the source is calling __atomic_test_and_set (**cverif-false-alarm**, atomics)
- `rdi_handler` at 0x802c168: binary executes `dmb` where the source is calling __atomic_test_and_set (**cverif-false-alarm**, atomics)
- `bootargs_init` at 0x802f260: memory at return: 4-byte value stored at 0x100081fc: source gives 0x1, binary gives 0x0 for mem[0x100081fc]=0x01 mem[0x100081fd]=0x00 mem[0x100081fe]=0x00 mem[0x100081ff]=0x00 (**cverif-false-alarm**, boot-command-64bit)
- `__assert_impl` at 0x8030240: argument 1 of call #1 to strlen: source gives 0x40000, binary gives 0x8037aba for r0=0x40000 (**cverif-false-alarm**, icf-fatal-error)
- `blake2s_init_param` at 0x8031810: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `curve25519_contract` at 0x8033044: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `ed25519_cosi_combine_publickeys` at 0x8033f58: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `expand256_modm` at 0x80346a4: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, canary-alias)
- `__aeabi_memclr` at 0x80359b2: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0x2 for r0=0xffffffff r1=0x1 mem[0xffffffff]=0x02 (**cverif-false-alarm**, aeabi-mem)
- `__aeabi_memclr4` at 0x80359be: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0x2 for r0=0xffffffff r1=0x1 mem[0xffffffff]=0x02 (**cverif-false-alarm**, aeabi-mem)
- `__aeabi_memcpy` at 0x80359ca: memory at return: 1-byte value stored at r0: source gives 0x4, binary gives 0x42 for r0=0xffffffff r1=0x86181048 r2=0x1 mem[0x86181048]=0x04 mem[0xffffffff]=0x42 (**cverif-false-alarm**, aeabi-mem)
- `__aeabi_memcpy4` at 0x80359d6: memory at return: 1-byte value stored at r0: source gives 0x4, binary gives 0x42 for r0=0xffffffff r1=0x86181048 r2=0x1 mem[0x86181048]=0x04 mem[0xffffffff]=0x42 (**cverif-false-alarm**, aeabi-mem)
- `memcpy` at 0x8035a0e: memory at return: 1-byte value stored at r0: source gives 0x84, binary gives 0x40 for r0=0xffffffff r1=0x84481048 r2=0x1 mem[0x84481048]=0x84 mem[0xffffffff]=0x40 (**cverif-false-alarm**, aeabi-mem)
- `memset` at 0x8035a1a: memory at return: 1-byte value stored at r0: source gives 0xa2, binary gives 0x8 for r0=0xffffffff r1=0xa2 r2=0x1 mem[0xffffffff]=0x08 (**cverif-false-alarm**, aeabi-mem)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/trezor-storage.ct` (5 marks placed; 60 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 2 bounded, 2 proved, 1 violation.

- `memzero`: argument 1 of the call to explicit_bzero points to secret memory, and explicit_bzero is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/memzero.c:55) (**cverif-false-alarm**, ct-memzero)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://data.trezor.io/bootloader/t2b1/bootloader-t2b1-2.1.18.bin`, sha256 `2bd714bccce87b63a7cfcbf80cb0bbfebcb3464159ea1ebd61fd7ae67675b2e8` |
| header | the signed header's code hashes match the code |
| source | https://github.com/trezor/trezor-firmware.git, tag `core/bl2.1.18`, commit `57998a4f71472781387b03b1b7c2260e9d406557` |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `e29fe50e03477131ebdc44983e695d77c30e66386592f5fb1b597c2655878b9b`) |
| bundle | 98 translation units linked into the firmware (from the link map the build wrote); 8 linked inputs without C source (Rust, toolchain libraries, embedded binaries) |
| toolchain | arm-none-eabi-gcc (Arm GNU Toolchain 13.3.Rel1 (Build arm-13.24)) 13.3.1 20240614 |
| extract | code at 0x8020400, 100352 bytes; every published byte is in a section of the ELF verified |
| verify | cverif on the published bytes, 6 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link map. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | header | initialised data | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|---:|
| C | 63474 | 0 | 0 | 290 | 5090 | 68854 | 67.9% |
| Rust | 22274 | 0 | 0 | 0 | 6642 | 28916 | 28.5% |
| assembly | 432 | 0 | 1024 | 0 | 0 | 1456 | 1.4% |
| Rust compiler_builtins (toolchain) | 1352 | 0 | 0 | 0 | 0 | 1352 | 1.3% |
| linker fill | 0 | 679 | 0 | 0 | 0 | 679 | 0.7% |
| toolchain libraries (newlib, libgcc) | 118 | 0 | 0 | 0 | 0 | 118 | 0.1% |
| total |  |  |  |  |  | 101375 | |
