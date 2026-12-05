# trezor/t2t1boot 2.1.16

Verified on 2026-12-05 with cverif 0.1.4.

## Result

| | |
|---|---|
| functions | 445 proved, 67 bounded, 42 mismatch, 4 inconclusive, 19 unsupported |
| code bytes proved | 41119 of 123027 (33.4%) |
| source statements and branches proved | 5341 of 9341 (57.2%) |
| initialised data | 111 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 42 cverif-false-alarm.

- `blake2s_init_param` at 0x8022634: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `curve25519_contract` at 0x8023e30: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `ed25519_cosi_combine_publickeys` at 0x8024520: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `expand256_modm` at 0x80254b8: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `recv_msg_initialize` at 0x8027d74: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `recv_msg_get_features` at 0x8027dc8: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `recv_msg_wipe_device` at 0x8027e1c: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `recv_msg_ping` at 0x8027e70: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `recv_msg_firmware_erase` at 0x8027ed4: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `recv_msg_firmware_upload` at 0x8027f68: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_read` at 0x802872c: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_varint` at 0x80287cc: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_tag` at 0x8028858: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_skip_field` at 0x80288a0: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_make_string_substream` at 0x802894c: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_bool` at 0x80289d0: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_svarint` at 0x8028a0c: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_fixed32` at 0x8028a58: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_fixed64` at 0x8028a90: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `decode_basic_field` at 0x8028acc: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_encode_submessage` at 0x8029798: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `encode_field` at 0x8029a20: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `drbg_random8` at 0x802afc0: binary executes `dmb` where the source is calling __atomic_test_and_set (**cverif-false-alarm**, atomics)
- `rdi_handler` at 0x802b0a4: binary executes `dmb` where the source is calling __atomic_test_and_set (**cverif-false-alarm**, atomics)
- `bootargs_init` at 0x802bd74: memory at return: 4-byte value stored at 0x10004744: source gives 0x1, binary gives 0x0 for mem[0x1000400c]=0xff mem[0x1000400d]=0xff mem[0x1000400e]=0xff mem[0x1000400f]=0x7f mem[0x100046c4]=0xff mem[0x100046c5]=0xff mem[0x100046c6]=0xff mem[0x100046c7]=0x7f (**cverif-false-alarm**, boot-command-64bit)
- `HAL_PCD_MspInit` at 0x802d9f4: binary reads 4 byte(s) of the peripheral register at 0x40023830 (instruction at 0x802da12) where the source makes no such access (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_MspDeInit` at 0x802db08: binary reads 4 byte(s) of the peripheral register at 0x40023834 (instruction at 0x802db12) where the source makes no such access (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_SetupStageCallback` at 0x802db40: binary calls USBD_LL_StallEP, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_DataOutStageCallback` at 0x802db4c: binary calls <indirect call>, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_DataInStageCallback` at 0x802db5e: binary calls <indirect call>, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_SOFCallback` at 0x802db6e: binary calls <indirect call>, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_ResetCallback` at 0x802db76: binary calls USBD_LL_OpenEP, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_SuspendCallback` at 0x802db96: memory at return: 1-byte value stored at (mem0.32[(r0 + 1004)] + 509): source gives 0x7f, binary gives 0x80 for r0=0x808080ab mem[0x1000400c]=0x80 mem[0x1000400d]=0x80 mem[0x1000400e]=0x80 mem[0x1000400f]=0x80 mem[0x100046c4]=0x80 mem[0x100046c5]=0x80 mem[0x100046c6]=0x80 mem[0x100046c7]=0x80 (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_ResumeCallback` at 0x802db9e: memory at return: 1-byte value stored at (mem0.32[(r0 + 1004)] + 508): source gives 0x7f, binary gives 0x80 for r0=0x808081a5 mem[0x1000400c]=0x80 mem[0x1000400d]=0x80 mem[0x1000400e]=0x80 mem[0x1000400f]=0x80 mem[0x100046c4]=0x80 mem[0x100046c5]=0x80 mem[0x100046c6]=0x80 mem[0x100046c7]=0x80 (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_DisconnectCallback` at 0x802dbbe: binary calls <indirect call>, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `USBD_StdDevReq` at 0x802e068: binary executes `dmb` where the source is calling __atomic_test_and_set (**cverif-false-alarm**, atomics)
- `memcpy` at 0x8038de6: memory at return: 1-byte value stored at r0: source gives 0x12, binary gives 0x1 for r0=0xffffffff r1=0x822a1048 r2=0x1 mem[0x822a1048]=0x12 mem[0xffffffff]=0x01 (**cverif-false-alarm**, aeabi-mem)
- `memset` at 0x80390de: memory at return: 1-byte value stored at r0: source gives 0x10, binary gives 0x0 for r0=0xffffffff r1=0x10 r2=0x1 mem[0xffffffff]=0x00 (**cverif-false-alarm**, aeabi-mem)
- `__aeabi_memcpy` at 0x8039130: memory at return: 1-byte value stored at r0: source gives 0x20, binary gives 0x2 for r0=0xffffffff r1=0x6281048 r2=0x1 mem[0x6281048]=0x20 mem[0xffffffff]=0x02 (**cverif-false-alarm**, aeabi-mem)
- `__aeabi_memcpy4` at 0x8039154: memory at return: 1-byte value stored at r0: source gives 0x20, binary gives 0x2 for r0=0xffffffff r1=0x6281048 r2=0x1 mem[0x6281048]=0x20 mem[0xffffffff]=0x02 (**cverif-false-alarm**, aeabi-mem)
- `__aeabi_memclr` at 0x803919e: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0x4 for r0=0xffffffff r1=0x1 mem[0xffffffff]=0x04 (**cverif-false-alarm**, aeabi-mem)
- `__aeabi_memclr4` at 0x80391b8: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0x4 for r0=0xffffffff r1=0x1 mem[0xffffffff]=0x04 (**cverif-false-alarm**, aeabi-mem)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/trezor-storage.ct` (4 marks placed; 61 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 2 bounded, 1 proved, 1 violation.

- `memzero`: argument 1 of the call to explicit_bzero points to secret memory, and explicit_bzero is not known to be constant time (vendor/trezor-crypto/memzero.c:55) (**cverif-false-alarm**, ct-memzero)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://data.trezor.io/bootloader/t2t1/bootloader-t2t1-2.1.16.bin`, sha256 `0ffdbe7bb21af230d8577af763fe0b9ab12a65fc1c91a6356e87b9ce46336a90` |
| header | the signed header's code hashes match the code |
| source | https://github.com/trezor/trezor-firmware.git, tag `core/bl2.1.16`, commit `764df17ae7827be6dfb19e545f2faa6685e96773` |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `4b53eded9a7a680bcfe0770be647b7d1a95587991acee38bcd81e220e97c71ce`) |
| bundle | 144 translation units linked into the firmware; relink with a map identical; 15 linked inputs without source (toolchain libraries) |
| toolchain | arm-none-eabi-gcc (Arm GNU Toolchain 13.3.Rel1 (Build arm-13.24)) 13.3.1 20240614 |
| extract | code at 0x8020400, 127488 bytes; every published byte is in a section of the ELF verified |
| verify | cverif on the published bytes, 1 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link map. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | header | initialised data | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|---:|
| C | 69878 | 0 | 0 | 450 | 5630 | 75958 | 59.1% |
| Rust | 31466 | 0 | 0 | 4 | 18834 | 50304 | 39.1% |
| assembly | 432 | 0 | 1024 | 0 | 0 | 1456 | 1.1% |
| linker fill | 0 | 543 | 0 | 0 | 0 | 543 | 0.4% |
| toolchain libraries (newlib, libgcc) | 170 | 0 | 0 | 80 | 0 | 250 | 0.2% |
| total |  |  |  |  |  | 128511 | |
