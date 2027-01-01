# coldcard/mk4-bootloader 3.3.0

Verified on 2027-01-02 with cverif 0.2.11.

## Result

| | |
|---|---|
| functions | 421 proved, 42 bounded, 1 mismatch, 1 inconclusive, 4 unsupported |
| code bytes proved | 53171 of 60054 (88.5%) |
| source statements and branches proved | 6846 of 7794 (87.8%) |
| initialised data | 45 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 1 cverif-false-alarm.

- `uECC_decompress` at 0x8006ac2: binary stores 4 byte(s) at (SP0 + 4*sext32(mem0.8[r2]) - 60) which may lie in its caller's frame (instruction at 0x8005af2) (**cverif-false-alarm**, uecc-arbitrary-curve)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://coldcard.com/downloads/2026-09-30T2026-v5.6.3-mk-coldcard-factory.dfu`, sha256 `5c05c0b84893fdcd384c59f3124682e915e370dc8dbd44c96b239254216f2fb2` |
| source | https://github.com/Coldcard/firmware.git, tag `mk4-bootloader-3.3.0`, commit `e35f60ed5eda0b00fb126b0e4cf6e8c05b828bbb` (the commit the vendor's release metadata names) |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `6bb9350a650f6268e84a5126ae2816ef6fe9d37c3baefecdf806907c43c43618`) |
| bundle | 34 translation units linked into the firmware; relink with a map identical; 8 linked inputs without source (toolchain libraries) |
| toolchain | arm-none-eabi-gcc (GNU Arm Embedded Toolchain 10.3-2021.10) 10.3.1 20210824 (release); arm-none-eabi-gcc (GNU Arm Embedded Toolchain 10.3-2021.10) 10.3.1 20210824 (release) |
| extract | code at 0x8000000, 114688 bytes; every published byte is in a section of the ELF verified (except 54240 bytes of erased flash) |
| verify | cverif on the published bytes, 1 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link map. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | other | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|
| C | 54434 | 0 | 336 | 4969 | 59739 | 98.8% |
| assembly | 0 | 0 | 294 | 0 | 294 | 0.5% |
| toolchain libraries (newlib, libgcc) | 230 | 0 | 0 | 0 | 230 | 0.4% |
| linker fill | 0 | 169 | 0 | 0 | 169 | 0.3% |
| linker veneers | 16 | 0 | 0 | 0 | 16 | 0.0% |
| total |  |  |  |  | 60448 | |
