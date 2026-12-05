# trezor/t3w1boot 2.1.16

Verified on 2026-12-05 with cverif 0.1.4.

## Result

| | |
|---|---|
| functions | 762 proved, 126 bounded, 59 mismatch, 7 inconclusive, 28 unsupported |
| code bytes proved | 81046 of 208636 (38.8%) |
| source statements and branches proved | 10549 of 16039 (65.8%) |
| initialised data | 174 objects compared, 1 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 51 cverif-false-alarm, 8 unspecified-behaviour.

- `curve25519_contract` at 0xc024ba8: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `ed25519_cosi_combine_publickeys` at 0xc025298: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `expand256_modm` at 0xc02622c: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `recv_msg_initialize` at 0xc0296b8: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `recv_msg_get_features` at 0xc02970c: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `recv_msg_wipe_device` at 0xc029760: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `recv_msg_ping` at 0xc0297b4: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `recv_msg_firmware_erase` at 0xc029818: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `recv_msg_firmware_upload` at 0xc0298ac: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_read` at 0xc02a270: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_varint` at 0xc02a310: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_tag` at 0xc02a39c: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_skip_field` at 0xc02a3e4: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_make_string_substream` at 0xc02a490: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_bool` at 0xc02a514: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_svarint` at 0xc02a550: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_fixed32` at 0xc02a59c: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_decode_fixed64` at 0xc02a5d4: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `decode_basic_field` at 0xc02a610: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `pb_encode_submessage` at 0xc02b2d4: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `HAL_DMAEx_List_Start_IT` at 0xc02c5e4: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `HAL_TIM_OnePulse_ConfigChannel` at 0xc030b94: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `bootargs_set` at 0xc032b40: memory at return: 4-byte value stored at 0x30000004: source gives 0x0, binary gives 0x80000006 for r1=0x80000006 mem[0x300c0028]=0x9c mem[0x300c0029]=0x7f mem[0x300c002a]=0xf5 mem[0x300c002b]=0x59 mem[0x300c0798]=0xf7 mem[0x300c0799]=0xff mem[0x300c079a]=0xff mem[0x300c079b]=0x7f (**cverif-false-alarm**, boot-command-64bit)
- `bootargs_init` at 0xc032bdc: memory at return: 4-byte value stored at 0x300c0824: source gives 0x7fffffff, binary gives 0x80000000 for mem[0x30000004]=0x00 mem[0x30000005]=0x00 mem[0x30000006]=0x00 mem[0x30000007]=0x80 mem[0x300c0028]=0xff mem[0x300c0029]=0x7f mem[0x300c002a]=0xaa mem[0x300c002b]=0xaa (**cverif-false-alarm**, boot-command-64bit)
- `reboot_to_off` at 0xc032c18: memory at call #1 to call_with_new_stack: 4-byte value stored at 0x30000004: source gives 0x0, binary gives 0x2 for mem[0x300c0028]=0xff mem[0x300c0029]=0xff mem[0x300c002a]=0xff mem[0x300c002b]=0x7f mem[0x300c0798]=0xff mem[0x300c0799]=0xff mem[0x300c079a]=0xff mem[0x300c079b]=0x7f (**cverif-false-alarm**, boot-command-64bit)
- `reboot_with_rsod` at 0xc032c30: memory at call #1 to call_with_new_stack: 4-byte value stored at 0x300000c8: source gives 0x4000000, binary gives 0x0 for r0=0x2fffff44 mem[0x30000004]=0x00 mem[0x30000005]=0x00 mem[0x30000006]=0x00 mem[0x30000007]=0x04 mem[0x300c0028]=0x5c mem[0x300c0029]=0xbe mem[0x300c002a]=0x79 mem[0x300c002b]=0x59 (**cverif-false-alarm**, boot-command-64bit)
- `HAL_PCD_MspInit` at 0xc034c58: binary reads 4 byte(s) of the peripheral register at 0x56020c8c (instruction at 0xc034c74) where the source makes no such access (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_MspDeInit` at 0xc034d68: binary reads 4 byte(s) of the peripheral register at 0x56020c8c (instruction at 0xc034d72) where the source makes no such access (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_SetupStageCallback` at 0xc034d94: binary calls USBD_LL_StallEP, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_DataOutStageCallback` at 0xc034da0: binary calls <indirect call>, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_DataInStageCallback` at 0xc034db2: binary calls <indirect call>, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_SOFCallback` at 0xc034dc2: binary calls <indirect call>, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_ResetCallback` at 0xc034dca: binary calls USBD_LL_OpenEP, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_SuspendCallback` at 0xc034dea: memory at return: 1-byte value stored at (mem0.32[(r0 + 1288)] + 509): source gives 0x7f, binary gives 0x80 for r0=0x80808ace mem[0x300c0028]=0x80 mem[0x300c0029]=0x82 mem[0x300c002a]=0x80 mem[0x300c002b]=0x88 mem[0x300c0798]=0x80 mem[0x300c0799]=0x80 mem[0x300c079a]=0x80 mem[0x300c079b]=0x80 (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_ResumeCallback` at 0xc034df2: memory at return: 1-byte value stored at (mem0.32[(r0 + 1288)] + 508): source gives 0x7f, binary gives 0x80 for r0=0x80000096 mem[0x300c0028]=0x80 mem[0x300c0029]=0x80 mem[0x300c002a]=0xb0 mem[0x300c002b]=0x80 mem[0x300c0798]=0x80 mem[0x300c0799]=0x80 mem[0x300c079a]=0x80 mem[0x300c079b]=0x80 (**cverif-false-alarm**, weak-callbacks)
- `HAL_PCD_DisconnectCallback` at 0xc034e12: binary calls <indirect call>, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `LTDC_ER_IRQHandler` at 0xc036944: binary executes `mrs primask`, which the source does not do at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_LTDC_LineEventCallback` at 0xc037050: binary executes `mrs primask`, which the source does not do at this point (**cverif-false-alarm**, weak-callbacks)
- `fb_queue_take` at 0xc037220: memory at `msr primask` (event #3): 2-byte value stored at (r0 + 2*zext32(mem2.8[(r0 + 4)])): source gives 0xff00, binary gives 0xff01 for r0=0x1063fa mem[0x1063fe]=0x02 mem[0x1063ff]=0x7f mem[0x300c0028]=0x9f mem[0x300c0029]=0x7f mem[0x300c002a]=0x1f mem[0x300c002b]=0x84 mem[0x300c0798]=0x00 mem[0x300c0799]=0x00 (**unspecified-behaviour**, fb-queue-index)
- `rtc_get_timestamp` at 0xc0391ac: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `ble_write` at 0xc03a760: argument 2 of call #3 to memcpy: source gives 0xc800000e, binary gives 0x300c3490 for r0=0xc800000e ret3:nrf_send_msg=0x0 ret4:tsqueue_enqueue=0x0 mem[0x300c0028]=0x9c mem[0x300c0029]=0x7f mem[0x300c002a]=0xf5 mem[0x300c002b]=0x59 mem[0x300c0798]=0xf7 mem[0x300c0799]=0xff mem[0x300c079a]=0xff mem[0x300c079b]=0x7f (**cverif-false-alarm**, ble-write-memcpy)
- `HAL_SPI_RxCpltCallback` at 0xc03b940: binary calls nrf_spi_transfer_complete, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_SPI_TxRxCpltCallback` at 0xc03b944: binary calls nrf_spi_transfer_complete, which the source does not call at this point (**cverif-false-alarm**, weak-callbacks)
- `HAL_SPI_ErrorCallback` at 0xc03b948: binary executes `mrs primask`, which the source does not do at this point (**cverif-false-alarm**, weak-callbacks)
- `calc_ocv` at 0xc03ebc0: return value: source gives 0xa12f1a97, binary gives 0xa12f1a98 for r0=0x38 r1=0x4 s0=0xa9400d84 mem[0xc]=0x80 mem[0xd]=0x01 mem[0xe]=0x40 mem[0xf]=0x80 mem[0x10]=0x00 mem[0x11]=0x00 mem[0x12]=0x10 mem[0x13]=0x42 (**unspecified-behaviour**, fp-contract)
- `calc_soc_from_ocv` at 0xc03ec1e: return value: source gives 0xc7896ee1, binary gives 0xc7896ee0 for r0=0x4 r1=0x10 s0=0xc346c000 mem[0x8]=0x8b mem[0x9]=0x84 mem[0xa]=0x8b mem[0xb]=0x8a mem[0xc]=0x04 mem[0xd]=0x85 mem[0xe]=0x84 mem[0xf]=0x82 (**unspecified-behaviour**, fp-contract)
- `calc_ocv_slope` at 0xc03ec8a: return value: source gives 0xd85c35bd, binary gives 0xd85c35bf for r0=0x4 r1=0x4 s0=0x81400000 mem[0x8]=0x00 mem[0x9]=0x00 mem[0xa]=0x00 mem[0xb]=0x00 mem[0xc]=0x0d mem[0xd]=0x07 mem[0xe]=0xd1 mem[0xf]=0x00 (**unspecified-behaviour**, fp-contract)
- `battery_rint` at 0xc03ece8: return value: source gives 0x80583199, binary gives 0x805addc4 for r0=0x8080809c s0=0x41f40000 mem[0x300c0028]=0x80 mem[0x300c0029]=0x80 mem[0x300c002a]=0x80 mem[0x300c002b]=0x82 mem[0x300c0798]=0x80 mem[0x300c0799]=0x80 mem[0x300c079a]=0x80 mem[0x300c079b]=0x00 (**unspecified-behaviour**, fp-contract)
- `battery_meas_to_ocv` at 0xc03ed94: return value: source gives 0x8d106a6c, binary gives 0x8d106a6d for r0=0x800028 s0=0x80800001 s1=0x9e51c170 s2=0x1 mem[0x800004]=0x01 mem[0x800005]=0x00 mem[0x800006]=0x80 mem[0x800007]=0x80 mem[0x800008]=0xf7 mem[0x800009]=0x19 mem[0x80000a]=0xd9 mem[0x80000b]=0xb4 (**unspecified-behaviour**, fp-contract)
- `battery_ocv` at 0xc03edb8: return value: source gives 0x3f800002, binary gives 0x3f800004 for r0=0x58 s0=0x3f000001 s1=0xe6d82ef0 mem[0x44]=0x01 mem[0x45]=0x00 mem[0x46]=0x00 mem[0x47]=0x00 mem[0x48]=0x00 mem[0x49]=0x00 mem[0x4a]=0x80 mem[0x4b]=0x00 (**unspecified-behaviour**, fp-contract)
- `battery_ocv_slope` at 0xc03eea0: return value: source gives 0x196e75c, binary gives 0x196e75d for r0=0x808280d8 s0=0xc06ad800 s1=0xe07bf859 mem[0x300c0028]=0xbe mem[0x300c0029]=0xac mem[0x300c002a]=0x85 mem[0x300c002b]=0x00 mem[0x300c0798]=0x85 mem[0x300c0799]=0x0e mem[0x300c079a]=0x89 mem[0x300c079b]=0x06 (**unspecified-behaviour**, fp-contract)
- `battery_model_init` at 0xc03f060: binary executes `mrs ipsr`, which the source does not do at this point (**cverif-false-alarm**, canary-alias)
- `memcpy` at 0xc049f76: memory at return: 1-byte value stored at r0: source gives 0x8, binary gives 0x0 for r0=0xffffffff r1=0x86281008 r2=0x1 mem[0x86281008]=0x08 mem[0xffffffff]=0x00 (**cverif-false-alarm**, aeabi-mem)
- `memmove` at 0xc04a214: memory at return: 1-byte value stored at r0: source gives 0x80, binary gives 0x7f for r0=0xffffffff r1=0x100000 r2=0x1 mem[0x100000]=0x80 mem[0xffffffff]=0x7f (**cverif-false-alarm**, aeabi-mem)
- `memset` at 0xc04a27a: memory at return: 1-byte value stored at r0: source gives 0x8, binary gives 0x0 for r0=0xffffffff r1=0x8 r2=0x1 mem[0xffffffff]=0x00 (**cverif-false-alarm**, aeabi-mem)
- `__aeabi_memcpy` at 0xc04a2cc: memory at return: 1-byte value stored at r0: source gives 0x1, binary gives 0x0 for r0=0xffffffff r1=0x6281008 r2=0x1 mem[0x6281008]=0x01 mem[0xffffffff]=0x00 (**cverif-false-alarm**, aeabi-mem)
- `__aeabi_memcpy4` at 0xc04a2f0: memory at return: 1-byte value stored at r0: source gives 0x1, binary gives 0x0 for r0=0xffffffff r1=0x6281008 r2=0x1 mem[0x6281008]=0x01 mem[0xffffffff]=0x00 (**cverif-false-alarm**, aeabi-mem)
- `__aeabi_memclr` at 0xc04a32e: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0x1 for r0=0xffffffff r1=0x1 mem[0xffffffff]=0x01 (**cverif-false-alarm**, aeabi-mem)
- `__aeabi_memclr4` at 0xc04a348: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0x1 for r0=0xffffffff r1=0x1 mem[0xffffffff]=0x01 (**cverif-false-alarm**, aeabi-mem)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/trezor-storage.ct` (4 marks placed; 61 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 2 bounded, 1 proved, 1 violation.

- `memzero`: argument 1 of the call to explicit_bzero points to secret memory, and explicit_bzero is not known to be constant time (vendor/trezor-crypto/memzero.c:55) (**cverif-false-alarm**, ct-memzero)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://data.trezor.io/bootloader/t3w1/bootloader-t3w1-2.1.16.bin`, sha256 `c37138c667ad29e45b8ea7f51f09456405e6d29facb57030db77ea4d13ce325f` |
| source | https://github.com/trezor/trezor-firmware.git, tag `core/bl2.1.16`, commit `764df17ae7827be6dfb19e545f2faa6685e96773` |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `dd6a16b70113eb46b6489545aaeb198d0eb7738a160b5c2581d76deb581d66bc`) |
| bundle | 207 translation units linked into the firmware; relink with a map identical; 15 linked inputs without source (toolchain libraries) |
| toolchain | arm-none-eabi-gcc (Arm GNU Toolchain 13.3.Rel1 (Build arm-13.24)) 13.3.1 20240614 |
| extract | code at 0xc022000, 245760 bytes; every published byte is in a section of the ELF verified |
| verify | cverif on the published bytes, 1 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link map. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | header | initialised data | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|---:|
| C | 121406 | 0 | 16384 | 452 | 9731 | 147973 | 56.4% |
| Rust | 42726 | 0 | 0 | 4 | 51323 | 94053 | 35.9% |
| linker fill | 0 | 19243 | 0 | 0 | 0 | 19243 | 7.3% |
| assembly | 624 | 0 | 0 | 0 | 0 | 624 | 0.2% |
| toolchain libraries (newlib, libgcc) | 170 | 0 | 0 | 80 | 0 | 250 | 0.1% |
| total |  |  |  |  |  | 262143 | |
