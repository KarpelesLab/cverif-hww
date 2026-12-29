# keycard/shell 1.5.3

Verified on 2026-12-29 with cverif 0.2.9.

## Result

| | |
|---|---|
| functions | 918 proved, 181 bounded, 9 mismatch, 21 inconclusive, 4 unsupported |
| code bytes proved | 147159 of 217016 (67.8%) |
| source statements and branches proved | 17149 of 22955 (74.7%) |
| initialised data | 222 objects compared, 1 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 6 cverif-false-alarm, 3 unspecified-behaviour.

- `value_encode_len` at 0x8009624: memory at return: 1-byte value stored at (mem0.32[r0] + 1): source gives 0xfc, binary gives 0xfd for r0=0xf3fffff0 r2=0xf3fffff0 r3=0x1 mem[0x20000160]=0x00 mem[0xf3fffff0]=0xfb mem[0xf3fffff1]=0xff mem[0xf3fffff2]=0xff mem[0xf3fffff3]=0xf3 mem[0xf3fffff8]=0x58 mem[0xf3fffff9]=0xb8 mem[0xf3fffffa]=0x78 (**unspecified-behaviour**, unsequenced-postincrement)
- `random_sampler_init` at 0x800b528: memory at return: 8-byte value stored at (8*r0 + r1 - 16): source gives 0xa2e8ba2f, binary gives 0xa2e8ba30 for r0=0x3 r1=0x80008000 r2=0x80008008 mem[0x20000160]=0x00 (**cverif-false-alarm**, fm-reciprocal)
- `ui_keycard_init_ok` at 0x8012ad0: memory at call #1 to ulSetInterruptMask: 4-byte value stored at 0x200001f8: source gives 0x2000, binary gives 0x301fff for mem[0x20000160]=0x00 mem[0x200001a8]=0x24 mem[0x200001a9]=0x00 mem[0x200001aa]=0x00 mem[0x200001ab]=0x20 mem[0x200001f0]=0xff mem[0x200001f1]=0x1f mem[0x200001f2]=0x30 (**cverif-false-alarm**, ui-info-lstr-reorder)
- `ui_read_duress_pin` at 0x8012e5c: memory at call #1 to ulSetInterruptMask: 4-byte value stored at 0x200001f8: source gives 0x0, binary gives 0x80000000 for r0=0x40000206 mem[0x20000160]=0x00 mem[0x200001a8]=0x2c mem[0x200001a9]=0x00 mem[0x200001aa]=0x00 mem[0x200001ab]=0x20 mem[0x200001f0]=0x00 mem[0x200001f1]=0x00 mem[0x200001f2]=0x00 (**cverif-false-alarm**, ui-info-lstr-reorder)
- `ui_read_mnemonic_len` at 0x8013208: memory at call #13 to ulSetInterruptMask: 4-byte value stored at 0x200001f4: source gives 0x280801, binary gives 0x20040038 for r0=0x38adff7e r1=0x957ffff8 mem[0x20000160]=0x00 mem[0x200001a8]=0x18 mem[0x200001a8]=0xb8 mem[0x200001a9]=0x00 mem[0x200001a9]=0xaa mem[0x200001aa]=0x04 mem[0x200001aa]=0x08 mem[0x200001ab]=0x30 (**cverif-false-alarm**, ui-info-lstr-reorder)
- `ui_backup_mnemonic` at 0x80136b0: memory at call #13 to ulSetInterruptMask: 4-byte value stored at 0x200001f4: source gives 0x1000, binary gives 0xf for r0=0xfff0 r2=0xc0020006 stk0:1=0x1 mem[0x20000160]=0x00 mem[0x200001a8]=0x28 mem[0x200001a8]=0xd0 mem[0x200001a9]=0x1a mem[0x200001a9]=0xfe mem[0x200001aa]=0x40 mem[0x200001aa]=0xff mem[0x200001ab]=0x1f (**cverif-false-alarm**, ui-info-lstr-reorder)
- `updater_usb_db_upgrade` at 0x802c918: argument 2 of call #3 to ui_info: source gives 0x0, binary gives 0xc404b070 for r0=0x20000a9c ret0:memcpy=0x2007c138 mem[0x20000160]=0x00 mem[0x200001a8]=0x10 mem[0x200001a8]=0x4c mem[0x200001a9]=0x05 mem[0x200001a9]=0xd2 mem[0x200001aa]=0x00 mem[0x200001aa]=0x17 mem[0x200001ab]=0x40 (**unspecified-behaviour**, i18n-const-cached)
- `psbt_write_record` at 0x802dc9c: memory at return: 1-byte value stored at (((((r0 - mem0.32[(r0 + 8)]) == 0xfffffff5) ? (mem0.8[(r1 + 8)] + 1) : mem0.8[(r0 + 11)]) :: ((((r0 - mem0.32[(r0 + 8)]) == 0xfffffff6) ? (mem0.8[(r1 + 8)] + 1) : mem0.8[(r0 + 10)]) :: ((((r0 - mem0.32[(r0 + 8)]) == 0xfffffff7) ? (mem0.8[(r1 + 8)] + 1) : mem0.8[(r0 + 9)]) :: (((r0 - mem0.32[(r0 + 8)]) == 0xfffffff8) ? (mem0.8[(r1 + 8)] + 1) : mem0.8[(r0 + 8)])))) + 1): source gives 0x22, binary gives 0x23 for r0=0x53111e10 r1=0x53111e18 mem[0x20000160]=0x00 mem[0x53111e14]=0xe3 mem[0x53111e15]=0xb4 mem[0x53111e16]=0x65 mem[0x53111e17]=0x0e mem[0x53111e18]=0x21 mem[0x53111e19]=0x1e mem[0x53111e1a]=0x11 (**unspecified-behaviour**, unsequenced-postincrement)
- `HAL_DCMI_FrameEventCallback` at 0x803b2a8: binary omits the source's 4-byte read of the volatile object at mem0.32[r0] (**cverif-false-alarm**, static-array-param-alias)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct` (11 marks placed; 49 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 1 bounded, 7 inconclusive, 12 proved, 11 violation.

- `hal_sha256_init`: the address of a 4-byte load depends on secrets (**cverif-false-alarm**, ct-hal-hash-handle)
- `hal_sha256_update`: the condition of the branch `beq 0x803b782` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keycard/shell/1.5.3/build/bundle/root/home/runner/work/keycard-shell/keycard-shell/stm32/Core/Src/stm32_crypto.c:61) (**cverif-false-alarm**, ct-hal-hash-handle)
- `hal_sha256_finish`: `ldr r2, [r0, #4]` in an IT block is conditional on secrets and does not take the same time executed or not on the Cortex-M33 (/home/magicaltux/projects/cverif-hww/work/runs/keycard/shell/1.5.3/build/bundle/root/home/runner/work/keycard-shell/keycard-shell/stm32/Core/Src/stm32_crypto.c:118) (**cverif-false-alarm**, ct-hal-hash-handle)
- `sha256_Raw`: not constant time (**cverif-false-alarm**, ct-hal-hash-handle)
- `hmac_sha256_Init`: not constant time (**cverif-false-alarm**, ct-hal-hash-handle)
- `hmac_sha256_Final`: not constant time (**cverif-false-alarm**, ct-hal-hash-handle)
- `hmac_sha256`: not constant time (**cverif-false-alarm**, ct-hal-hash-handle)
- `hmac_sha256_prepare`: not constant time (**cverif-false-alarm**, ct-hal-hash-handle)
- `pbkdf2_hmac_sha256_Init`: not constant time (**cverif-false-alarm**, ct-hal-hash-handle)
- `pbkdf2_hmac_sha256_Update`: the condition of the branch `bcs 0x80234b8` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keycard/shell/1.5.3/build/bundle/root/home/runner/work/keycard-shell/keycard-shell/app/crypto/pbkdf2.c:61) (**cverif-false-alarm**, ct-coarse-memory)
- `pbkdf2_hmac_sha256`: not constant time (**cverif-false-alarm**, ct-coarse-memory)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://github.com/keycard-tech/keycard-shell/releases/download/v1.5.3/shellos-20261112-1.5.3.bin`, sha256 `773558fe85f4b9934e2ac323d9792a5613d40c04eeb6141e202f07bf72a3cec4` |
| source | https://github.com/keycard-tech/keycard-shell.git, tag `v1.5.3`, commit `8b2d0562071bd44538827a9b78edddf452931b58` (the commit the vendor's release metadata names) |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `7f13fd4a3da52f9bfefd8e26aba5dd16bc27af7b678615788d5eaac9fa5961fd`) |
| bundle | 172 translation units linked into the firmware; relink with a map identical; 62 linked inputs without source (toolchain libraries) |
| toolchain | arm-none-eabi-gcc (Arm GNU Toolchain 15.2.Rel1 (Build arm-15.86)) 15.2.1 20251203 |
| extract | code at 0x8008000, 274320 bytes; every published byte is in a section of the ELF verified (except 18 bytes of erased flash) |
| verify | cverif on the published bytes, 1 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link map. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | initialised data | other | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|---:|
| C | 213792 | 0 | 44 | 198 | 55027 | 269061 | 98.1% |
| toolchain libraries (newlib, libgcc) | 3962 | 0 | 0 | 8 | 257 | 4227 | 1.5% |
| assembly | 82 | 0 | 0 | 588 | 0 | 670 | 0.2% |
| linker fill | 0 | 148 | 0 | 0 | 0 | 148 | 0.1% |
| no source (crtbegin.o) | 144 | 0 | 0 | 0 | 0 | 144 | 0.1% |
| no source (crtfastmath.o) | 16 | 0 | 0 | 0 | 0 | 16 | 0.0% |
| embedded binary .fini | 0 | 0 | 0 | 12 | 0 | 12 | 0.0% |
| embedded binary .init | 0 | 0 | 0 | 12 | 0 | 12 | 0.0% |
| embedded binary .init_array | 0 | 0 | 0 | 8 | 0 | 8 | 0.0% |
| embedded binary .fini_array | 0 | 0 | 0 | 4 | 0 | 4 | 0.0% |
| total |  |  |  |  |  | 274302 | |

Binaries embedded in the image (the published bytes):

- `.init` at 0x803d670, 4 bytes, sha256 `49f493c919ad7ce5b02fc6c6c6d87d37947d03d1e7de7e5106a40897f39f3580`
- `.init` at 0x803d674, 8 bytes, sha256 `6b4fa78e4edaf0797a92d2ec59978befe7019efe201b7cad3d6ea81fb9173db3`
- `.fini` at 0x803d67c, 4 bytes, sha256 `49f493c919ad7ce5b02fc6c6c6d87d37947d03d1e7de7e5106a40897f39f3580`
- `.fini` at 0x803d680, 8 bytes, sha256 `6b4fa78e4edaf0797a92d2ec59978befe7019efe201b7cad3d6ea81fb9173db3`
