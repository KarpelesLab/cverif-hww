# keycard/shell 1.5.3

Verified on 2027-01-02 with cverif 0.2.11.

## Result

| | |
|---|---|
| functions | 924 proved, 177 bounded, 6 mismatch, 22 inconclusive, 4 unsupported |
| code bytes proved | 148187 of 217012 (68.3%) |
| source statements and branches proved | 17245 of 22955 (75.1%) |
| initialised data | 222 objects compared, 1 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 3 cverif-false-alarm, 3 unspecified-behaviour.

- `random_sampler_init` at 0x800b528: memory at return: 8-byte value stored at (8*r0 + r1 - 16): source gives 0xa2e8ba2f, binary gives 0xa2e8ba30 for r0=0x3 r1=0x80008000 r2=0x80008008 mem[0x20000160]=0x00 (**cverif-false-alarm**, fm-reciprocal)
- `ui_read_mnemonic_len` at 0x8013208: memory at call #13 to ulSetInterruptMask: 4-byte value stored at 0x200001f4: source gives 0x200401, binary gives 0x30840 for r0=0x9bfe1b8c r1=0x4e7011ae mem[0x20000160]=0x00 mem[0x200001a8]=0x30 mem[0x200001a8]=0xdc mem[0x200001a9]=0x63 mem[0x200001a9]=0xfe mem[0x200001aa]=0x0c mem[0x200001aa]=0xff mem[0x200001ab]=0x44 (**unspecified-behaviour**, i18n-const-cached)
- `ui_backup_mnemonic` at 0x80136b0: memory at call #13 to ulSetInterruptMask: 4-byte value stored at 0x200001f4: source gives 0x2008, binary gives 0x800 for r0=0x56c407e2 r2=0xb0000006 stk0:1=0x1 mem[0x20000160]=0x00 mem[0x200001a8]=0x28 mem[0x200001a8]=0xf0 mem[0x200001a9]=0x25 mem[0x200001a9]=0xfe mem[0x200001aa]=0x00 mem[0x200001aa]=0xff mem[0x200001ab]=0x5f (**unspecified-behaviour**, i18n-const-cached)
- `core_btc_usb_sign_psbt` at 0x802b944: return value: source gives 0x4, binary gives 0x8 for r0=0xac17bdfe r1=0xa00004cc ret0:memcpy=0x200904d8 mem[0x20000160]=0x00 mem[0x20000a14]=0x82 mem[0x20000a14]=0xa0 mem[0x20000a15]=0x00 mem[0x20000a15]=0x43 mem[0x20000a16]=0x01 mem[0x20000a16]=0xc4 mem[0x20000a17]=0x00 (**cverif-false-alarm**, memcpy-dest-clobber)
- `updater_usb_db_upgrade` at 0x802c918: argument 2 of call #3 to ui_info: source gives 0x8, binary gives 0x100004 for r0=0x2007c148 ret0:memcpy=0x2007c138 mem[0xa20]=0x04 mem[0xa21]=0x00 mem[0xa22]=0x10 mem[0xa23]=0x00 mem[0x17d4f0]=0x08 mem[0x17d4f1]=0x00 mem[0x17d4f2]=0x00 mem[0x17d4f3]=0x00 (**unspecified-behaviour**, i18n-const-cached)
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
