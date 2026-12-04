# onekey/pro-bootloader 2.8.4

Verified on 2026-12-04 with cverif 0.1.1.

## Result

| | |
|---|---|
| functions | 169 proved, 53 bounded, 28 mismatch, 5 inconclusive, 3 unsupported |
| code bytes proved | 82393 of 252463 (32.6%) |
| source statements and branches proved | 3070 of 6469 (47.5%) |
| initialised data | 518 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 28 cverif-false-alarm.

- `blake2s` at 0x8021774: binary calls bzero where the source is calling explicit_bzero (**cverif-false-alarm**, thunks)
- `chacha_drbg_generate` at 0x802184c: argument 1 of call #1 to __assert_func: binary passes 0x8048cea, which does not hold the source's string literal (**cverif-false-alarm**, file-macro-path)
- `chacha_drbg_reseed` at 0x8021894: binary calls bzero where the source is calling explicit_bzero (**cverif-false-alarm**, thunks)
- `expand256_modm` at 0x80241d4: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `bn_cmov` at 0x80246a8: argument 1 of call #1 to __assert_func: binary passes 0x8048ed8, which does not hold the source's string literal (**cverif-false-alarm**, file-macro-path)
- `bn_mult_k` at 0x8024918: argument 1 of call #1 to __assert_func: binary passes 0x8048ed8, which does not hold the source's string literal (**cverif-false-alarm**, file-macro-path)
- `bn_subi` at 0x8024ae0: argument 1 of call #1 to __assert_func: binary passes 0x8048ed8, which does not hold the source's string literal (**cverif-false-alarm**, file-macro-path)
- `bn_cnegate` at 0x8024bc0: argument 1 of call #1 to __assert_func: binary passes 0x8048ed8, which does not hold the source's string literal (**cverif-false-alarm**, file-macro-path)
- `bn_sqrt` at 0x8024c48: argument 1 of call #1 to __assert_func: binary passes 0x8048ed8, which does not hold the source's string literal (**cverif-false-alarm**, file-macro-path)
- `point_jacobian_add` at 0x802534c: argument 1 of call #1 to __assert_func: binary passes 0x8048f9c, which does not hold the source's string literal (**cverif-false-alarm**, file-macro-path)
- `point_jacobian_double` at 0x80255b8: argument 1 of call #1 to __assert_func: binary passes 0x8048f9c, which does not hold the source's string literal (**cverif-false-alarm**, file-macro-path)
- `memzero` at 0x8025d5a: binary calls bzero where the source is calling explicit_bzero (**cverif-false-alarm**, thunks)
- `pb_read` at 0x802f008: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `pb_decode_fixed64` at 0x802f274: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `pb_encode_varint` at 0x802fcdc: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `pb_encode_fixed64` at 0x802fda8: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `dir_register` at 0x8041b7c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `f_open` at 0x8041e3c: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `f_chdir` at 0x80423e8: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `f_stat` at 0x8042758: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `f_unlink` at 0x80427b8: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `f_mkdir` at 0x8042880: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `f_chmod` at 0x80429b4: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `se_get_state` at 0x8043364: argument 3 of call #2 to __fatal_error: binary passes 0x805dc2f, which does not hold the source's string literal (**cverif-false-alarm**, file-macro-path)
- `se_update` at 0x80434f4: binary calls __stack_chk_fail, which the source does not call at this point (**cverif-false-alarm**, stack-protector)
- `se_back_to_boot_progress` at 0x80435a0: binary calls HAL_Delay where the source is calling hal_delay (**cverif-false-alarm**, thunks)
- `se_active_app_progress` at 0x8043644: binary calls HAL_Delay where the source is calling hal_delay (**cverif-false-alarm**, thunks)
- `shutdown_privileged` at 0x80446ae: line 168: `b .`: the binary neither defines nor refers to `.` (**cverif-false-alarm**, asm-branch-to-self)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/onekey-core.ct` (13 marks placed; 41 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 3 bounded, 1 inconclusive, 5 proved, 8 violation.

- `point_multiply`: the condition of the branch `beq 0x802582c` depends on secrets (vendor/trezor-crypto/ecdsa.c:413) (**declassified-by-design**, ct-key-range-check)
- `scalar_multiply`: not constant time (**declassified-by-design**, ct-key-range-check)
- `ecdh_multiply`: the condition of the branch `cbz r0, 0x8025bc8` depends on secrets (vendor/trezor-crypto/ecdsa.c:644) (**declassified-by-design**, ct-key-range-check)
- `ecdsa_get_public_key65`: the condition of the branch `cbz r0, 0x80259ba` depends on secrets (vendor/trezor-crypto/ecdsa.c:816) (**declassified-by-design**, ct-key-range-check)
- `aes_encrypt_key128`: the address of a 4-byte load depends on secrets (vendor/trezor-crypto/aes/aeskey.c:91) (**timing-leak**, ct-aes-sbox)
- `aes_encrypt`: the condition of the branch `beq 0x8026b82` depends on secrets (vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-key-length)
- `aes_decrypt`: the condition of the branch `beq 0x802789c` depends on secrets (vendor/trezor-crypto/aes/aescrypt.c:239) (**spec-too-broad**, ct-aes-key-length)
- `aes_cbc_encrypt`: the condition of the branch `bne 0x802689a` depends on secrets (vendor/trezor-crypto/aes/aes_modes.c:330) (**spec-too-broad**, ct-aes-key-length)
- mark dropped: `cal_mac`: cverif: --constant-time: no function cal_mac in the sources (a mark of the symbol table)
- mark dropped: `se_session_key`: unit skipped by cverif: /home/runner/work/firmware-pro/firmware-pro/core/embed/trezorhal/se_thd89.c
- mark dropped: `se_fp_session_key`: unit skipped by cverif: /home/runner/work/firmware-pro/firmware-pro/core/embed/trezorhal/se_thd89.c
- mark dropped: `se_transmit_mac_ex`: unit skipped by cverif: /home/runner/work/firmware-pro/firmware-pro/core/embed/trezorhal/se_thd89.c
- mark dropped: `se_random_encrypted_ex`: unit skipped by cverif: /home/runner/work/firmware-pro/firmware-pro/core/embed/trezorhal/se_thd89.c

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://github.com/OneKeyHQ/firmware-pro/releases/download/bootloader-v2.8.4/pro.bootloader.2.8.4-Stable-0420-3542e8c.signed.bin`, sha256 `25b8dbd2657ca46228e72ce8c25bb3097d184a08ecae1bad78cb508fc475e559` |
| header | the signed header's code hashes match the code |
| source | https://github.com/OneKeyHQ/firmware-pro.git, tag `bootloader-v2.8.4`, commit `3542e8c46029f1407ef1df8fa12da2502151b31b` (the commit the vendor's release metadata names) |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `688498f607714c78077e66868205264e7504e39af0754c3ab550bb911283f9a6`) |
| bundle | 135 translation units linked into the firmware; relink with a map identical; 47 linked inputs without source (toolchain libraries) |
| toolchain | arm-none-eabi-gcc (Arm GNU Toolchain 12.2.Rel1 (Build arm-12.24)) 12.2.1 20221205; GNU assembler (Arm GNU Toolchain 12.2.Rel1 (Build arm-12.24)) 2.39.0.20221210 |
| extract | code at 0x8020400, 261120 bytes; every published byte is in a section of the ELF verified (except 8 bytes of erased flash) |
| verify | cverif on the published bytes, 1 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).

## What the image is made of

Bytes of the image by origin, from the link map. cverif verifies C and assembly code; the rest is out of its scope and counts as unverified.

| origin | code | fill | header | initialised data | other | read-only data | total | share |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| C | 160826 | 0 | 0 | 164 | 0 | 91598 | 252588 | 96.4% |
| toolchain libraries (newlib, libgcc) | 4078 | 0 | 0 | 80 | 8 | 165 | 4331 | 1.7% |
| linker fill | 0 | 3160 | 0 | 0 | 0 | 0 | 3160 | 1.2% |
| assembly | 1040 | 0 | 1016 | 0 | 0 | 0 | 2056 | 0.8% |
| total |  |  |  |  |  |  | 262135 | |
