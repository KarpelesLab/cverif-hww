# keycard/shell-btc 1.5.3

Verified on 2026-12-21 with cverif 0.2.4.

## Result

| | |
|---|---|
| functions | 845 proved, 154 bounded, 8 mismatch, 12 inconclusive, 10 unsupported |
| code bytes proved | 118715 of 193051 (61.5%) |
| source statements and branches proved | 14321 of 20502 (69.9%) |
| initialised data | 215 objects compared, 1 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 4 cverif-false-alarm, 4 unspecified-behaviour.

- `value_encode_len` at 0x800956c: memory at return: 1-byte value stored at (mem0.32[r0] + 1): source gives 0xd8, binary gives 0xd9 for r0=0xd8fffff4 r2=0xd8fffff7 r3=0x1 mem[0x20000160]=0x00 mem[0xd8fffff4]=0xd9 mem[0xd8fffff4]=0xfe mem[0xd8fffff5]=0x89 mem[0xd8fffff5]=0xff mem[0xd8fffff6]=0x59 mem[0xd8fffff6]=0xff mem[0xd8fffff7]=0xd8 (**unspecified-behaviour**, unsequenced-postincrement)
- `vRestoreContextOfFirstTask` at 0x8009c10: the binary has something other than padding at 0x8009c38, where the source aligns (**cverif-false-alarm**, asm-align-nop-fill)
- `SVC_Handler` at 0x8009d10: the binary has something other than padding at 0x8009d24, where the source aligns (**cverif-false-alarm**, asm-align-nop-fill)
- `random_sampler_init` at 0x800b478: memory at return: 8-byte value stored at (8*r0 + r1 - 16): source gives 0xa2e8ba2f, binary gives 0xa2e8ba30 for r0=0x3 r1=0x7ff0 r2=0x7ff8 mem[0x20000160]=0x00 (**cverif-false-alarm**, fm-reciprocal)
- `dialog_btc_amount` at 0x800d118: argument 1 of call #1 to strlen: source gives 0xa200, binary gives 0xd0006180 for r0=0x4c054dfc ret0:strlen=0xdfe9 ret4:screen_fill_area=0x0 mem[0x108]=0x00 mem[0x109]=0xa2 mem[0x10a]=0x00 mem[0x10b]=0x00 mem[0x307]=0x80 mem[0x308]=0x61 mem[0x309]=0x00 mem[0x30a]=0xd0 (**unspecified-behaviour**, i18n-incompatible-declaration)
- `updater_usb_db_upgrade` at 0x8026b40: memory at call #2 to ulSetInterruptMask: 4-byte value stored at 0x200001f4: source gives 0x7, binary gives 0x0 for r0=0x2000019c ret0:memcpy=0x2007c138 mem[0xfc]=0xfb mem[0xfd]=0x00 mem[0xfe]=0x00 mem[0xff]=0x20 mem[0x20000160]=0x00 mem[0x200001a2]=0x00 mem[0x200001a4]=0x07 mem[0x200001a5]=0x00 (**unspecified-behaviour**, i18n-const-cached)
- `psbt_write_record` at 0x8027ec4: memory at return: 1-byte value stored at (((((r0 - mem0.32[(r0 + 8)]) == 0xfffffff5) ? (mem0.8[(r1 + 8)] + 1) : mem0.8[(r0 + 11)]) :: ((((r0 - mem0.32[(r0 + 8)]) == 0xfffffff6) ? (mem0.8[(r1 + 8)] + 1) : mem0.8[(r0 + 10)]) :: ((((r0 - mem0.32[(r0 + 8)]) == 0xfffffff7) ? (mem0.8[(r1 + 8)] + 1) : mem0.8[(r0 + 9)]) :: (((r0 - mem0.32[(r0 + 8)]) == 0xfffffff8) ? (mem0.8[(r1 + 8)] + 1) : mem0.8[(r0 + 8)])))) + 1): source gives 0xef, binary gives 0xf0 for r0=0x29c2d060 r1=0x29c2d068 mem[0x20000160]=0x00 mem[0x29c2d064]=0x00 mem[0x29c2d065]=0x00 mem[0x29c2d066]=0x80 mem[0x29c2d067]=0x59 mem[0x29c2d068]=0xee mem[0x29c2d069]=0xff mem[0x29c2d06a]=0xff (**unspecified-behaviour**, unsequenced-postincrement)
- `HAL_DCMI_FrameEventCallback` at 0x80354d0: binary omits the source's 4-byte read of the volatile object at mem0.32[r0] (**cverif-false-alarm**, static-array-param-alias)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct` (11 marks placed; 49 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 8 bounded, 12 proved, 11 violation.

- `hal_sha256_init`: the address of a 4-byte load depends on secrets (**cverif-false-alarm**, ct-hal-hash-handle)
- `hal_sha256_update`: the condition of the branch `beq 0x80359aa` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keycard/shell-btc/1.5.3/build/bundle/root/home/runner/work/keycard-shell/keycard-shell/stm32/Core/Src/stm32_crypto.c:61) (**cverif-false-alarm**, ct-hal-hash-handle)
- `hal_sha256_finish`: `ldr r2, [r0, #4]` in an IT block is conditional on secrets and does not take the same time executed or not on the Cortex-M33 (/home/magicaltux/projects/cverif-hww/work/runs/keycard/shell-btc/1.5.3/build/bundle/root/home/runner/work/keycard-shell/keycard-shell/stm32/Core/Src/stm32_crypto.c:118) (**cverif-false-alarm**, ct-hal-hash-handle)
- `sha256_Raw`: not constant time (**cverif-false-alarm**, ct-hal-hash-handle)
- `hmac_sha256_Init`: not constant time (**cverif-false-alarm**, ct-hal-hash-handle)
- `hmac_sha256_Final`: not constant time (**cverif-false-alarm**, ct-hal-hash-handle)
- `hmac_sha256`: not constant time (**cverif-false-alarm**, ct-hal-hash-handle)
- `hmac_sha256_prepare`: not constant time (**cverif-false-alarm**, ct-hal-hash-handle)
- `pbkdf2_hmac_sha256_Init`: not constant time (**cverif-false-alarm**, ct-hal-hash-handle)
- `pbkdf2_hmac_sha256_Update`: the condition of the branch `bcs 0x801e248` depends on secrets (/home/magicaltux/projects/cverif-hww/work/runs/keycard/shell-btc/1.5.3/build/bundle/root/home/runner/work/keycard-shell/keycard-shell/app/crypto/pbkdf2.c:61) (**cverif-false-alarm**, ct-coarse-memory)
- `pbkdf2_hmac_sha256`: not constant time (**cverif-false-alarm**, ct-coarse-memory)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://github.com/keycard-tech/keycard-shell/releases/download/v1.5.3/shellos-20261112-1.5.3-btc-only.bin`, sha256 `31f46ad359800cbdfddfadeb0aefa1674b347036527e04805922d1e4ec0250f4` |
| source | https://github.com/keycard-tech/keycard-shell.git, tag `v1.5.3`, commit `8b2d0562071bd44538827a9b78edddf452931b58` (the commit the vendor's release metadata names) |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `e694cf551d30a68145a9838eab1e28f822ad21dc01f2b429b119335c7ac73f1e`) |
| bundle | 167 translation units linked into the firmware; relink with a map identical; 62 linked inputs without source (toolchain libraries) |
| toolchain | arm-none-eabi-gcc (Arm GNU Toolchain 15.2.Rel1 (Build arm-15.86)) 15.2.1 20251203 |
| extract | code at 0x8008000, 249888 bytes; every published byte is in a section of the ELF verified (except 14 bytes of erased flash) |
| verify | cverif on the published bytes, 1 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link map. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | initialised data | other | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|---:|
| C | 189764 | 0 | 44 | 198 | 54618 | 244624 | 97.9% |
| toolchain libraries (newlib, libgcc) | 3962 | 0 | 0 | 8 | 257 | 4227 | 1.7% |
| assembly | 82 | 0 | 0 | 588 | 0 | 670 | 0.3% |
| linker fill | 0 | 157 | 0 | 0 | 0 | 157 | 0.1% |
| no source (crtbegin.o) | 144 | 0 | 0 | 0 | 0 | 144 | 0.1% |
| no source (crtfastmath.o) | 16 | 0 | 0 | 0 | 0 | 16 | 0.0% |
| embedded binary .fini | 0 | 0 | 0 | 12 | 0 | 12 | 0.0% |
| embedded binary .init | 0 | 0 | 0 | 12 | 0 | 12 | 0.0% |
| embedded binary .init_array | 0 | 0 | 0 | 8 | 0 | 8 | 0.0% |
| embedded binary .fini_array | 0 | 0 | 0 | 4 | 0 | 4 | 0.0% |
| total |  |  |  |  |  | 249874 | |

Binaries embedded in the image (the published bytes):

- `.init` at 0x8037898, 4 bytes, sha256 `49f493c919ad7ce5b02fc6c6c6d87d37947d03d1e7de7e5106a40897f39f3580`
- `.init` at 0x803789c, 8 bytes, sha256 `6b4fa78e4edaf0797a92d2ec59978befe7019efe201b7cad3d6ea81fb9173db3`
- `.fini` at 0x80378a4, 4 bytes, sha256 `49f493c919ad7ce5b02fc6c6c6d87d37947d03d1e7de7e5106a40897f39f3580`
- `.fini` at 0x80378a8, 8 bytes, sha256 `6b4fa78e4edaf0797a92d2ec59978befe7019efe201b7cad3d6ea81fb9173db3`
