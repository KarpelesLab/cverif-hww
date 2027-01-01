# keycard/shell-bootloader 1.5.3

Verified on 2027-01-02 with cverif 0.2.11.

## Result

| | |
|---|---|
| functions | 72 proved, 8 bounded, 2 inconclusive |
| code bytes proved | 8431 of 15063 (56.0%) |
| source statements and branches proved | 1158 of 1683 (68.8%) |
| initialised data | 12 objects compared, 1 differ |

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct` (0 marks placed; 60 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.


## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://github.com/keycard-tech/keycard-shell/releases/download/v1.5.3/shellos-bootloader-20261112-1.5.3.bin`, sha256 `696d273e4c7a33546162109ee6f150349529625261ac1a676e0111b4cdbdf4c6` |
| source | https://github.com/keycard-tech/keycard-shell.git, tag `v1.5.3`, commit `8b2d0562071bd44538827a9b78edddf452931b58` (the commit the vendor's release metadata names) |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `0e2cec038405d02c2f0f7adf9e9beb91e1b91a9ed9e0e4894733b40945d3836a`) |
| bundle | 50 translation units linked into the firmware; relink with a map identical; 26 linked inputs without source (toolchain libraries) |
| toolchain | arm-none-eabi-gcc (Arm GNU Toolchain 15.2.Rel1 (Build arm-15.86)) 15.2.1 20251203 |
| extract | code at 0x8000000, 16104 bytes; every published byte is in a section of the ELF verified (except 4 bytes of erased flash) |
| verify | cverif on the published bytes, 1 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link map. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | initialised data | other | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|---:|
| C | 14792 | 0 | 37 | 64 | 241 | 15134 | 94.0% |
| assembly | 82 | 0 | 0 | 588 | 0 | 670 | 4.2% |
| no source (crtbegin.o) | 144 | 0 | 0 | 0 | 0 | 144 | 0.9% |
| toolchain libraries (newlib, libgcc) | 88 | 0 | 0 | 0 | 0 | 88 | 0.5% |
| no source (crtfastmath.o) | 16 | 0 | 0 | 0 | 0 | 16 | 0.1% |
| embedded binary .fini | 0 | 0 | 0 | 12 | 0 | 12 | 0.1% |
| embedded binary .init | 0 | 0 | 0 | 12 | 0 | 12 | 0.1% |
| linker fill | 0 | 12 | 0 | 0 | 0 | 12 | 0.1% |
| embedded binary .init_array | 0 | 0 | 0 | 8 | 0 | 8 | 0.0% |
| embedded binary .fini_array | 0 | 0 | 0 | 4 | 0 | 4 | 0.0% |
| total |  |  |  |  |  | 16100 | |

Binaries embedded in the image (the published bytes):

- `.init` at 0x8003da8, 4 bytes, sha256 `49f493c919ad7ce5b02fc6c6c6d87d37947d03d1e7de7e5106a40897f39f3580`
- `.init` at 0x8003dac, 8 bytes, sha256 `6b4fa78e4edaf0797a92d2ec59978befe7019efe201b7cad3d6ea81fb9173db3`
- `.fini` at 0x8003db4, 4 bytes, sha256 `49f493c919ad7ce5b02fc6c6c6d87d37947d03d1e7de7e5106a40897f39f3580`
- `.fini` at 0x8003db8, 8 bytes, sha256 `6b4fa78e4edaf0797a92d2ec59978befe7019efe201b7cad3d6ea81fb9173db3`
