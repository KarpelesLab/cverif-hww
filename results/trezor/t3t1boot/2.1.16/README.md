# trezor/t3t1boot 2.1.16

Verified on 2027-01-02 with cverif 0.2.11.

## Result

| | |
|---|---|
| functions | 654 proved, 34 bounded, 4 inconclusive, 4 unsupported |
| code bytes proved | 69448 of 124943 (55.6%) |
| source statements and branches proved | 9117 of 10538 (86.5%) |
| initialised data | 129 objects compared, 0 differ |

See [findings.md](findings.md).

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/trezor-storage.ct`, `ct/trezor-se.ct` (4 marks placed; 86 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 2 inconclusive, 3 proved.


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
