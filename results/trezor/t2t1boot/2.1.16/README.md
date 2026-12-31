# trezor/t2t1boot 2.1.16

Verified on 2026-12-31 with cverif 0.2.10.

## Result

| | |
|---|---|
| functions | 588 proved, 36 bounded, 3 inconclusive, 2 unsupported |
| code bytes proved | 64677 of 122988 (52.6%) |
| source statements and branches proved | 8695 of 9921 (87.6%) |
| initialised data | 116 objects compared, 0 differ |

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/trezor-storage.ct`, `ct/trezor-se.ct` (4 marks placed; 86 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 2 inconclusive, 3 proved.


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
