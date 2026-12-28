# coldcard/q1 1.5.3Q

Verified on 2026-12-29 with cverif 0.2.9.

## Result

| | |
|---|---|
| functions | 2637 proved, 176 bounded, 1 mismatch, 28 inconclusive, 12 unsupported |
| code bytes proved | 1020647 of 1169788 (87.3%) |
| source statements and branches proved | 36840 of 43230 (85.2%) |
| initialised data | 10903 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 1 cverif-false-alarm.

- `_compilecode` at 0x8040014: memory at return: 1-byte value stored at (r1 + mem0.32[r1] + 13): source gives 0x51, binary gives 0x52 for r0=0xffff3e93 r1=0xffff3e90 r2=0x0 mem[0x2000007c]=0x01 mem[0x20001fdc]=0x00 mem[0x20001fdd]=0x00 mem[0x20001fde]=0x00 mem[0x20001fdf]=0x00 mem[0x200020a0]=0x00 mem[0xffff3e90]=0xfe mem[0xffff3e91]=0xff (**cverif-false-alarm**, re1-unsequenced)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://coldcard.com/downloads/2026-09-30T2025-v1.5.3Q-q1-coldcard.dfu`, sha256 `66aa6a76ffe17ee53adb7a3278e095da39d32decb71f44e1b20a2ee642a1c74d` |
| source | https://github.com/Coldcard/firmware.git, tag `2026-09-30T2025-v1.5.3Q`, commit `4e5ba883e0bf8756036f8a84fdbc4b067aa7ad05` |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `fb2576daa125efe04b45c9e2bec0b540e0ef77592e3f4660bf4d13521739bebf`) |
| bundle | 283 translation units linked into the firmware (from the link map the build wrote); 6 linked inputs without C source (Rust, toolchain libraries, embedded binaries) |
| toolchain | GNU assembler (GNU Binutils) 2.38; arm-none-eabi-gcc (Alpine Linux) 11.2.0 |
| extract | code at 0x8020000, 1175552 bytes; every published byte is in a section of the ELF verified (except 2744 bytes of erased flash) |
| verify | cverif on the published bytes, 1 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link map. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | initialised data | other | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|---:|
| MicroPython frozen bytecode (generated C) | 0 | 0 | 0 | 0 | 627181 | 627181 | 53.5% |
| C | 417074 | 0 | 182 | 0 | 120649 | 537905 | 45.9% |
| assembly | 5002 | 0 | 0 | 444 | 0 | 5446 | 0.5% |
| toolchain libraries (newlib, libgcc) | 1772 | 0 | 0 | 8 | 0 | 1780 | 0.2% |
| linker fill | 0 | 496 | 0 | 0 | 0 | 496 | 0.0% |
| total |  |  |  |  |  | 1172808 | |
