# trezor/t2b1boot 2.1.18

Verified on 2026-12-09 with cverif 0.1.10.

## Result

| | |
|---|---|
| functions | 506 proved, 60 bounded, 5 inconclusive, 10 unsupported |
| code bytes proved | 53276 of 97643 (54.6%) |
| source statements and branches proved | 7231 of 8996 (80.4%) |
| initialised data | 110 objects compared, 0 differ |

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/trezor-storage.ct` (5 marks placed; 60 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 6 bounded, 2 inconclusive, 3 proved.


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
| verify | cverif on the published bytes, 1 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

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
