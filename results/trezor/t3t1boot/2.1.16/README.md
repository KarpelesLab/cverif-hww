# trezor/t3t1boot 2.1.16

Verified on 2026-12-05 with cverif 0.1.4.

## Result

| | |
|---|---|
| functions | 491 proved, 79 bounded, 39 mismatch, 4 inconclusive, 24 unsupported |
| code bytes proved | 47349 of 124971 (37.9%) |
| source statements and branches proved | 6237 of 9924 (62.8%) |
| initialised data | 124 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm. Analysis: [findings.md](findings.md).

Verdicts: 38 cverif-false-alarm, 1 unspecified-behaviour.

- `curve25519_contract` at 0xc012d40: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `ed25519_cosi_combine_publickeys` at 0xc013430: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `recv_msg_initialize` at 0xc016d28: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `recv_msg_get_features` at 0xc016d7c: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `recv_msg_wipe_device` at 0xc016dd0: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `recv_msg_ping` at 0xc016e24: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `recv_msg_firmware_erase` at 0xc016e88: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `recv_msg_firmware_upload` at 0xc016f1c: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_read` at 0xc017738: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_varint` at 0xc0177d8: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_tag` at 0xc017864: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_skip_field` at 0xc0178ac: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_make_string_substream` at 0xc017958: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_bool` at 0xc0179dc: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_svarint` at 0xc017a18: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_fixed32` at 0xc017a64: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_fixed64` at 0xc017a9c: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `decode_basic_field` at 0xc017ad8: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_encode_submessage` at 0xc01879c: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `HAL_DMAEx_List_Start_IT` at 0xc019628: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `bootargs_set` at 0xc01d174: memory at return: 4-byte value stored at 0x3002ff04: source gives 0x0, binary gives 0x80000006 for r1=0x80000006 mem[0x30030028]=0x9c mem[0x30030029]=0x7f mem[0x3003002a]=0xf5 mem[0x3003002b]=0x59 mem[0x30030740]=0xf7 mem[0x30030741]=0xff mem[0x30030742]=0xff mem[0x30030743]=0x7f (**cverif-false-alarm**, boot-command-64bit)
- `bootargs_init` at 0xc01d210: memory at return: 4-byte value stored at 0x300307cc: source gives 0x7fffffff, binary gives 0x80000000 for mem[0x3002ff04]=0x00 mem[0x3002ff05]=0x00 mem[0x3002ff06]=0x00 mem[0x3002ff07]=0x80 mem[0x30030028]=0xff mem[0x30030029]=0x7f mem[0x3003002a]=0xaa mem[0x3003002b]=0xaa (**cverif-false-alarm**, boot-command-64bit)
- `HAL_PCD_MspInit` at 0xc01f140: binary reads 4 byte(s) of the peripheral register at 0x56020c8c (instruction at 0xc01f15c) where the source makes no such access (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_MspDeInit` at 0xc01f240: binary reads 4 byte(s) of the peripheral register at 0x56020c8c (instruction at 0xc01f24a) where the source makes no such access (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_SetupStageCallback` at 0xc01f26c: binary calls USBD_LL_StallEP, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_DataOutStageCallback` at 0xc01f278: binary calls <indirect call>, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_DataInStageCallback` at 0xc01f28a: binary calls <indirect call>, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_SOFCallback` at 0xc01f29a: binary calls <indirect call>, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_ResetCallback` at 0xc01f2a2: binary calls USBD_LL_OpenEP, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_SuspendCallback` at 0xc01f2c2: memory at return: 1-byte value stored at (mem0.32[(r0 + 1288)] + 509): source gives 0x7f, binary gives 0x80 for r0=0x80207f26 mem[0x30030028]=0x80 mem[0x30030029]=0x80 mem[0x3003002a]=0xa0 mem[0x3003002b]=0x80 mem[0x30030740]=0x80 mem[0x30030741]=0x80 mem[0x30030742]=0x80 mem[0x30030743]=0x80 (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_ResumeCallback` at 0xc01f2ca: memory at return: 1-byte value stored at (mem0.32[(r0 + 1288)] + 508): source gives 0x7f, binary gives 0x80 for r0=0x80808a7e mem[0x30030028]=0x80 mem[0x30030029]=0x80 mem[0x3003002a]=0x80 mem[0x3003002b]=0x80 mem[0x30030740]=0x80 mem[0x30030741]=0x80 mem[0x30030742]=0x80 mem[0x30030743]=0x80 (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_DisconnectCallback` at 0xc01f2ea: binary calls <indirect call>, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `fb_queue_take` at 0xc020d70: memory at `msr primask` (event #3): 2-byte value stored at (r0 + 2*zext32(mem2.8[(r0 + 4)])): source gives 0xff00, binary gives 0xff01 for r0=0x61fa mem[0x61fe]=0x02 mem[0x61ff]=0x7e mem[0x30030028]=0x9f mem[0x30030029]=0x7f mem[0x3003002a]=0x1f mem[0x3003002b]=0x84 mem[0x30030740]=0x00 mem[0x30030741]=0x00 (**unspecified-behaviour**, fb-queue-index)
- `memcpy` at 0xc029a56: memory at return: 1-byte value stored at r0: source gives 0xc, binary gives 0x82 for r0=0xffffffff r1=0xc2081008 r2=0x1 mem[0xc2081008]=0x0c mem[0xffffffff]=0x82 (**cverif-false-alarm**, aeabi-mem)
- `memset` at 0xc029abc: memory at return: 1-byte value stored at r0: source gives 0x84, binary gives 0x0 for r0=0xffffffff r1=0x84 r2=0x1 mem[0xffffffff]=0x00 (**cverif-false-alarm**, aeabi-mem)
- `__aeabi_memcpy` at 0xc029b0e: memory at return: 1-byte value stored at r0: source gives 0x1, binary gives 0x0 for r0=0xffffffff r1=0x46281088 r2=0x1 mem[0x46281088]=0x01 mem[0xffffffff]=0x00 (**cverif-false-alarm**, aeabi-mem)
- `__aeabi_memcpy4` at 0xc029b32: memory at return: 1-byte value stored at r0: source gives 0x1, binary gives 0x0 for r0=0xffffffff r1=0x46281088 r2=0x1 mem[0x46281088]=0x01 mem[0xffffffff]=0x00 (**cverif-false-alarm**, aeabi-mem)
- `__aeabi_memclr` at 0xc029b70: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0x10 for r0=0xffffffff r1=0x1 mem[0xffffffff]=0x10 (**cverif-false-alarm**, aeabi-mem)
- `__aeabi_memclr4` at 0xc029b8a: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0x10 for r0=0xffffffff r1=0x1 mem[0xffffffff]=0x10 (**cverif-false-alarm**, aeabi-mem)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/trezor-storage.ct` (4 marks placed; 61 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 2 bounded, 1 proved, 1 violation.

- `memzero`: argument 1 of the call to explicit_bzero points to secret memory, and explicit_bzero is not known to be constant time (vendor/trezor-crypto/memzero.c:55) (**cverif-false-alarm**, ct-memzero)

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
