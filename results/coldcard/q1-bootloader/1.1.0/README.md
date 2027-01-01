# coldcard/q1-bootloader 1.1.0

Verified on 2027-01-02 with cverif 0.2.11.

## Result

| | |
|---|---|
| functions | 428 proved, 36 bounded, 1 mismatch, 1 inconclusive, 4 unsupported |
| code bytes proved | 63525 of 68219 (93.1%) |
| source statements and branches proved | 7255 of 7887 (92.0%) |
| initialised data | 41 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 1 cverif-false-alarm.

- `uECC_decompress` at 0x8006d4e: binary stores 4 byte(s) at (SP0 + 4*sext32(mem0.8[r2]) - 60) which may lie in its caller's frame (instruction at 0x8005d7e) (**cverif-false-alarm**, uecc-arbitrary-curve)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://coldcard.com/downloads/2026-09-30T2025-v1.5.3Q-q1-coldcard-factory.dfu`, sha256 `8ecd640fe97d373c2002b5035ae9ba07deb2f9ff50d5291d4fa1500541e4b4b9` |
| source | https://github.com/Coldcard/firmware.git, tag `q-bootloader-1.1.0`, commit `28926acd06d09244117125688dd03969d0c7cbb6` (the commit the vendor's release metadata names) |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `62aaa45a663e9765125f1bd9d36bd498c402a94b0fd7dfc3c9cdb771c8f2384b`) |
| bundle | 34 translation units linked into the firmware; relink with a map identical; 6 linked inputs without source (toolchain libraries) |
| toolchain | arm-none-eabi-gcc (GNU Arm Embedded Toolchain 10.3-2021.10) 10.3.1 20210824 (release); arm-none-eabi-gcc (GNU Arm Embedded Toolchain 10.3-2021.10) 10.3.1 20210824 (release) |
| extract | code at 0x8000000, 114688 bytes; every published byte is in a section of the ELF verified (except 46060 bytes of erased flash) |
| verify | cverif on the published bytes, 1 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link map. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | other | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|
| C | 48202 | 0 | 336 | 12216 | 60754 | 88.5% |
| no source (uECC.o) | 6862 | 0 | 0 | 360 | 7222 | 10.5% |
| assembly | 0 | 0 | 294 | 0 | 294 | 0.4% |
| linker fill | 0 | 180 | 0 | 0 | 180 | 0.3% |
| toolchain libraries (newlib, libgcc) | 162 | 0 | 0 | 0 | 162 | 0.2% |
| linker veneers | 16 | 0 | 0 | 0 | 16 | 0.0% |
| total |  |  |  |  | 68628 | |
