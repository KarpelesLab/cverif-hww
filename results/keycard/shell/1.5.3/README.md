# keycard/shell 1.5.3

Verified on 2026-12-21 with cverif 0.2.4.

## Result

| | |
|---|---|
| functions | 934 proved, 170 bounded, 9 mismatch, 15 inconclusive, 14 unsupported |
| code bytes proved | 133288 of 216986 (61.4%) |
| source statements and branches proved | 15935 of 22955 (69.4%) |
| initialised data | 222 objects compared, 1 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 5 cverif-false-alarm, 4 unspecified-behaviour.

- `value_encode_len` at 0x8009624: memory at return: 1-byte value stored at (mem0.32[r0] + 1): source gives 0xff, binary gives 0x0 for r0=0x12fffff4 r2=0x12fffff6 r3=0x1 mem[0x12fffff4]=0xfe mem[0x12fffff5]=0xff mem[0x12fffff6]=0xff mem[0x12fffff7]=0x12 mem[0x12fffffc]=0x38 mem[0x12fffffd]=0xb8 mem[0x12fffffe]=0xff mem[0x12ffffff]=0x10 (**unspecified-behaviour**, unsequenced-postincrement)
- `vRestoreContextOfFirstTask` at 0x8009cc0: the binary has something other than padding at 0x8009ce8, where the source aligns (**cverif-false-alarm**, asm-align-nop-fill)
- `SVC_Handler` at 0x8009dc0: the binary has something other than padding at 0x8009dd4, where the source aligns (**cverif-false-alarm**, asm-align-nop-fill)
- `random_sampler_init` at 0x800b528: memory at return: 8-byte value stored at (8*r0 + r1 - 16): source gives 0xa2e8ba2f, binary gives 0xa2e8ba30 for r0=0x3 r1=0x80008000 r2=0x80008008 mem[0x20000160]=0x00 (**cverif-false-alarm**, fm-reciprocal)
- `dialog_btc_amount` at 0x800d5b4: argument 1 of call #1 to strlen: source gives 0x20000200, binary gives 0x10000136 for r0=0x5b7fefe8 ret0:strlen=0xffe9 ret4:screen_fill_area=0x0 mem[0x108]=0x00 mem[0x109]=0x02 mem[0x10a]=0x00 mem[0x10b]=0x20 mem[0x307]=0x36 mem[0x308]=0x01 mem[0x309]=0x00 mem[0x30a]=0x10 (**unspecified-behaviour**, i18n-incompatible-declaration)
- `eip712_find_field` at 0x801f6d8: binary returns without calling eip712_next_child (**cverif-false-alarm**, inlined-first-call)
- `updater_usb_db_upgrade` at 0x802c918: memory at call #2 to ulSetInterruptMask: 4-byte value stored at 0x200001f4: source gives 0x13, binary gives 0x0 for r0=0x2000019c ret0:memcpy=0x2007c138 mem[0xfc]=0xfb mem[0xfd]=0x00 mem[0xfe]=0x00 mem[0xff]=0x20 mem[0x20000160]=0x00 mem[0x200001a2]=0x00 mem[0x200001a4]=0x13 mem[0x200001a5]=0x00 (**unspecified-behaviour**, i18n-const-cached)
- `psbt_write_record` at 0x802dc9c: memory at return: 1-byte value stored at (((((r0 - mem0.32[(r0 + 8)]) == 0xfffffff5) ? (mem0.8[(r1 + 8)] + 1) : mem0.8[(r0 + 11)]) :: ((((r0 - mem0.32[(r0 + 8)]) == 0xfffffff6) ? (mem0.8[(r1 + 8)] + 1) : mem0.8[(r0 + 10)]) :: ((((r0 - mem0.32[(r0 + 8)]) == 0xfffffff7) ? (mem0.8[(r1 + 8)] + 1) : mem0.8[(r0 + 9)]) :: (((r0 - mem0.32[(r0 + 8)]) == 0xfffffff8) ? (mem0.8[(r1 + 8)] + 1) : mem0.8[(r0 + 8)])))) + 1): source gives 0xe6, binary gives 0xe7 for r0=0x4924d4 r1=0x4924dc mem[0x4924d8]=0x39 mem[0x4924d9]=0xde mem[0x4924da]=0x1d mem[0x4924db]=0x00 mem[0x4924dc]=0xe5 mem[0x4924dd]=0x24 mem[0x4924de]=0x49 mem[0x4924df]=0x00 (**unspecified-behaviour**, unsequenced-postincrement)
- `HAL_DCMI_FrameEventCallback` at 0x803b2a8: binary omits the source's 4-byte read of the volatile object at mem0.32[r0] (**cverif-false-alarm**, static-array-param-alias)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct` (11 marks placed; 49 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 8 bounded, 12 proved, 11 violation.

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
