# coldcard/mk 5.6.3

Verified on 2026-12-21 with cverif 0.2.4.

## Result

| | |
|---|---|
| functions | 2516 proved, 178 bounded, 3 mismatch, 132 inconclusive, 27 unsupported |
| code bytes proved | 927010 of 1103584 (84.0%) |
| source statements and branches proved | 33782 of 42970 (78.6%) |
| initialised data | 10084 objects compared, 2 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 3 cverif-false-alarm.

- `mp_uos_dupterm_tx_strn` at 0x8045240: argument 4 of call #2 to <indirect call>: binary places local mp_uos_dupterm_tx_strn.errcode#3@1 over another local visible to the callee (**cverif-false-alarm**, dead-escaped-slot)
- `AES_256_keyschedule` at 0x8076c80: line 91: `uxtb r10, r9, ror #8`: the binary has `uxtb r10, r9, ror #8` at 0x8076c8c (**cverif-false-alarm**, asm-uxtb-ror)
- `AES_256_encrypt_ctr` at 0x8077040: line 464: `uxtb r0, r5, ror #8`: the binary has `uxtb r0, r5, ror #8` at 0x8077090 (**cverif-false-alarm**, asm-uxtb-ror)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://coldcard.com/downloads/2026-09-30T2026-v5.6.3-mk-coldcard.dfu`, sha256 `b3a284309d878c489c1233697e0096c0a328e67f2efc3390aaaf494a359c865b` |
| source | https://github.com/Coldcard/firmware.git, tag `2026-09-30T2026-v5.6.3`, commit `3e32e32a49c551b35e7bb3cecbf910241f553537` |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `e8ea61a77a0e2e8a4ee3b3344c10c077b37212e2c52b712e52bc083542d86638`) |
| bundle | 282 translation units linked into the firmware (from the link map the build wrote); 6 linked inputs without C source (Rust, toolchain libraries, embedded binaries) |
| toolchain | GNU assembler (GNU Binutils) 2.38; arm-none-eabi-gcc (Alpine Linux) 11.2.0 |
| extract | code at 0x8020000, 1110016 bytes; every published byte is in a section of the ELF verified (except 3436 bytes of erased flash) |
| verify | cverif on the published bytes, 1 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link map. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | initialised data | other | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|---:|
| MicroPython frozen bytecode (generated C) | 0 | 0 | 0 | 0 | 564938 | 564938 | 51.1% |
| C | 414884 | 0 | 182 | 0 | 118845 | 533911 | 48.2% |
| assembly | 5002 | 0 | 0 | 444 | 0 | 5446 | 0.5% |
| toolchain libraries (newlib, libgcc) | 1772 | 0 | 0 | 8 | 0 | 1780 | 0.2% |
| linker fill | 0 | 505 | 0 | 0 | 0 | 505 | 0.0% |
| total |  |  |  |  |  | 1106580 | |
