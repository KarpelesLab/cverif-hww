# keycard/shell-btc 1.5.3

Verified on 2026-12-30 with cverif 0.2.9.

## Result

| | |
|---|---|
| functions | 829 proved, 162 bounded, 9 mismatch, 19 inconclusive, 5 unsupported |
| code bytes proved | 130258 of 193079 (67.5%) |
| source statements and branches proved | 15283 of 20502 (74.5%) |
| initialised data | 215 objects compared, 1 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 6 cverif-false-alarm, 3 unspecified-behaviour.

- `value_encode_len` at 0x800956c: memory at return: 1-byte value stored at (mem0.32[r0] + 1): source gives 0x1f, binary gives 0x20 for r0=0x1ffffff4 r2=0x1ffffff7 r3=0x1 mem[0x1ffffff4]=0xfe mem[0x1ffffff5]=0xff mem[0x1ffffff6]=0xff mem[0x1ffffff7]=0x1f mem[0x1ffffffc]=0xff mem[0x1ffffffd]=0xff mem[0x1ffffffe]=0x7f mem[0x1fffffff]=0x1f (**unspecified-behaviour**, unsequenced-postincrement)
- `random_sampler_init` at 0x800b478: memory at return: 8-byte value stored at (8*r0 + r1 - 16): source gives 0x3fea2e8ba2e8ba2f, binary gives 0x3fea2e8ba2e8ba30 for r0=0x3 r1=0x7ff0 r2=0x80008000 mem[0x20000160]=0x00 (**cverif-false-alarm**, fm-reciprocal)
- `ui_keycard_init_ok` at 0x80117fc: memory at call #1 to ulSetInterruptMask: 4-byte value stored at 0x200001f8: source gives 0x2000, binary gives 0x301fff for mem[0x20000160]=0x00 mem[0x200001a8]=0x24 mem[0x200001a9]=0x00 mem[0x200001aa]=0x00 mem[0x200001ab]=0x20 mem[0x200001f0]=0xff mem[0x200001f1]=0x1f mem[0x200001f2]=0x30 (**cverif-false-alarm**, ui-info-lstr-reorder)
- `ui_read_duress_pin` at 0x8011b88: memory at call #1 to ulSetInterruptMask: 4-byte value stored at 0x200001f8: source gives 0x0, binary gives 0x80000000 for r0=0x40000206 mem[0x20000160]=0x00 mem[0x200001a8]=0x2c mem[0x200001a9]=0x00 mem[0x200001aa]=0x00 mem[0x200001ab]=0x20 mem[0x200001f0]=0x00 mem[0x200001f1]=0x00 mem[0x200001f2]=0x00 (**cverif-false-alarm**, ui-info-lstr-reorder)
- `ui_read_mnemonic_len` at 0x8011f34: memory at call #13 to ulSetInterruptMask: 4-byte value stored at 0x200001f4: source gives 0x82040, binary gives 0x18030234 for r0=0x5b0e017e r1=0x2b28417c mem[0x1040039c]=0x40 mem[0x1040039d]=0x20 mem[0x1040039e]=0x08 mem[0x1040039f]=0x00 mem[0x200000f0]=0x34 mem[0x200000f1]=0x02 mem[0x200000f2]=0x03 mem[0x200000f3]=0x18 (**cverif-false-alarm**, ui-info-lstr-reorder)
- `ui_backup_mnemonic` at 0x80123dc: memory at call #13 to ulSetInterruptMask: 4-byte value stored at 0x200001f4: source gives 0x1040, binary gives 0x4000108 for r0=0xfff0 r2=0xc0020006 stk0:1=0x1 mem[0x20000160]=0x00 mem[0x200001a8]=0x30 mem[0x200001a8]=0xd0 mem[0x200001a9]=0x21 mem[0x200001a9]=0xfe mem[0x200001aa]=0x40 mem[0x200001aa]=0xff mem[0x200001ab]=0x1f (**cverif-false-alarm**, ui-info-lstr-reorder)
- `updater_usb_db_upgrade` at 0x8026b40: argument 2 of call #3 to ui_info: source gives 0x0, binary gives 0xc404c000 for r0=0xa000019c ret0:memcpy=0x2007c138 mem[0x20000160]=0x00 mem[0x200001a8]=0x4c mem[0x200001a8]=0xbc mem[0x200001a9]=0x07 mem[0x200001a9]=0xd2 mem[0x200001aa]=0x00 mem[0x200001aa]=0x17 mem[0x200001ab]=0x20 (**unspecified-behaviour**, i18n-const-cached)
- `psbt_write_record` at 0x8027ec4: memory at return: 1-byte value stored at (((((r0 - mem0.32[(r0 + 8)]) == 0xfffffff5) ? (mem0.8[(r1 + 8)] + 1) : mem0.8[(r0 + 11)]) :: ((((r0 - mem0.32[(r0 + 8)]) == 0xfffffff6) ? (mem0.8[(r1 + 8)] + 1) : mem0.8[(r0 + 10)]) :: ((((r0 - mem0.32[(r0 + 8)]) == 0xfffffff7) ? (mem0.8[(r1 + 8)] + 1) : mem0.8[(r0 + 9)]) :: (((r0 - mem0.32[(r0 + 8)]) == 0xfffffff8) ? (mem0.8[(r1 + 8)] + 1) : mem0.8[(r0 + 8)])))) + 1): source gives 0x6c, binary gives 0x6d for r0=0x72f87e58 r1=0x72f87e60 mem[0x20000160]=0x00 mem[0x72f87e5c]=0xc5 mem[0x72f87e5d]=0xdb mem[0x72f87e5e]=0x81 mem[0x72f87e5f]=0x2d mem[0x72f87e60]=0x6b mem[0x72f87e61]=0x7e mem[0x72f87e62]=0xf8 (**unspecified-behaviour**, unsequenced-postincrement)
- `HAL_DCMI_FrameEventCallback` at 0x80354d0: binary omits the source's 4-byte read of the volatile object at mem0.32[r0] (**cverif-false-alarm**, static-array-param-alias)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct` (11 marks placed; 49 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 1 bounded, 7 inconclusive, 12 proved, 11 violation.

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
