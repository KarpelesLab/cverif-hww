# onekey/classic1s 3.21.0

Verified on 2026-12-21 with cverif 0.2.5.

## Result

| | |
|---|---|
| functions | 1978 proved, 336 bounded, 1 mismatch, 140 inconclusive, 22 unsupported |
| code bytes proved | 1335752 of 1553512 (86.0%) |
| source statements and branches proved | 36025 of 57634 (62.5%) |
| initialised data | 1977 objects compared, 0 differ |

### Mismatches

Each is triaged in [findings.json](findings.json): a real difference, a construct C leaves open, or a cverif false alarm.

Verdicts: 1 cverif-false-alarm.

- `formatProtocol` at 0x805e228: return value: source gives 0x1, binary gives 0x0 for r0=0x7bfe04fd r2=0x7bffdffd ret0:memset=0x7bffdffd ret1:strlen=0x1 mem[0x200015a4]=0xff mem[0x200015a5]=0xff mem[0x200015a6]=0xff mem[0x200015a7]=0xff mem[0x20001768]=0x00 mem[0x20002a6c]=0x00 mem[0x20002a7c]=0x00 mem[0x20003708]=0x00 (**cverif-false-alarm**, string-literal-null)

## Constant time

Functions marked constant time by the specs `ct/trezor-crypto.ct`, `ct/secp256k1-zkp.ct`, `ct/onekey-legacy.ct` (42 marks placed; 38 names absent from this image): cverif checks that their machine code's timing does not depend on the marked secrets, nor does that of every helper they pass secrets to.

Claims: 120 inconclusive, 52 proved, 11 violation.

- `aes_encrypt_key128`: the address of a 4-byte load depends on secrets (../vendor/trezor-crypto/aes/aeskey.c:91) (**timing-leak**, ct-table-index)
- `aes_encrypt_key256`: the address of a 4-byte load depends on secrets (../vendor/trezor-crypto/aes/aeskey.c:194) (**timing-leak**, ct-aes-key-expansion)
- `aes_encrypt`: the condition of the branch `beq 0x807edf6` depends on secrets (../vendor/trezor-crypto/aes/aescrypt.c:104) (**spec-too-broad**, ct-aes-cbc-status)
- `aes_decrypt_key128`: the address of a 4-byte load depends on secrets (../vendor/trezor-crypto/aes/aeskey.c:316) (**timing-leak**, ct-table-index)
- `aes_decrypt_key256`: the address of a 4-byte load depends on secrets (../vendor/trezor-crypto/aes/aeskey.c:494) (**timing-leak**, ct-aes-key-expansion)
- `aes_decrypt`: the condition of the branch `beq 0x807faf8` depends on secrets (../vendor/trezor-crypto/aes/aescrypt.c:239) (**spec-too-broad**, ct-aes-cbc-status)
- `aes_cbc_encrypt`: not constant time (**declassified-by-design**, ct-se-wire)
- `aes_cbc_decrypt`: not constant time (**declassified-by-design**, ct-se-wire)
- `thd89_v2_calculate_request_mac`: not constant time (**declassified-by-design**, ct-se-wire)
- `thd89_v2_calculate_response_mac`: not constant time (**declassified-by-design**, ct-se-wire)
- `session_generate_master_seed`: argument 1 of the call to strnlen points to secret memory, and strnlen reads the string up to its terminator or its length: its time depends on the bytes there (se_chip.c:150) (**declassified-by-design**, ct-se-wire)

## Chain of evidence

| step | fact |
|---|---|
| fetch | `https://github.com/OneKeyHQ/firmware-classic1s/releases/download/v3.21.0/classic1s.3.21.0-Stable-be08c78.signed.bin`, sha256 `91a6c206db5d8565557761027606f9bae7cb4a2451fe26014d4b640f9f8b1dbd` |
| header | the signed header's code hashes match the code |
| source | https://github.com/OneKeyHQ/firmware-classic1s.git, tag `v3.21.0`, commit `be08c78d2230f11028bca55ae65469e64ad45e4a` (the commit the vendor's release metadata names) |
| build | the vendor's reproducible build **reproduces** the published image, signatures zeroed (sha256 `baf281ff823848b0c4eccf712bec62ecb98610ffbe0b66a8d07da551c5ef6d1e`) |
| bundle | 270 translation units linked into the firmware; relink with a map identical; 113 linked inputs without source (toolchain libraries) |
| toolchain | arm-none-eabi-gcc (Arm GNU Toolchain 12.2.Rel1 (Build arm-12.24)) 12.2.1 20221205 |
| extract | code at 0x8010400, 1558488 bytes; every published byte is in a section of the ELF verified |
| verify | cverif on the published bytes, 1 flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |

Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).
