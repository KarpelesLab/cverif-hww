# keepkey/keepkey 7.14.2

Verified on 2026-12-21 with cverif 0.2.4.

## Result

| | |
|---|---|
| functions | 951 proved, 126 bounded, 10 mismatch, 123 inconclusive, 6 unsupported |
| code bytes proved | 484186 of 588734 (82.2%) |
| source statements and branches proved | 17494 of 23885 (73.2%) |
| initialised data | 1230 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 9 cverif-false-alarm, 1 unspecified-behaviour.

- `u2fhid_init_cmd` at 0x8077d08: memory at return: 4-byte value stored at (mem0.32[0x2000e25c] + 7616): source gives 0xfd38, binary gives 0xfd30 for r0=0x2001f7ee mem[0x20009d60]=0x00 mem[0x2000e25c]=0x38 mem[0x2000e25d]=0xda mem[0x2000e25e]=0x01 mem[0x2000e25f]=0x20 mem[0x2000edfc]=0x00 mem[0x2001f7f2]=0x00 mem[0x2001f7f3]=0xfd (**cverif-false-alarm**, stack-guard-fill)
- `confirm` at 0x8082744: binary calls __stack_chk_fail where the source is executing `svc 4` (**cverif-false-alarm**, stack-guard-fill)
- `confirm_with_custom_layout` at 0x80829a4: binary calls __stack_chk_fail where the source is executing `svc 4` (**cverif-false-alarm**, stack-guard-fill)
- `confirm_address_with_custom_layout` at 0x8082a38: binary calls __stack_chk_fail where the source is executing `svc 4` (**cverif-false-alarm**, stack-guard-fill)
- `confirm_with_icon` at 0x8082b40: binary calls __stack_chk_fail where the source is executing `svc 4` (**cverif-false-alarm**, stack-guard-fill)
- `review` at 0x8082bd8: binary calls __stack_chk_fail where the source is executing `svc 4` (**cverif-false-alarm**, stack-guard-fill)
- `review_immediate` at 0x8082ce0: binary calls __stack_chk_fail where the source is executing `svc 4` (**cverif-false-alarm**, stack-guard-fill)
- `memcheck` at 0x8084b90: return value: source gives 0xd, binary gives 0x1 for r0=0x6ffe9beb mem[0x20009d60]=0x00 mem[0x2000edfc]=0x00 (**unspecified-behaviour**, memcheck-local-address)
- `ripemd160_Final` at 0x8091340: binary calls __stack_chk_fail where the source is calling memcpy (**cverif-false-alarm**, stack-guard-fill)
- `strrchr` at 0x80a1a24: return value: source gives 0xfffffffd, binary gives 0xffffffff for r0=0xfffffffd r1=0x1000 mem[0x0]=0x00 mem[0x1]=0x10 mem[0x2]=0x00 mem[0x3]=0x01 mem[0xfffffffd]=0x00 mem[0xfffffffe]=0x28 mem[0xffffffff]=0x00 (**cverif-false-alarm**, strrchr-wrap)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct` (27 marks placed; 33 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 9 bounded, 24 inconclusive, 28 proved, 21 violation.

- `ed25519_sign`: not constant time (**timing-leak**, ct-umull)
- `aes_encrypt_key256`: the address of a 4-byte load depends on secrets (**timing-leak**, ct-aes-flash-tables)
- `aes_encrypt`: the condition of the branch `beq 0x809b86c` depends on secrets (**spec-too-broad**, ct-aes-cbc-status)
- `aes_decrypt`: the condition of the branch `beq 0x809c5a0` depends on secrets (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_encrypt`: not constant time (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_decrypt`: not constant time (**spec-too-broad**, ct-aes-cbc-status)
- `curve25519_mul`: `umull r1, r4, r2, r4` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `curve25519_square`: `umull r2, r1, r3, r2` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `curve25519_recip`: `umull r2, r1, r3, r9` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `barrett_reduce256_modm`: `umull r3, r2, r3, lr` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `mul256_modm`: `umull r7, r6, r8, lr` gets an operand that depends on secrets; on the Cortex-M3 it takes 3 to 7 cycles: operands below 64K in magnitude finish early (**timing-leak**, ct-umull)
- `expand256_modm`: not constant time (**timing-leak**, ct-umull)
- `ge25519_p1p1_to_partial`: not constant time (**timing-leak**, ct-umull)
- `ge25519_p1p1_to_full`: not constant time (**timing-leak**, ct-umull)
- `ge25519_double_p1p1`: not constant time (**timing-leak**, ct-umull)
- `ge25519_double_partial`: not constant time (**timing-leak**, ct-umull)
- `ge25519_double`: not constant time (**timing-leak**, ct-umull)
- `ge25519_nielsadd2`: not constant time (**timing-leak**, ct-umull)
- `ge25519_pack`: not constant time (**timing-leak**, ct-umull)
- `ge25519_scalarmult_base_niels`: not constant time (**timing-leak**, ct-umull)
- `ed25519_sign_keccak`: not constant time (**timing-leak**, ct-umull)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://github.com/keepkey/keepkey-firmware/releases/download/v7.14.2/firmware.keepkey.bin`, sha256 `caa53bd48e7a6c1f01dcf20ac434cefad0d72ea93a7b0ca688072f36a19d68df` |
| source | https://github.com/keepkey/keepkey-firmware.git, tag `v7.14.2`, commit `4ae82732af687fb42982ebdc09eeeb40d181aeff` (the commit the vendor's release metadata names) |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `871ee2f619a568643126038f6ea1a918b9f52513e12daabd29202a43b30849be`) |
| bundle | 166 translation units linked into the firmware; relink with a map identical; 92 linked inputs without source (toolchain libraries) |
| toolchain | arm-none-eabi-gcc (GNU Arm Embedded Toolchain 10-2020-q4-major) 10.2.1 20201103 (release); arm-none-eabi-gcc (GNU Arm Embedded Toolchain 10-2020-q4-major) 10.2.1 20201103 (release) |
| extract | code at 0x8060100, 593876 bytes; every published byte is in a section of the ELF verified |
| verify | cverif on the published bytes, 1 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link map. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | header | initialised data | other | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| C | 260168 | 0 | 0 | 946 | 392 | 287852 | 549358 | 92.5% |
| toolchain libraries (newlib, libgcc) | 34068 | 0 | 0 | 2472 | 8 | 1123 | 37671 | 6.3% |
| assembly | 4686 | 0 | 256 | 0 | 0 | 1880 | 6822 | 1.1% |
| linker fill | 0 | 281 | 0 | 0 | 0 | 0 | 281 | 0.0% |
| total |  |  |  |  |  |  | 594132 | |
