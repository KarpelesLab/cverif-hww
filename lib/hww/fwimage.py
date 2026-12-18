"""Firmware image formats: take a published (signed) image apart.

    fwimage.py trezor-legacy IMAGE --out DIR --header-addr HEX
    fwimage.py trezor-core   IMAGE --out DIR --header-addr HEX --vendor-header-len N
                             [--chunk-size N --hash sha256|blake2s]
    fwimage.py trezor-boot   IMAGE --out DIR --header-addr HEX --chunk-size N --hash H
    fwimage.py onekey-legacy IMAGE --out DIR --header-addr HEX
    fwimage.py onekey-core   IMAGE --out DIR --header-addr HEX [--p1-len HEX --p2-addr HEX]
    fwimage.py keepkey       IMAGE --out DIR --header-addr HEX [--pubkeys pubkeys.h]
    fwimage.py bitbox02      IMAGE --out DIR --code-addr HEX [--root-keys bootloader.c]
    fwimage.py trezor-secmon IMAGE --out DIR --vendor-header-len N --header-addr HEX [--committed F --rebuilt F]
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


TRZQ_PQ_SIG_LEN, TRZQ_EC_SIG_LEN, TRZQ_SIGS = 7856, 64, 2


def trezor_boot_q(img, header_addr):
    """Trezor Safe 7 bootloader: boot header TRZQ (core/embed/sec/image/inc/sec/boot_header.h),
    then the code at header_addr + header_size. The header's authenticated part (auth_size
    bytes) and the code are the leaf of a Merkle tree, sha256(0x00 || auth || sha256(code));
    the proof nodes that follow (count, then 32-byte nodes) give the root, which two SLH-DSA
    and two EC signatures sign (checked by the boardloader; not here)."""
    hdrlen, auth, codelen = u32(img, 0x1C), u32(img, 0x20), u32(img, 0x24)
    if len(img) != hdrlen + codelen:
        raise SystemExit("header size %d + code size %d != file size %d" % (hdrlen, codelen, len(img)))
    nodes = u32(img, auth)
    sig_start = auth + 4 + 32 * nodes
    sig_end = sig_start + TRZQ_SIGS * (TRZQ_PQ_SIG_LEN + TRZQ_EC_SIG_LEN)
    if sig_end + 4 > hdrlen:
        raise SystemExit("Merkle proof and signatures overrun the header")
    code = img[hdrlen:]
    root = hashlib.sha256(b"\x00" + img[:auth] + hashlib.sha256(code).digest()).digest()
    leaf = root
    for i in range(nodes):
        n = img[auth + 4 + 32 * i:auth + 36 + 32 * i]
        root = hashlib.sha256(b"\x01" + min(n, root) + max(n, root)).digest()
    unsigned = bytearray(img)
    unsigned[sig_start:sig_end] = bytes(sig_end - sig_start)
    v = img[0x0C:0x10]
    info = {"format": "trezor-boot-trzq", "hw_model": img[4:8].decode("ascii", "replace"),
            "hw_revision": u32(img, 8), "version": "%d.%d.%d" % tuple(v[:3]),
            "fix_version": "%d.%d.%d" % tuple(img[0x10:0x13]),
            "min_prev_version": "%d.%d.%d" % tuple(img[0x14:0x17]),
            "monotonic_version": img[0x18], "sigmask": img[0x19],
            "header_len": hdrlen, "auth_len": auth, "code_len": codelen,
            "storage_address": u32(img, 0x28), "firmware_root": img[0x2C:0x4C].hex(),
            "merkle_proof_nodes": nodes, "merkle_leaf": leaf.hex(), "merkle_root": root.hex(),
            "signatures_range": [sig_start, sig_end], "firmware_type": img[sig_end],
            "header_addr": header_addr, "code_addr": header_addr + hdrlen,
            "signed": any(img[sig_start:sig_end]),
            "signatures_checked": False}
    return info, bytes(unsigned), code


def trezor_secmon(img, vhdr_len, header_addr, committed=None, rebuilt=None):
    """T3W1's secure monitor, embedded in the firmware image after the vendor and firmware
    headers: header TSEC (trezorlib firmware/secmon.py: lengths, version, model, sha256 of
    the code at 0x18, sigmask 0x1bf, signature 0x1c0..0x200), then the code. Compared with
    the signed binary committed in the tree and, signature zeroed, with the one built."""
    off = vhdr_len + u32(img, vhdr_len + 4)
    if img[off:off + 4] != b"TSEC":
        raise SystemExit("no TSEC header at offset %#x" % off)
    hlen, clen = u32(img, off + 4), u32(img, off + 8)
    emb = img[off:off + hlen + clen]

    def nosig(b):
        b = bytearray(b)
        b[0x1BF:0x200] = bytes(0x41)
        return bytes(b)

    info = {"format": "trezor-secmon", "offset": off, "header_addr": header_addr + off,
            "code_addr": header_addr + off + hlen, "header_len": hlen, "code_len": clen,
            "version": "%d.%d.%d" % tuple(emb[12:15]), "hw_model": emb[16:20].decode("ascii", "replace"),
            "hw_revision": emb[20], "monotonic": emb[21], "sigmask": emb[0x1BF],
            "sha256": hashlib.sha256(emb).hexdigest(),
            "code_hash_ok": hashlib.sha256(emb[hlen:]).digest() == emb[0x18:0x38]}
    if committed:
        with open(committed, "rb") as f:
            info["same_as_committed"] = f.read() == emb
    if rebuilt:
        with open(rebuilt, "rb") as f:
            info["rebuild_identical"] = nosig(f.read()) == nosig(emb)
        info["rebuild_compared"] = "sigmask and signature zeroed"
    return info


def trezor_boot(img, header_addr, chunk_size, hash_name):
    """Trezor T / Safe bootloader: header (TRZB, the firmware header's layout), code. Signed
    by SatoshiLabs' keys (sigmask, signature), checked by the boardloader."""
    if img[:4] == b"TRZQ":
        return trezor_boot_q(img, header_addr)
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


def onekey_core(img, header_addr, p1_len=None, p2_addr=None):
    """OneKey Pro / Touch (Trezor core fork): vendor header (OKTV), firmware header (TC2F),
    code. The header layout is OneKey's (core/embed/trezorhal/image.h, header.S and
    trezorlib/firmware.py of their tree): 32-byte BLAKE2s hashes of 256 KiB chunks (512 KiB
    when the code is over 4 MiB; then hash_block says so), the chunk grid starting at the
    vendor header, sigmask and signature in the last 65 bytes of the 1 KiB header.

    On the Pro the file is two pieces (SConscript.firmware: objcopy --pad-to 0x081E0000,
    then .flash2): the first P1_LEN bytes go to internal flash at HEADER_ADDR, the rest to
    the QSPI flash at P2_ADDR. Both are code as far as the header is concerned (codelen and
    the hashes cover them)."""
    info = {"format": "onekey-core"}
    if img[:4] == b"TC2B":
        # A bootloader image: the same header, no vendor header.
        vlen = 0
        vhdr = None
        magic = b"TC2B"
    elif img[:4] == b"OKTV":
        magic = b"TC2F"
        vlen = u32(img, 4)
        if vlen % 512 or vlen > 64 * 1024:
            raise SystemExit("vendor header length %d" % vlen)
        vsig_m, vsig_n = img[14], img[15]
        vstr_len = img[32 + 32 * vsig_n]
        vhdr = {"vsig_m": vsig_m, "vsig_n": vsig_n, "vtrust": "%#06x" % struct.unpack_from("<H", img, 16),
                "vendor": img[33 + 32 * vsig_n:33 + 32 * vsig_n + vstr_len].decode("utf-8", "replace"),
                "pubkeys": [img[32 + 32 * i:64 + 32 * i].hex() for i in range(vsig_n)],
                "sigmask": img[vlen - 65], "version": "%d.%d" % (img[12], img[13])}
    else:
        raise SystemExit("neither a vendor header (OKTV) nor a bootloader header (TC2B) at the start")
    fw = img[vlen:]
    if fw[:4] != magic:
        raise SystemExit("no %s header after the vendor header" % magic.decode())
    hdrlen = u32(fw, 4)
    if hdrlen != 1024:
        raise SystemExit("firmware header length %d, expected 1024" % hdrlen)
    expiry = u32(fw, 8)
    codelen = u32(fw, 0x0C)
    if vlen + hdrlen + codelen > len(img):
        raise SystemExit("vendor header %d + header %d + codelen %d is past the end of the file (%d)"
                         % (vlen, hdrlen, codelen, len(img)))
    info["trailing_bytes"] = len(img) - (vlen + hdrlen + codelen)
    info["trailing_all_ff"] = all(b == 0xFF for b in img[vlen + hdrlen + codelen:])
    ver = struct.unpack_from("4B", fw, 0x10)
    fix = struct.unpack_from("4B", fw, 0x14)
    okver = struct.unpack_from("4B", fw, 0x18)
    hash_block = u32(fw, 0x1C)
    hashes = [fw[0x20 + 32 * i:0x40 + 32 * i] for i in range(16)]
    # trezorlib firmware.calculate_code_hashes: hash_block 0 means 256 KiB.
    chunk = hash_block or 256 * 1024
    want_chunk = 256 * 1024 if codelen <= 256 * 1024 * 16 else 512 * 1024
    sig_off = vlen + 0x3BF
    code = fw[hdrlen:hdrlen + codelen]
    unsigned = bytearray(img)
    unsigned[sig_off:sig_off + 65] = bytes(65)  # sigmask and signature
    # What the build leaves (headertool -h fills in the hashes and hash_block afterwards).
    unhashed = bytearray(unsigned)
    unhashed[vlen + 0x1C:vlen + 0x220] = bytes(0x220 - 0x1C)
    info.update({
        "magic": magic.decode(),
        "vendor_header_len": vlen,
        "vendor_header": vhdr,
        "header_len": hdrlen,
        "expiry": expiry,
        "code_len": codelen,
        # the bootloader keeps its version in the Trezor field (OneKey's is zero there)
        "version": "%d.%d.%d" % (okver if magic == b"TC2F" else ver)[:3],
        "trezor_version": "%d.%d.%d.%d" % ver,
        "fix_version": "%d.%d.%d.%d" % fix,
        "hash_block": hash_block,
        "hash_chunk_ok": chunk == want_chunk,
        "purpose": u32(fw, 0x220),
        "se_minimum_version": "%d.%d.%d" % tuple(fw[0x224:0x227]),
        "build_id": fw[0x3AF:0x3BF].hex(),
        "reserved_nonzero": [i for i in range(0x228, 0x3AF) if fw[i]],
        "sigmask": fw[0x3BF],
        "signed": any(img[sig_off:sig_off + 65]),
        "header_addr": header_addr,
        "code_addr": header_addr + vlen + hdrlen,
        "chunk_hashes": check_chunk_hashes(code, hashes, chunk, vlen + hdrlen, hashfn=hashlib.blake2s),
    })
    if not info["hash_chunk_ok"]:
        info["chunk_hashes"].append({"chunk": "hash_block", "ok": False,
                                     "detail": "hash_block %d for a code length of %d" % (hash_block, codelen)})
    pieces = [{"file": "code.bin", "addr": header_addr + vlen + hdrlen, "offset": vlen + hdrlen}]
    if p1_len is not None:
        if p1_len > len(img):
            raise SystemExit("image shorter than its first piece")
        p1_code = img[vlen + hdrlen:p1_len]
        pieces[0]["size"] = len(p1_code)
        if p2_addr is not None and len(img) > p1_len:
            pieces.append({"file": "code2.bin", "addr": p2_addr, "offset": p1_len, "size": len(img) - p1_len})
        code_out = p1_code
    else:
        code_out = code
        pieces[0]["size"] = len(code)
    info["pieces"] = pieces
    return info, bytes(unsigned), code_out, bytes(unhashed)


# secp256k1 (SEC 2), for the KeepKey firmware signatures.
SECP_P = 2**256 - 2**32 - 977
SECP_N = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEBAAEDCE6AF48A03BBFD25E8CD0364141
SECP_G = (0x79BE667EF9DCBBAC55A06295CE870B07029BFCDB2DCE28D959F2815B16F81798,
          0x483ADA7726A3C4655DA4FBFC0E1108A8FD17B448A68554199C47D08FFB10D4B8)


def secp_add(a, b):
    if a is None:
        return b
    if b is None:
        return a
    if a[0] == b[0]:
        if (a[1] + b[1]) % SECP_P == 0:
            return None
        lam = 3 * a[0] * a[0] * pow(2 * a[1], -1, SECP_P) % SECP_P
    else:
        lam = (b[1] - a[1]) * pow(b[0] - a[0], -1, SECP_P) % SECP_P
    x = (lam * lam - a[0] - b[0]) % SECP_P
    return x, (lam * (a[0] - x) - a[1]) % SECP_P


def secp_mul(k, pt):
    r = None
    while k:
        if k & 1:
            r = secp_add(r, pt)
        pt = secp_add(pt, pt)
        k >>= 1
    return r


def secp_pubkey(b):
    """An uncompressed (04 x y) or compressed (02/03 x) secp256k1 public key, checked to be
    on the curve."""
    if len(b) == 65 and b[0] == 4:
        x, y = int.from_bytes(b[1:33], "big"), int.from_bytes(b[33:], "big")
    elif len(b) == 33 and b[0] in (2, 3):
        x = int.from_bytes(b[1:], "big")
        y = pow((x ** 3 + 7) % SECP_P, (SECP_P + 1) // 4, SECP_P)
        if y & 1 != b[0] & 1:
            y = SECP_P - y
    else:
        raise ValueError("not a secp256k1 public key")
    if (y * y - x ** 3 - 7) % SECP_P:
        raise ValueError("public key not on secp256k1")
    return x, y


def ecdsa_verify_digest(pub, sig, digest):
    """ECDSA over secp256k1 on a 32-byte digest, signature r||s (64 bytes), as trezor-crypto's
    ecdsa_verify_digest: the digest taken as a big-endian number mod n, r and s in 1..n-1."""
    r, s = int.from_bytes(sig[:32], "big"), int.from_bytes(sig[32:64], "big")
    if not (0 < r < SECP_N and 0 < s < SECP_N):
        return False
    z = int.from_bytes(digest, "big") % SECP_N
    w = pow(s, -1, SECP_N)
    pt = secp_add(secp_mul(z * w % SECP_N, SECP_G), secp_mul(r * w % SECP_N, pub))
    return pt is not None and pt[0] % SECP_N == r


def keepkey_pubkeys(path):
    """The firmware signing keys from KeepKey's include/keepkey/board/pubkeys.h: the byte
    values of the `pubkey[PUBKEYS][PUBKEY_LENGTH]` initializer, in order."""
    import re
    with open(path) as f:
        text = f.read()
    m = re.search(r"pubkey\s*\[\s*PUBKEYS\s*\]\s*\[\s*PUBKEY_LENGTH\s*\]\s*=\s*\{(.*?)\};", text, re.S)
    if not m:
        raise SystemExit("%s: no pubkey[PUBKEYS][PUBKEY_LENGTH] table" % path)
    body = re.sub(r"/\*.*?\*/", "", m.group(1), flags=re.S)
    keys = [bytes(int(x, 16) for x in re.findall(r"0x([0-9a-fA-F]{2})", k))
            for k in re.findall(r"\{([^{}]*)\}", body)]
    return keys


def keepkey(img, header_addr, pubkeys=None):
    """KeepKey firmware: a 256-byte metadata header (tools/firmware/header.s, app_meta_td in
    include/keepkey/board/memory.h), then the code from FLASH_APP_START (header + 0x100).

      0x00 magic KPKY, 0x04 codelen (the linker's _codelen, the code after the header),
      0x08..0x0A the indices (1..5) of the three signing keys, 0x0B sig_flag, 0x0C meta_flags,
      0x10 48 reserved bytes, 0x40 sig1, 0x80 sig2, 0xC0 sig3 (64 bytes each, r||s).

    What is signed (lib/board/signatures.c, signatures_ok(), which the bootloader runs):
    sha256 of the codelen bytes from FLASH_APP_START, each signature checked with
    ecdsa_verify_digest against pubkey[index - 1] (include/keepkey/board/pubkeys.h). The
    header itself is not signed. The local build leaves the indices and signatures zero."""
    if img[:4] != b"KPKY":
        raise SystemExit("not a KeepKey firmware image (no KPKY magic)")
    hdrlen = 0x100
    codelen = u32(img, 4)
    if len(img) != hdrlen + codelen:
        raise SystemExit("codelen %d, but the file holds %d bytes after the header" % (codelen, len(img) - hdrlen))
    code = img[hdrlen:]
    sigindex = list(img[8:11])
    sigs = [img[0x40 + 64 * i:0x80 + 64 * i] for i in range(3)]
    unsigned = bytearray(img)
    unsigned[8:11] = bytes(3)
    unsigned[0x40:0x100] = bytes(0xC0)
    digest = hashlib.sha256(code).digest()
    info = {
        "format": "keepkey",
        "header_len": hdrlen,
        "code_len": codelen,
        "sigindex": sigindex,
        "sig_flag": img[0x0B],
        "meta_flags": u32(img, 0x0C),
        "reserved_nonzero": [o for o in range(0x10, 0x40) if img[o]],
        "signed": any(img[0x40:0x100]),
        "header_addr": header_addr,
        "code_addr": header_addr + hdrlen,
        "reset_handler": u32(code, 4),
        "code_digest": digest.hex(),
        "sigindex_ok": all(1 <= i <= 5 for i in sigindex) and len(set(sigindex)) == 3,
    }
    checks = []
    if pubkeys is not None:
        keys = keepkey_pubkeys(pubkeys)
        info["pubkeys"] = [k.hex() for k in keys]
        for n, (i, sig) in enumerate(zip(sigindex, sigs), 1):
            ok = False
            if 1 <= i <= len(keys):
                try:
                    ok = ecdsa_verify_digest(secp_pubkey(keys[i - 1]), sig, digest)
                except ValueError:
                    ok = False
            checks.append({"signature": n, "key_index": i, "ok": ok})
        info["signatures"] = checks
        info["signatures_ok"] = info["sigindex_ok"] and len(checks) == 3 and all(c["ok"] for c in checks)
    return info, bytes(unsigned), code


# NIST P-256, for the BitBox02 signatures (the SAMD51 PUKCC verifies them in the bootloader).
P256_P = 2**256 - 2**224 + 2**192 + 2**96 - 1
P256_A = P256_P - 3
P256_B = 0x5AC635D8AA3A93E7B3EBBD55769886BC651D06B0CC53B0F63BCE3C3E27D2604B
P256_N = 0xFFFFFFFF00000000FFFFFFFFFFFFFFFFBCE6FAADA7179E84F3B9CAC2FC632551
P256_G = (0x6B17D1F2E12C4247F8BCE6E563A440F277037D812DEB33A0F4A13945D898C296,
          0x4FE342E2FE1A7F9B8EE7EB4A7C0F9E162BCE33576B315ECECBB6406837BF51F5)


def p256_add(a, b):
    if a is None:
        return b
    if b is None:
        return a
    if a[0] == b[0]:
        if (a[1] + b[1]) % P256_P == 0:
            return None
        lam = (3 * a[0] * a[0] + P256_A) * pow(2 * a[1], -1, P256_P) % P256_P
    else:
        lam = (b[1] - a[1]) * pow(b[0] - a[0], -1, P256_P) % P256_P
    x = (lam * lam - a[0] - b[0]) % P256_P
    return x, (lam * (a[0] - x) - a[1]) % P256_P


def p256_mul(k, pt):
    r = None
    while k:
        if k & 1:
            r = p256_add(r, pt)
        pt = p256_add(pt, pt)
        k >>= 1
    return r


def p256_verify(pub, sig, msg):
    """ECDSA over P-256 of sha256(msg), public key x||y and signature r||s (64 bytes each),
    as the BitBox02 bootloader's pukcc_ecdsa_verify (it hashes its input once)."""
    x, y = int.from_bytes(pub[:32], "big"), int.from_bytes(pub[32:64], "big")
    if (y * y - x ** 3 - P256_A * x - P256_B) % P256_P:
        return False
    r, s = int.from_bytes(sig[:32], "big"), int.from_bytes(sig[32:64], "big")
    if not (0 < r < P256_N and 0 < s < P256_N):
        return False
    z = int.from_bytes(hashlib.sha256(msg).digest(), "big") % P256_N
    w = pow(s, -1, P256_N)
    pt = p256_add(p256_mul(z * w % P256_N, P256_G), p256_mul(r * w % P256_N, (x, y)))
    return pt is not None and pt[0] % P256_N == r


def bitbox02_root_pubkeys(path):
    """The root keys from src/bootloader/bootloader.c (`_root_pubkeys[...][BOOT_PUBKEY_LEN]`)."""
    import re
    with open(path) as f:
        text = f.read()
    m = re.search(r"_root_pubkeys\s*\[[^]]*\]\s*\[[^]]*\]\s*=\s*\{(.*?)\};", text, re.S)
    if not m:
        raise SystemExit("%s: no _root_pubkeys table" % path)
    body = re.sub(r"//[^\n]*", "", m.group(1))
    return [bytes(int(x, 16) for x in re.findall(r"0x([0-9a-fA-F]{2})", k))
            for k in re.findall(r"\{([^{}]*)\}", body)]


# releases/describe_signed_firmware.py: edition magic -> (product id, name).
BITBOX02_MAGIC = {
    0x653F362B: (1, "bitbox02-multi"),
    0x11233B0B: (2, "bitbox02-btconly"),
    0x5B648CEB: (3, "bitbox02nova-multi"),
    0x48714774: (4, "bitbox02nova-btconly"),
}
BITBOX02_APP_LEN = 884736  # FLASH_APP_LEN (src/flags.h): what the bootloader hashes, 0xff-padded


def bitbox02(img, code_addr, root_keys=None):
    """BitBox02 signed firmware (releases/describe_signed_firmware.py, src/bootloader/):

      0     4    edition magic, big-endian (BITBOX02_MAGIC)
      4     388  signing keys: version (u32 LE), 3 keys (P-256 x||y), 3 root signatures
      392   196  firmware: monotonic version (u32 LE), 3 signatures (r||s)
      588   ...  the firmware binary exactly as the build writes it, loaded at FLASH_APP_START

    Signing keys: sha256(sha256(product_id_le16 | version | keys)) signed by 2 of the 3 root
    keys (bootloader.c _pubkeys_verified). Firmware: the hash shown at startup, from monotonic
    version 57 sha256(0x01 | product_id_le16 | version | firmware padded with 0xff to
    FLASH_APP_LEN), hashed once more and signed by 2 of the 3 signing keys. An empty (all
    zero) signature is skipped, as the bootloader does. Nothing is zeroed: the code is the
    build output."""
    if len(img) < 588:
        raise SystemExit("file too small for a BitBox02 signed firmware")
    magic = struct.unpack(">I", img[:4])[0]
    if magic not in BITBOX02_MAGIC:
        raise SystemExit("unknown BitBox02 edition magic %08x" % magic)
    product_id, product = BITBOX02_MAGIC[magic]
    keys_data = img[4:392]
    keys_version = keys_data[:4]
    keys = [keys_data[4 + 64 * i:68 + 64 * i] for i in range(3)]
    root_sigs = [keys_data[196 + 64 * i:260 + 64 * i] for i in range(3)]
    fw_data = img[392:588]
    version = fw_data[:4]
    monotonic = u32(version, 0)
    fw_sigs = [fw_data[4 + 64 * i:68 + 64 * i] for i in range(3)]
    code = img[588:]
    if len(code) > BITBOX02_APP_LEN:
        raise SystemExit("firmware of %d bytes exceeds FLASH_APP_LEN" % len(code))
    padded = code + b"\xff" * (BITBOX02_APP_LEN - len(code))
    pid = struct.pack("<H", product_id)
    if monotonic >= 57:
        shown = hashlib.sha256(b"\x01" + pid + version + padded).digest()
    elif monotonic >= 51:
        shown = hashlib.sha256(pid + version + padded).digest()
    else:
        shown = hashlib.sha256(hashlib.sha256(version + padded).digest()).digest()
    info = {
        "format": "bitbox02",
        "magic": "%08x" % magic,
        "product": product,
        "product_id": product_id,
        "header_len": 588,
        "signing_keys_version": u32(keys_version, 0),
        "signing_keys": [k.hex() for k in keys],
        "monotonic_version": monotonic,
        "code_addr": code_addr,
        "code_len": len(code),
        "initial_sp": u32(code, 0),
        "reset_handler": u32(code, 4),
        "firmware_hash_shown": shown.hex(),
    }
    if root_keys is not None:
        roots = bitbox02_root_pubkeys(root_keys)
        info["root_keys"] = [k.hex() for k in roots]
        kmsg = hashlib.sha256(pid + keys_version + b"".join(keys)).digest()
        rc = []
        for i, (k, s) in enumerate(zip(roots, root_sigs)):
            rc.append({"root_key": i, "empty": s == bytes(64), "ok": s != bytes(64) and p256_verify(k, s, kmsg)})
        fc = []
        for i, (k, s) in enumerate(zip(keys, fw_sigs)):
            fc.append({"signing_key": i, "empty": s == bytes(64), "ok": s != bytes(64) and p256_verify(k, s, shown)})
        info["root_signatures"] = rc
        info["firmware_signatures"] = fc
        # As the bootloader: every non-empty signature must verify, and at least M=2 do.
        info["signatures_ok"] = (all(c["ok"] or c["empty"] for c in rc + fc)
                                 and sum(c["ok"] for c in rc) >= 2 and sum(c["ok"] for c in fc) >= 2)
    return info, bytes(code), code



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
    write_cleared = []
    for si, sh in enumerate(shdrs):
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
        # A section that runs where the image stores it (VMA = LMA) is in flash: whatever
        # flags the link gave it (Trezor core's application links its flash, with the kernel
        # in it, as one writable section), stores can't change it. Marked writable, cverif
        # reads its contents (literal pools, constants) as unknown memory.
        if sh_flags & 1 and sh_addr == lma:  # SHF_WRITE
            struct.pack_into("<I", elf, e_shoff + si * e_shentsize + 8, sh_flags & ~1)
            write_cleared.append(name(sh_name))
    for i in range(e_phnum):
        o = e_phoff + i * e_phentsize
        p_type, p_offset, p_vaddr, p_paddr, p_filesz, p_memsz, p_flags = struct.unpack_from("<IIIIIII", elf, o)
        if p_type == 1 and p_filesz and p_vaddr == p_paddr and p_flags & 2 and \
                offset_of(p_paddr, p_filesz) is not None:  # PT_LOAD executed in place: PF_W off
            struct.pack_into("<I", elf, o + 24, p_flags & ~2)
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
    return bytes(elf), {"sections": sections, "uncovered": gaps, "outside": outside,
                        "write_cleared": write_cleared}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("format", choices=["trezor-legacy", "trezor-core", "trezor-boot", "onekey-legacy",
                                       "onekey-core", "keepkey", "bitbox02", "trezor-secmon", "transplant"])
    ap.add_argument("image")
    ap.add_argument("code", nargs="?")
    ap.add_argument("--out", required=True)
    ap.add_argument("--header-addr", type=lambda s: int(s, 16))
    ap.add_argument("--code-addr", type=lambda s: int(s, 16))
    ap.add_argument("--vendor-header-len", type=int)
    ap.add_argument("--chunk-size", type=int, help="code hash chunk size (trezor-core, trezor-boot)")
    ap.add_argument("--hash", choices=sorted(HASHES), help="code hash function (trezor-core, trezor-boot)")
    ap.add_argument("--p1-len", type=lambda s: int(s, 16), help="onekey-core: length of the first piece (hex)")
    ap.add_argument("--p2-addr", type=lambda s: int(s, 16), help="onekey-core: load address of the rest (hex)")
    ap.add_argument("--pubkeys", help="keepkey: include/keepkey/board/pubkeys.h, to check the signatures")
    ap.add_argument("--root-keys", help="bitbox02: src/bootloader/bootloader.c, to check the signatures")
    ap.add_argument("--committed", help="trezor-secmon: the signed secmon.bin committed in the tree")
    ap.add_argument("--rebuilt", help="trezor-secmon: the secmon.bin built from the tree")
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
    if a.format == "trezor-secmon":
        info = trezor_secmon(img, a.vendor_header_len, a.header_addr, a.committed, a.rebuilt)
        os.makedirs(a.out, exist_ok=True)
        with open(os.path.join(a.out, "secmon.json"), "w") as f:
            json.dump(info, f, indent=1)
        if not (info["code_hash_ok"] and info["same_as_committed"]):
            sys.exit(1)
        return
    if a.format == "trezor-legacy":
        info, unsigned, code = trezor_legacy(img, a.header_addr)
    elif a.format == "onekey-legacy":
        info, unsigned, code = onekey_legacy(img, a.header_addr)
    elif a.format == "onekey-core":
        os.makedirs(a.out, exist_ok=True)
        info, unsigned, code, unhashed = onekey_core(img, a.header_addr, a.p1_len, a.p2_addr)
        with open(os.path.join(a.out, "unhashed.bin"), "wb") as f:
            f.write(unhashed)
        info["unhashed_sha256"] = hashlib.sha256(unhashed).hexdigest()
        for p in info["pieces"][1:]:
            with open(os.path.join(a.out, p["file"]), "wb") as f:
                f.write(img[p["offset"]:p["offset"] + p["size"]])
    elif a.format == "keepkey":
        info, unsigned, code = keepkey(img, a.header_addr, a.pubkeys)
        if a.pubkeys:
            with open(a.pubkeys, "rb") as f:
                info["pubkeys_file_sha256"] = hashlib.sha256(f.read()).hexdigest()
    elif a.format == "bitbox02":
        info, unsigned, code = bitbox02(img, a.code_addr, a.root_keys)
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
    if info.get("signatures_ok") is False:
        print("fwimage: the header's signatures do not verify: %s" % info["signatures"], file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
