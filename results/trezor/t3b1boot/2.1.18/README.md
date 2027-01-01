# trezor/t3b1boot 2.1.18

Verified on 2027-01-02 with cverif 0.2.11.

## Result

| | |
|---|---|
| functions | 610 proved, 31 bounded, 1 inconclusive, 4 unsupported |
| code bytes proved | 65975 of 106456 (62.0%) |
| source statements and branches proved | 8652 of 9951 (86.9%) |
| initialised data | 117 objects compared, 0 differ |

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/trezor-storage.ct`, `ct/trezor-se.ct` (5 marks placed; 85 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 2 inconclusive, 5 proved.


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
| verify | cverif on the published bytes, 1 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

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
