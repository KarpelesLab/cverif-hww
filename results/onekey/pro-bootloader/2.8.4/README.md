# onekey/pro-bootloader 2.8.4

Verified on 2026-12-08 with cverif 0.1.8.

## Result

| | |
|---|---|
| functions | 851 proved, 121 bounded, 3 mismatch, 6 inconclusive, 28 unsupported |
| code bytes proved | 190891 of 252267 (75.7%) |
| source statements and branches proved | 13795 of 19727 (69.9%) |
| initialised data | 724 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 2 cverif-false-alarm, 1 unspecified-behaviour.

- `interpolate_color` at 0x8029728: return value: source gives 0x786a, binary gives 0xf7b for mem[0x20000028]=0x33 mem[0x20000029]=0x01 mem[0x2000002a]=0x00 mem[0x2000002b]=0x00 mem[0x20000290]=0x00 mem[0x20000291]=0x00 mem[0x20000292]=0x00 mem[0x20000293]=0x00 (**cverif-false-alarm**, interpolate-color)
- `flash_write_words` at 0x803b538: binary reads 4 byte(s) of the peripheral register at 0x52002110 (instruction at 0x803298e) where the source makes no such access (**unspecified-behaviour**, flash-word-uninit)
- `check_file_contents` at 0x8045680: argument 1 of call #7 to strncpy: source gives 0x2000c0c4, binary gives 0x2000c110 for r1=0x7fc00000 r2=0x400000 ret0:memcmp=0x0 ret1:load_vendor_header=0xaaaaaaaa ret2:load_image_header=0xaaaaaaaa ret3:check_image_contents_ADV=0xaaaaaaaa ret4:load_vendor_header=0x0 mem[0x20000028]=0x40 mem[0x20000029]=0x01 mem[0x2000002a]=0x00 mem[0x2000002b]=0x00 mem[0x20000290]=0x00 mem[0x20000291]=0x00 mem[0x20000292]=0x00 mem[0x20000293]=0x00 (**cverif-false-alarm**, arg-eval-order)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/onekey-core.ct` (18 marks placed; 41 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 2 bounded, 2 inconclusive, 21 proved, 1 unsupported, 45 violation.

- `random32`: not constant time (**declassified-by-design**, ct-rejection-sampling)
- `rng_read`: the condition of the branch `beq 0x803c66a` depends on secrets (embed/trezorhal/rng.c:41) (**declassified-by-design**, ct-rejection-sampling)
- `rng_get`: the condition of the branch `bne 0x803c698` depends on secrets (embed/trezorhal/rng.c:51) (**declassified-by-design**, ct-rejection-sampling)
- `bn_cmov`: the condition of the branch `beq 0x80246c4` depends on secrets (vendor/trezor-crypto/bignum.c:275) (**timing-leak**, ct-assert-branch)
- `bn_cnegate`: the condition of the branch `beq 0x8024be2` depends on secrets (vendor/trezor-crypto/bignum.c:295) (**timing-leak**, ct-assert-branch)
- `bn_mult_k`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `bn_mod`: not constant time (**timing-leak**, ct-assert-branch)
- `bn_multiply`: not constant time (**timing-leak**, ct-table-index)
- `bn_fast_mod`: `umull r5, r8, r7, r5` gets an operand that depends on secrets; on the Cortex-M7 it takes a number of cycles that nothing documents as fixed (vendor/trezor-crypto/bignum.c:759) (**cverif-false-alarm**, ct-umull-m7)
- `bn_power_mod`: the condition of the branch `bpl 0x8024998` depends on secrets (vendor/trezor-crypto/bignum.c:826) (**cverif-false-alarm**, ct-coarse-memory)
- `bn_sqrt`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `bn_addmod`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `bn_multiply_long`: the address of a 4-byte load depends on secrets (vendor/trezor-crypto/bignum.c:538) (**timing-leak**, ct-table-index)
- `bn_multiply_reduce_step`: `umull r3, r10, r4, r3` gets an operand that depends on secrets; on the Cortex-M7 it takes a number of cycles that nothing documents as fixed (vendor/trezor-crypto/bignum.c:617) (**cverif-false-alarm**, ct-umull-m7)
- `bn_multiply_reduce`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `point_add`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `point_double`: the condition of the branch `cbz r0, 0x8024f7a` depends on secrets (vendor/trezor-crypto/ecdsa.c:97) (**cverif-false-alarm**, ct-coarse-memory)
- `point_multiply`: the condition of the branch `beq 0x802582c` depends on secrets (vendor/trezor-crypto/ecdsa.c:413) (**declassified-by-design**, ct-key-range-check)
- `point_is_infinity`: the condition of the branch `cbz r0, 0x8024f30` depends on secrets (vendor/trezor-crypto/ecdsa.c:144) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_equal`: the condition of the branch `cbz r0, 0x80250da` depends on secrets (vendor/trezor-crypto/ecdsa.c:149) (**cverif-false-alarm**, ct-coarse-memory)
- `point_is_negative_of`: the condition of the branch `cbnz r0, 0x80250ec` depends on secrets (vendor/trezor-crypto/ecdsa.c:156) (**cverif-false-alarm**, ct-coarse-memory)
- `scalar_multiply`: not constant time (**declassified-by-design**, ct-key-range-check)
- `ecdh_multiply`: the condition of the branch `cbz r0, 0x8025bc8` depends on secrets (vendor/trezor-crypto/ecdsa.c:644) (**declassified-by-design**, ct-key-range-check)
- `uncompress_coords`: the condition of the branch `bpl 0x8025a6a` depends on secrets (vendor/trezor-crypto/ecdsa.c:941) (**cverif-false-alarm**, ct-coarse-memory)
- `ecdsa_get_public_key65`: the condition of the branch `cbz r0, 0x80259ba` depends on secrets (vendor/trezor-crypto/ecdsa.c:816) (**declassified-by-design**, ct-key-range-check)
- `ecdsa_read_pubkey`: not constant time (**cverif-false-alarm**, ct-coarse-memory)
- `ecdsa_validate_pubkey`: the condition of the branch `beq 0x8025a92` depends on secrets (vendor/trezor-crypto/ecdsa.c:978) (**cverif-false-alarm**, ct-coarse-memory)
- `generate_k_random`: the condition of the branch `bne 0x8024ec0` depends on secrets (vendor/trezor-crypto/ecdsa.c:181) (**declassified-by-design**, ct-rejection-sampling)
- `curve_to_jacobian`: not constant time (**declassified-by-design**, ct-rejection-sampling)
- `jacobian_to_curve`: not constant time (**timing-leak**, ct-assert-branch)
- `point_jacobian_add`: the condition of the branch `beq 0x802542c` depends on secrets (vendor/trezor-crypto/ecdsa.c:266) (**cverif-false-alarm**, ct-coarse-memory)
- `point_jacobian_double`: not constant time (**cverif-false-alarm**, ct-umull-m7)
- `aes_encrypt_key128`: the address of a 4-byte load depends on secrets (vendor/trezor-crypto/aes/aeskey.c:91) (**timing-leak**, ct-aes-sbox)
- `aes_encrypt`: the condition of the branch `beq 0x8026b82` depends on secrets (vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-key-length)
- `aes_decrypt`: the condition of the branch `beq 0x802789c` depends on secrets (vendor/trezor-crypto/aes/aescrypt.c:239) (**spec-too-broad**, ct-aes-key-length)
- `aes_ecb_decrypt`: the condition of the branch `beq 0x802686c` depends on secrets (vendor/trezor-crypto/aes/aes_modes.c:203) (**declassified-by-design**, ct-se-wire)
- `aes_cbc_encrypt`: not constant time (**spec-too-broad**, ct-aes-key-length)
- `aes_cbc_decrypt`: the condition of the branch `beq 0x8026a08` depends on secrets (vendor/trezor-crypto/aes/aes_modes.c:363) (**declassified-by-design**, ct-se-wire)
- `dwt_delay_ms`: `udiv r4, r1, r7` gets an operand that depends on secrets; on the Cortex-M7 it takes a number of cycles that nothing documents as fixed (embed/trezorhal/systick.c:117) (**cverif-false-alarm**, ct-coarse-memory)
- `thd89_transmit_ex`: the condition of the branch `bne 0x8043280` depends on secrets (embed/trezorhal/thd89.c:572) (**declassified-by-design**, ct-se-wire)
- `se_random_encrypted_ex`: the condition of the branch `bne 0x8043a06` depends on secrets (embed/trezorhal/se_thd89.c:324) (**declassified-by-design**, ct-se-wire)
- `i2c_master_send`: the condition of the branch `beq 0x8042f9c` depends on secrets (embed/trezorhal/thd89.c:290) (**cverif-false-alarm**, ct-coarse-memory)
- `i2c_master_recive`: the condition of the branch `beq 0x8043184` depends on secrets (embed/trezorhal/thd89.c:422) (**cverif-false-alarm**, ct-coarse-memory)
- `cal_mac`: the condition of the branch `beq 0x8043784` depends on secrets (embed/trezorhal/se_thd89.c:139) (**declassified-by-design**, ct-se-wire)
- `se_transmit_mac_ex`: the condition of the branch `beq 0x8043d22` depends on secrets (embed/trezorhal/se_thd89.c:214) (**declassified-by-design**, ct-se-wire)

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
