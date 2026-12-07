# trezor/t3w1boot 2.1.16

Verified on 2026-12-08 with cverif 0.1.8.

## Result

| | |
|---|---|
| functions | 876 proved, 114 bounded, 1 mismatch, 10 inconclusive, 23 unsupported |
| code bytes proved | 92982 of 208603 (44.6%) |
| source statements and branches proved | 12241 of 16628 (73.6%) |
| initialised data | 178 objects compared, 1 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 1 unspecified-behaviour.

- `fb_queue_take` at 0xc037220: memory at `msr primask` (event #3): 2-byte value stored at (r0 + 2*zext32(mem2.8[(r0 + 4)])): source gives 0xff00, binary gives 0xff01 for r0=0x1ec mem[0x1f0]=0x02 mem[0x1f1]=0x7f mem[0x300c0028]=0xff mem[0x300c0029]=0x7f mem[0x300c002a]=0x34 mem[0x300c002b]=0x6d mem[0x300c0798]=0x00 mem[0x300c0799]=0x00 (**unspecified-behaviour**, fb-queue-index)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/trezor-storage.ct` (4 marks placed; 61 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 1 bounded, 3 proved.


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
