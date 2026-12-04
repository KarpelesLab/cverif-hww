"""Firmware image formats: take a published (signed) image apart.

    fwimage.py trezor-legacy IMAGE --out DIR --header-addr HEX
    fwimage.py trezor-core   IMAGE --out DIR --header-addr HEX --vendor-header-len N
                             [--chunk-size N --hash sha256|blake2s]
    fwimage.py trezor-boot   IMAGE --out DIR --header-addr HEX --chunk-size N --hash H
    fwimage.py onekey-legacy IMAGE --out DIR --header-addr HEX
    fwimage.py transplant    ELF CODE --code-addr HEX [--segment OFFSET@ADDR]... --out FILE

transplant writes a copy of ELF (the local build) in which every loadable section holds
the bytes found at its load address in CODE (the published code), and reports which bytes
of CODE no section covers. cverif then reads the published bytes with the build's records
(core, compiler, symbols); the symbols are a hypothesis each proof has to confirm.

Writes into DIR:
  unsigned.bin   the image with every signature field zeroed: what a local build produces
  code.bin       the code that runs on the device, without headers
  image.json     what was found: offsets, version, load address of code.bin, hash checks

Only the Python standard library is used, and the image is read as data.
"""

import argparse
import hashlib
import json
import os
import struct
import sys


def u32(b, off):
    return struct.unpack_from("<I", b, off)[0]


def check_chunk_hashes(code, hashes, chunk_size, hdrlen, padding=None, hashfn=hashlib.sha256):
    """The header commits to the code by the hash (SHA-256 or BLAKE2s, per model) of
    fixed-size chunks. The first chunk is shorter by the headers before the code (headers
    and code share the chunk grid); the last non-empty chunk is padded to its full size when
    the model pads (trezorlib's code_hashes)."""
    out = []
    start = 0
    for i, h in enumerate(hashes):
        end = (i + 1) * chunk_size - hdrlen
        chunk = code[start:end]
        if padding is not None and start < len(code) < end:
            chunk += padding * (end - start - len(chunk))
        if not chunk:
            out.append({"chunk": i, "ok": h == bytes(32), "empty": True})
        else:
            out.append({"chunk": i, "ok": hashfn(chunk).digest() == h,
                        "offset": start, "size": len(chunk)})
        start = end
    return out


HASHES = {"sha256": hashlib.sha256, "blake2s": hashlib.blake2s}


def core_header_facts(fw, hdrlen, code, code_offset, chunk_size, hash_name):
    """Facts of a core firmware header (TRZF) or core bootloader header (TRZB), same layout:
    the chunk hashes, and the fingerprint (trezorlib FirmwareImage.digest(): the hash of the
    header with every signature field zeroed, which the vendor's releases.json gives)."""
    hashfn = HASHES[hash_name]
    hashes = [fw[0x20 + 32 * i:0x40 + 32 * i] for i in range(16)]
    hdr = bytearray(fw[:hdrlen])
    hdr[0x220:0x2E3] = bytes(0x2E3 - 0x220)  # v1 signatures and key indexes
    hdr[0x3BF:0x400] = bytes(0x400 - 0x3BF)  # sigmask and signature
    return {
        "hw_model": fw[0x18:0x1C].decode("ascii", "replace"),
        "hw_revision": fw[0x1C],
        "monotonic_version": fw[0x1D],
        "fix_version": "%d.%d.%d" % tuple(fw[0x14:0x17]),
        "hash": hash_name,
        "chunk_size": chunk_size,
        "chunk_hashes": check_chunk_hashes(code, hashes, chunk_size, code_offset, None, hashfn),
        "fingerprint": hashfn(bytes(hdr)).hexdigest(),
    }


def trezor_legacy(img, header_addr):
    """Trezor One: optional 256-byte TRZR legacy header, then the 1024-byte TRZF v2 header."""
    info = {"format": "trezor-legacy"}
    if img[:4] == b"TRZR":
        info["legacy_header"] = {"codelen": u32(img, 4)}
        img = img[256:]
        info["legacy_header_stripped"] = 256
    if img[:4] != b"TRZF":
        raise SystemExit("not a Trezor One v2 image (no TRZF magic)")
    # The format document calls offset 4 "hdrlen", but legacy/firmware/header.S stores the
    # reset handler's address there; the header is always 1024 bytes.
    hdrlen = 1024
    reset_handler = u32(img, 4)
    codelen = u32(img, 0x0C)
    if len(img) != hdrlen + codelen:
        raise SystemExit("unexpected header length %d / code length %d for a file of %d bytes"
                         % (hdrlen, codelen, len(img)))
    ver = struct.unpack_from("4B", img, 0x10)
    fix = struct.unpack_from("4B", img, 0x14)
    hashes = [img[0x20 + 32 * i:0x40 + 32 * i] for i in range(16)]
    unsigned = bytearray(img)
    unsigned[0x220:0x2E3] = bytes(0x2E3 - 0x220)  # sig1..sig3 and their key indices
    code = img[hdrlen:]
    info.update({
        "header_len": hdrlen,
        "code_len": codelen,
        "reset_handler": reset_handler,
        "hw_model": img[0x18:0x1C].decode("ascii", "replace"),
        "version": "%d.%d.%d" % ver[:3],
        "fix_version": "%d.%d.%d" % fix[:3],
        "header_addr": header_addr,
        "code_addr": header_addr + hdrlen,
        "sigindex": list(img[0x2E0:0x2E3]),
        "signed": any(img[0x220:0x2E0]),
        # trezorlib _modeldata/T1B1.py: 64 KiB chunks, padded with 0xff
        "chunk_hashes": check_chunk_hashes(code, hashes, 64 * 1024, hdrlen, b"\xff"),
    })
    return info, bytes(unsigned), code


def onekey_legacy(img, header_addr):
    """OneKey Classic 1S (and other OneKey forks of the T1 legacy firmware): a 1024-byte
    TRZF header (legacy/firmware/header.S, image_header in legacy/fw_signatures.h), code.

    Differences from Trezor One: four signature slots (sig1..sig4 at 0x220, their key
    indices at 0x320), chunk hashes over 256 KiB chunks (the first 255 KiB of code, since
    the header shares the first chunk) padded with 0xff (legacy/bootloader/firmware_sign.py),
    and OneKey fields after the reserved bytes: purpose (0 general, 1 bitcoin-only),
    minimum SE version, OneKey's own version. The Trezor version field holds 2.99.99."""
    info = {"format": "onekey-legacy"}
    if img[:4] != b"TRZF":
        raise SystemExit("not a OneKey legacy image (no TRZF magic)")
    hdrlen = 1024
    codelen = u32(img, 0x0C)
    if len(img) != hdrlen + codelen:
        raise SystemExit("unexpected code length %d for a file of %d bytes" % (codelen, len(img)))
    ver = struct.unpack_from("4B", img, 0x10)
    fix = struct.unpack_from("4B", img, 0x14)
    hashes = [img[0x20 + 32 * i:0x40 + 32 * i] for i in range(16)]
    sig_start, sig_end = 0x220, 0x324  # sig1..sig4, sigindex1..4
    unsigned = bytearray(img)
    unsigned[sig_start:sig_end] = bytes(sig_end - sig_start)
    code = img[hdrlen:]
    se_min = struct.unpack_from("4B", img, 0x3B7)
    okver = struct.unpack_from("4B", img, 0x3BB)
    info.update({
        "header_len": hdrlen,
        "code_len": codelen,
        "reset_handler": u32(img, 4),
        "expiry": u32(img, 8),
        "hw_model": img[0x18:0x1C].decode("ascii", "replace"),
        "hw_revision": img[0x1C],
        "trezor_version": "%d.%d.%d" % ver[:3],
        "fix_version": "%d.%d.%d" % fix[:3],
        "version": "%d.%d.%d" % okver[:3],
        "purpose": u32(img, 0x3B3),
        "se_minimum_version": "%d.%d.%d" % se_min[:3],
        "header_addr": header_addr,
        "code_addr": header_addr + hdrlen,
        "sigindex": list(img[0x320:0x324]),
        "signed": any(img[sig_start:0x320]),
        # bytes the signatures cover but nothing in the build writes (reserved, the
        # unused trailing signature area): expected all zero
        "reserved_nonzero": [o for o in list(range(0x324, 0x3B3)) + list(range(0x3BF, 0x400)) if img[o]],
        "chunk_hashes": check_chunk_hashes(code, hashes, 256 * 1024, hdrlen, b"\xff"),
    })
    return info, bytes(unsigned), code


def trezor_core(img, header_addr, vhdr_len, chunk_size=None, hash_name=None):
    """Trezor T / Safe: vendor header (TRZV), firmware header (TRZF), code.
    With chunk_size and hash_name (trezorlib _modeldata/<MODEL>.py hash_params), the header's
    chunk hashes are checked and its fingerprint computed."""
    info = {"format": "trezor-core"}
    if img[:4] != b"TRZV":
        raise SystemExit("no vendor header (TRZV) at the start of the image")
    vlen = u32(img, 4)
    if vlen != vhdr_len:
        raise SystemExit("vendor header length %d, expected %d" % (vlen, vhdr_len))
    fw = img[vlen:]
    if fw[:4] != b"TRZF":
        raise SystemExit("no firmware header (TRZF) after the vendor header")
    hdrlen = u32(fw, 4)
    codelen = u32(fw, 0x0C)
    ver = struct.unpack_from("4B", fw, 0x10)
    unsigned = bytearray(img)
    sig_off = vlen + 0x3BF
    unsigned[sig_off:sig_off + 65] = bytes(65)  # sigmask and signature
    code = fw[hdrlen:hdrlen + codelen]
    info.update({
        "vendor_header_len": vlen,
        "header_len": hdrlen,
        "code_len": codelen,
        "version": "%d.%d.%d" % ver[:3],
        "header_addr": header_addr,
        "code_addr": header_addr + vlen + hdrlen,
        "signed": any(img[sig_off:sig_off + 65]),
        "trailing_bytes": len(fw) - hdrlen - codelen,
    })
    if chunk_size:
        info.update(core_header_facts(fw, hdrlen, code, vlen + hdrlen, chunk_size, hash_name))
    return info, bytes(unsigned), code


def trezor_boot(img, header_addr, chunk_size, hash_name):
    """Trezor T / Safe bootloader: header (TRZB, the firmware header's layout), code. Signed
    by SatoshiLabs' keys (sigmask, signature), checked by the boardloader."""
    if img[:4] != b"TRZB":
        raise SystemExit("not a core bootloader image (no TRZB magic)")
    hdrlen = u32(img, 4)
    codelen = u32(img, 0x0C)
    if len(img) != hdrlen + codelen:
        raise SystemExit("header length %d + code length %d != file size %d" % (hdrlen, codelen, len(img)))
    unsigned = bytearray(img)
    unsigned[0x3BF:0x400] = bytes(0x400 - 0x3BF)
    code = img[hdrlen:]
    info = {"format": "trezor-boot", "header_len": hdrlen, "code_len": codelen,
            "version": "%d.%d.%d" % tuple(img[0x10:0x13]), "header_addr": header_addr,
            "code_addr": header_addr + hdrlen, "signed": any(img[0x3BF:0x400])}
    info.update(core_header_facts(img, hdrlen, code, hdrlen, chunk_size, hash_name))
    return info, bytes(unsigned), code


def transplant(elf, code, code_addr, segments=None, outside_ok=False):
    """Replace the contents of the loadable sections of a little-endian ELF32 file.
    CODE is loaded at code_addr; or, with segments [(offset, addr), ...], the bytes from
    each offset of CODE up to the next one are loaded at addr (an image split over
    non-contiguous flash, concatenated in the file).
    A section wholly outside the image is an error, or with outside_ok listed under
    "outside" (with whether it holds code) and left as built: RAM contents a build leaves in
    the ELF without the image carrying them (a framebuffer section without NOLOAD)."""
    segs = sorted(segments or [(0, code_addr)])
    bounds = [(off, addr, (segs[i + 1][0] if i + 1 < len(segs) else len(code)) - off)
              for i, (off, addr) in enumerate(segs)]

    def offset_of(lma, size):
        for off, addr, n in bounds:
            if addr <= lma and lma + size <= addr + n:
                return off + lma - addr
        return None

    def addr_of(i):
        for off, addr, n in bounds:
            if off <= i < off + n:
                return addr + i - off
        return None

    elf = bytearray(elf)
    if elf[:4] != b"\x7fELF" or elf[4] != 1 or elf[5] != 1:
        raise SystemExit("not a little-endian ELF32 file")
    e_phoff, e_shoff = struct.unpack_from("<II", elf, 0x1C)
    e_phentsize, e_phnum, e_shentsize, e_shnum, e_shstrndx = struct.unpack_from("<HHHHH", elf, 0x2A)
    phdrs = []
    for i in range(e_phnum):
        p_type, p_offset, p_vaddr, p_paddr, p_filesz = struct.unpack_from("<IIIII", elf, e_phoff + i * e_phentsize)
        if p_type == 1 and p_filesz:  # PT_LOAD
            phdrs.append((p_offset, p_paddr, p_filesz))
    shdrs = [struct.unpack_from("<IIIIIIIIII", elf, e_shoff + i * e_shentsize) for i in range(e_shnum)]
    stroff = shdrs[e_shstrndx][4]

    def name(off):
        end = elf.index(b"\0", stroff + off)
        return elf[stroff + off:end].decode()

    covered = bytearray(len(code))
    outside = []
    seg_starts = {off for off, _, _ in bounds}
    sections = []
    for sh in shdrs:
        sh_name, sh_type, sh_flags, sh_addr, sh_offset, sh_size = sh[:6]
        if sh_type in (0, 8) or not (sh_flags & 2) or not sh_size:  # NULL, NOBITS; SHF_ALLOC
            continue
        lma = None
        for p_offset, p_paddr, p_filesz in phdrs:
            if p_offset <= sh_offset and sh_offset + sh_size <= p_offset + p_filesz:
                lma = p_paddr + (sh_offset - p_offset)
        if lma is None:
            raise SystemExit("section %s is in no loadable segment" % name(sh_name))
        start = offset_of(lma, sh_size)
        if start is None and outside_ok and all(
                lma + sh_size <= addr or addr + n <= lma for _, addr, n in bounds):
            outside.append({"name": name(sh_name), "addr": sh_addr, "load_addr": lma, "size": sh_size,
                            "code": bool(sh_flags & 4)})
            continue
        if start is None:
            raise SystemExit("section %s (load address %#x, %d bytes) is outside the published code"
                             % (name(sh_name), lma, sh_size))
        new = code[start:start + sh_size]
        changed = sum(1 for x, y in zip(new, elf[sh_offset:sh_offset + sh_size]) if x != y)
        elf[sh_offset:sh_offset + sh_size] = new
        covered[start:start + sh_size] = b"\1" * sh_size
        sections.append({"name": name(sh_name), "addr": sh_addr, "load_addr": lma, "size": sh_size,
                         "bytes_changed": changed})
    gaps = []
    i = 0
    while i < len(code):
        if covered[i]:
            i += 1
            continue
        j = i
        while j < len(code) and not covered[j] and (j == i or j not in seg_starts):
            j += 1
        gaps.append({"addr": addr_of(i), "size": j - i,
                     "all_ff": all(b == 0xFF for b in code[i:j]), "all_zero": not any(code[i:j])})
        i = j
    return bytes(elf), {"sections": sections, "uncovered": gaps, "outside": outside}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("format", choices=["trezor-legacy", "trezor-core", "trezor-boot", "onekey-legacy",
                                       "transplant"])
    ap.add_argument("image")
    ap.add_argument("code", nargs="?")
    ap.add_argument("--out", required=True)
    ap.add_argument("--header-addr", type=lambda s: int(s, 16))
    ap.add_argument("--code-addr", type=lambda s: int(s, 16))
    ap.add_argument("--vendor-header-len", type=int)
    ap.add_argument("--chunk-size", type=int, help="code hash chunk size (trezor-core, trezor-boot)")
    ap.add_argument("--hash", choices=sorted(HASHES), help="code hash function (trezor-core, trezor-boot)")
    ap.add_argument("--outside-ok", action="store_true",
                    help="transplant: list sections wholly outside CODE instead of failing")
    ap.add_argument("--segment", action="append", default=[],
                    help="transplant: OFFSET@ADDR (hex), CODE from OFFSET on is loaded at ADDR")
    a = ap.parse_args()
    if a.format == "transplant":
        with open(a.image, "rb") as f:
            elf = f.read()
        with open(a.code, "rb") as f:
            code = f.read()
        segs = [tuple(int(x, 16) for x in s.split("@")) for s in a.segment]
        out, info = transplant(elf, code, a.code_addr, segs or None, a.outside_ok)
        with open(a.out, "wb") as f:
            f.write(out)
        with open(a.out + ".json", "w") as f:
            json.dump(info, f, indent=1)
        return
    with open(a.image, "rb") as f:
        img = f.read()
    if a.format == "trezor-legacy":
        info, unsigned, code = trezor_legacy(img, a.header_addr)
    elif a.format == "onekey-legacy":
        info, unsigned, code = onekey_legacy(img, a.header_addr)
    elif a.format == "trezor-boot":
        info, unsigned, code = trezor_boot(img, a.header_addr, a.chunk_size, a.hash)
    else:
        info, unsigned, code = trezor_core(img, a.header_addr, a.vendor_header_len, a.chunk_size, a.hash)
    os.makedirs(a.out, exist_ok=True)
    with open(os.path.join(a.out, "unsigned.bin"), "wb") as f:
        f.write(unsigned)
    with open(os.path.join(a.out, "code.bin"), "wb") as f:
        f.write(code)
    info["image_sha256"] = hashlib.sha256(img).hexdigest()
    info["unsigned_sha256"] = hashlib.sha256(unsigned).hexdigest()
    info["code_sha256"] = hashlib.sha256(code).hexdigest()
    with open(os.path.join(a.out, "image.json"), "w") as f:
        json.dump(info, f, indent=1)
    bad = [c for c in info.get("chunk_hashes", []) if not c["ok"]]
    if bad:
        print("fwimage: %d code chunk hash(es) do not match the header" % len(bad), file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
