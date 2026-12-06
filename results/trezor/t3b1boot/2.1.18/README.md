# trezor/t3b1boot 2.1.18

Verified on 2026-12-06 with cverif 0.1.5.

## Result

| | |
|---|---|
| functions | 536 proved, 59 bounded, 11 mismatch, 7 inconclusive, 22 unsupported |
| code bytes proved | 57454 of 106801 (53.8%) |
| source statements and branches proved | 7720 of 9950 (77.6%) |
| initialised data | 36 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 11 cverif-false-alarm.

- `main` at 0xc0163c0: binary calls screen_boot_stage_1 where the source is calling erase_storage (**cverif-false-alarm**, boot-command-64bit)
- `fw_on_headers` at 0xc016860: binary calls secret_keys_present_any where the source is calling hash_processor_sha256_init (**cverif-false-alarm**, boot-command-64bit)
- `bootargs_set` at 0xc022314: memory at return: 4-byte value stored at 0x3002ff04: source gives 0x0, binary gives 0x80000006 for r1=0x80000006 mem[0x300325fc]=0x00 (**cverif-false-alarm**, boot-command-64bit)
- `bootargs_init` at 0xc0223b0: memory at return: 4-byte value stored at 0x3003262c: source gives 0x7fffffff, binary gives 0x80000000 for mem[0x3002ff04]=0x00 mem[0x3002ff05]=0x00 mem[0x3002ff06]=0x00 mem[0x3002ff07]=0x80 mem[0x3003262c]=0xff mem[0x3003262d]=0xff mem[0x3003262e]=0xff mem[0x3003262f]=0x7f (**cverif-false-alarm**, boot-command-64bit)
- `__assert_impl` at 0xc023554: argument 1 of call #1 to strlen: source gives 0x40000, binary gives 0xc029d42 for r0=0x40000 (**cverif-false-alarm**, icf-fatal-error)
- `__aeabi_memclr` at 0xc027b1e: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0x2 for r0=0xffffffff r1=0x1 mem[0xffffffff]=0x02 (**cverif-false-alarm**, aeabi-mem)
- `__aeabi_memclr4` at 0xc027b2a: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0x2 for r0=0xffffffff r1=0x1 mem[0xffffffff]=0x02 (**cverif-false-alarm**, aeabi-mem)
- `__aeabi_memcpy` at 0xc027b36: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0xe4 for r0=0xffffffff r1=0x82281008 r2=0x1 mem[0x82281008]=0x00 mem[0xffffffff]=0xe4 (**cverif-false-alarm**, aeabi-mem)
- `__aeabi_memcpy4` at 0xc027b42: memory at return: 1-byte value stored at r0: source gives 0x0, binary gives 0xe4 for r0=0xffffffff r1=0x82281008 r2=0x1 mem[0x82281008]=0x00 mem[0xffffffff]=0xe4 (**cverif-false-alarm**, aeabi-mem)
- `memcpy` at 0xc027b7a: memory at return: 1-byte value stored at r0: source gives 0x46, binary gives 0x80 for r0=0xffffffff r1=0x86281008 r2=0x1 mem[0x86281008]=0x46 mem[0xffffffff]=0x80 (**cverif-false-alarm**, aeabi-mem)
- `memset` at 0xc027b86: memory at return: 1-byte value stored at r0: source gives 0x50, binary gives 0x85 for r0=0xffffffff r1=0x50 r2=0x1 mem[0xffffffff]=0x85 (**cverif-false-alarm**, aeabi-mem)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/trezor-storage.ct` (5 marks placed; 60 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 1 bounded, 3 proved, 1 violation.

- `memzero`: argument 1 of the call to explicit_bzero points to secret memory, and explicit_bzero is not known to be constant time (/reproducible-build/trezor-firmware/core/vendor/trezor-crypto/memzero.c:55) (**cverif-false-alarm**, ct-memzero)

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
| verify | cverif on the published bytes, 7 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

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
