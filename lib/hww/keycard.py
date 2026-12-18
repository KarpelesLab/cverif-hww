"""Keycard Shell (keycard-tech/keycard-shell) images: the firmware and the bootloader.

    keycard.py image IMAGE --out DIR --kind firmware|bootloader --code-addr HEX [--hash HEX]
    keycard.py fwhash IMAGE
    keycard.py keyless IMAGE

Layout of both (stm32/STM32H573VITX_FLASH.ld, tools/common.py): the Cortex-M33 vector table
(FW_IV_SIZE = 588 bytes, 147 entries), then section .header: 64 bytes at offset 588 (firmware:
.fw_signature, the secp256k1 compact signature over the firmware hash; bootloader:
.fw_verification_key, the public key the bootloader checks firmware against, which the vendor's
CI fills with random bytes, tools/bootloader-perso.py), then code and data.

The firmware hash (tools/firmware-hash.py, what the bootloader checks and what the release's
sha256 file lists) is sha256(fw[0:588] || fw[652:]) over the image padded with 0xFF to the
firmware area, FW_SIZE = 76 pages of 8 KiB. The bootloader's published hash is a plain sha256.

image: writes DIR/image.json (the facts and checks), DIR/code.bin (the file as published: what
is written to flash at --code-addr) and DIR/unsigned.bin (the 64 bytes at 588 zeroed: what a
local build gives, up to its own test signature or random key, zeroed the same way). With
--hash, fails unless the image's hash (firmware hash, or plain sha256 for the bootloader) is
the one given. Also checks the vector table: initial stack pointer in RAM, reset handler a
Thumb address inside the image.
fwhash: prints the firmware hash of IMAGE.
keyless: prints the sha256 of IMAGE with the 64 bytes at offset 588 zeroed (for the bootloader,
whose key there is random in the CI's build and in any rebuild).

Only the Python standard library is used, and the files are read as data.
"""

import argparse
import hashlib
import json
import os
import struct
import sys

PAGE_SIZE = 8192
FW_SIZE = 76 * PAGE_SIZE
BL_SIZE = 4 * PAGE_SIZE
FW_IV_SIZE = 588
SIG_SIZE = 64
RAM = (0x20000000, 0x20000000 + 640 * 1024)


def fw_hash(img):
    fw = bytearray(b"\xff") * FW_SIZE
    fw[:len(img)] = img
    h = hashlib.sha256()
    h.update(fw[:FW_IV_SIZE])
    h.update(fw[FW_IV_SIZE + SIG_SIZE:])
    return h.hexdigest()


def zeroed(img):
    b = bytearray(img)
    b[FW_IV_SIZE:FW_IV_SIZE + SIG_SIZE] = bytes(SIG_SIZE)
    return bytes(b)


def image(img, kind, code_addr, want=None):
    area = FW_SIZE if kind == "firmware" else BL_SIZE
    errors = []
    if len(img) > area:
        errors.append("%d bytes, more than the %s area (%d)" % (len(img), kind, area))
    if len(img) < FW_IV_SIZE + SIG_SIZE + 4:
        raise SystemExit("image too short: %d bytes" % len(img))
    sp, reset = struct.unpack_from("<II", img, 0)
    facts = {
        "format": "keycard-shell-" + kind,
        "code_addr": code_addr,
        "code_len": len(img),
        "header_offset": FW_IV_SIZE,
        "header_len": SIG_SIZE,
        "initial_sp": "%#x" % sp,
        "reset_handler": "%#x" % reset,
        "sha256": hashlib.sha256(img).hexdigest(),
    }
    if not RAM[0] <= sp <= RAM[1]:
        errors.append("initial stack pointer %#x is not in RAM" % sp)
    if not (reset & 1 and code_addr <= (reset & ~1) < code_addr + len(img)):
        errors.append("reset handler %#x is not a Thumb address in the image" % reset)
    if kind == "firmware":
        facts["firmware_hash"] = fw_hash(img)
        facts["signature"] = img[FW_IV_SIZE:FW_IV_SIZE + SIG_SIZE].hex()
        facts["fw_version"] = img[FW_IV_SIZE + SIG_SIZE:FW_IV_SIZE + SIG_SIZE + 4].hex()
        got = facts["firmware_hash"]
    else:
        facts["verification_key"] = img[FW_IV_SIZE:FW_IV_SIZE + SIG_SIZE].hex()
        got = facts["sha256"]
    if want:
        facts["published_hash"] = want
        facts["hash_ok"] = got == want
        if got != want:
            errors.append("%s hash %s, the release's sha256 file gives %s" % (kind, got, want))
    facts["errors"] = errors
    return facts


def main():
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest="cmd", required=True)
    p = sub.add_parser("image")
    p.add_argument("image")
    p.add_argument("--out", required=True)
    p.add_argument("--kind", choices=["firmware", "bootloader"], required=True)
    p.add_argument("--code-addr", required=True, type=lambda s: int(s, 16))
    p.add_argument("--hash")
    for c in ("fwhash", "keyless"):
        sub.add_parser(c).add_argument("image")
    a = ap.parse_args()
    with open(a.image, "rb") as f:
        img = f.read()
    if a.cmd == "fwhash":
        print(fw_hash(img))
        return
    if a.cmd == "keyless":
        print(hashlib.sha256(zeroed(img)).hexdigest())
        return
    facts = image(img, a.kind, a.code_addr, a.hash)
    os.makedirs(a.out, exist_ok=True)
    with open(os.path.join(a.out, "code.bin"), "wb") as f:
        f.write(img)
    with open(os.path.join(a.out, "unsigned.bin"), "wb") as f:
        f.write(zeroed(img))
    with open(os.path.join(a.out, "image.json"), "w") as f:
        json.dump(facts, f, indent=1)
    if facts["errors"]:
        sys.exit("\n".join(facts["errors"]))


if __name__ == "__main__":
    main()
