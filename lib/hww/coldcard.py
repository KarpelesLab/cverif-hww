"""Coldcard (Coinkite) release files: the signed hash list, DfuSe files, the firmware header.

    coldcard.py signed-list SIGNATURES --out FILE.tsv
    coldcard.py dfu FILE --out DIR
    coldcard.py firmware IMAGE --out DIR --addr HEX [--pubkeys DIR] [--hw-compat N]
    coldcard.py same A B

signed-list: the sha256 lines of releases/signatures.txt (a PGP clear-signed message; the
  signature is checked with gpg before this runs) as `sha256 TAB name` lines, in the file's
  order (newest first).
dfu: the elements of a DfuSe file (cli/signit.py split, external/micropython/tools/dfu.py),
  each as DIR/<address>.bin, and DIR/dfu.json; checks the prefix and target sizes and the
  suffix CRC.
firmware: the signed main-firmware element (stm32/sigheader.h, cli/signit.py sign): the
  vectors, the 128-byte header at 0x3F80, the body from 0x4000. Checks the magic, the length,
  the sha256d the signature covers and, with --pubkeys, the secp256k1 signature against
  stm32/keys/<pubkey_num>.pubkey.pem. Writes image.json, code.bin (the element: what is
  written to flash at --addr) and unsigned.bin: the element with the fields a local build
  can't reproduce zeroed (timestamp: signit takes the time of signing; pubkey_num and
  signature: a local build signs with the public test key 0).
same: exit 0 when two firmware elements are equal with those fields zeroed.

Only the Python standard library is used, and the files are read as data.
"""

import argparse
import base64
import hashlib
import json
import os
import re
import struct
import sys
import zlib

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fwimage import ecdsa_verify_digest, secp_pubkey  # noqa: E402

HDR_OFF = 0x3F80       # FW_HEADER_OFFSET = 0x4000 - FW_HEADER_SIZE
HDR_LEN = 128
HDR_FMT = "<I8s8sIIII8s20s64s"
HDR_FIELDS = ("magic", "timestamp", "version", "pubkey_num", "firmware_length", "install_flags",
              "hw_compat", "best_ts", "future", "signature")
MAGIC = 0xCC001234
# The header fields a local build does not reproduce, as (offset, length) in the element.
UNREPRODUCIBLE = ((HDR_OFF + 4, 8), (HDR_OFF + 20, 4), (HDR_OFF + 64, 64))
HW = {0x01: "mk1", 0x02: "mk2", 0x04: "mk3", 0x08: "mk4", 0x10: "q1", 0x20: "mk5"}


def signed_list(path):
    text = open(path, encoding="utf-8").read()
    m = re.search(r"-----BEGIN PGP SIGNED MESSAGE-----\n(?:[^\n]+\n)*\n(.*?)\n-----BEGIN PGP SIGNATURE-----",
                  text, re.S)
    if not m:
        raise SystemExit("%s: not a PGP clear-signed message" % path)
    out = []
    for line in m.group(1).splitlines():
        line = line[2:] if line.startswith("- ") else line   # dash-escaping
        h = re.match(r"^([0-9a-f]{64})  (\S+)$", line)
        if h:
            out.append((h.group(1), h.group(2)))
    return out


def dfu(data):
    if data[:5] != b"DfuSe":
        raise SystemExit("not a DfuSe file")
    ver, size, ntargets = struct.unpack_from("<BIB", data, 5)
    if size != len(data) - 16:
        raise SystemExit("DfuSe prefix gives %d bytes, the file holds %d before the suffix" % (size, len(data) - 16))
    crc = 0xFFFFFFFF & -zlib.crc32(data[:-4]) - 1
    suffix = struct.unpack_from("<4H3sBI", data, len(data) - 16)
    if suffix[4] != b"UFD" or suffix[5] != 16:
        raise SystemExit("bad DFU suffix")
    if suffix[6] != crc:
        raise SystemExit("DFU suffix CRC %08x, computed %08x" % (suffix[6], crc))
    off = 11
    elements = []
    for _ in range(ntargets):
        sig, alt, named, name, tsize, nel = struct.unpack_from("<6sBI255sII", data, off)
        if sig != b"Target":
            raise SystemExit("bad DfuSe target signature at %d" % off)
        off += 274
        tend = off + tsize
        for _ in range(nel):
            addr, n = struct.unpack_from("<II", data, off)
            off += 8
            elements.append({"addr": addr, "size": n, "data": data[off:off + n]})
            off += n
        if off != tend:
            raise SystemExit("DfuSe target size %d does not match its elements" % tsize)
    if off != len(data) - 16:
        raise SystemExit("%d bytes after the last target" % (len(data) - 16 - off))
    info = {"dfuse_version": ver, "targets": ntargets, "crc_ok": True,
            "usb": "%04x:%04x" % (suffix[2], suffix[1]),
            "elements": [{"addr": e["addr"], "size": e["size"],
                          "sha256": hashlib.sha256(e["data"]).hexdigest()} for e in elements]}
    return info, elements


def pem_pubkey(path):
    """The secp256k1 point of a SubjectPublicKeyInfo PEM (stm32/keys/NN.pubkey.pem)."""
    b64 = "".join(l for l in open(path).read().splitlines() if l and not l.startswith("-----"))
    der = base64.b64decode(b64)
    # id-ecPublicKey with secp256k1 (1.3.132.0.10), then the BIT STRING of an uncompressed point.
    if b"\x06\x05\x2b\x81\x04\x00\x0a" not in der or der[-65] != 4:
        raise SystemExit("%s: not a secp256k1 public key" % path)
    return der[-65:]


def zeroed(img):
    b = bytearray(img)
    for o, n in UNREPRODUCIBLE:
        b[o:o + n] = bytes(n)
    return bytes(b)


def firmware(img, addr, pubkeys=None, hw_compat=None):
    if len(img) < HDR_OFF + HDR_LEN:
        raise SystemExit("too short for a Coldcard firmware image")
    h = dict(zip(HDR_FIELDS, struct.unpack_from(HDR_FMT, img, HDR_OFF)))
    errors = []
    if h["magic"] != MAGIC:
        errors.append("magic %08x, expected %08x" % (h["magic"], MAGIC))
    if h["firmware_length"] != len(img):
        errors.append("firmware_length %d, the element holds %d bytes" % (h["firmware_length"], len(img)))
    if hw_compat is not None and h["hw_compat"] != hw_compat:
        errors.append("hw_compat %#x, expected %#x" % (h["hw_compat"], hw_compat))
    # cli/signit.py: sha256(sha256(vectors + header without the signature + body))
    digest = hashlib.sha256(hashlib.sha256(img[:HDR_OFF + HDR_LEN - 64] + img[HDR_OFF + HDR_LEN:]).digest()).digest()
    ts = h["timestamp"].hex()
    info = {
        "format": "coldcard",
        "header_addr": addr + HDR_OFF,
        "header_offset": HDR_OFF,
        "code_addr": addr,
        "code_len": len(img),
        "version": h["version"].rstrip(b"\0").decode("ascii", "replace"),
        "timestamp": "20%s-%s-%sT%s:%s:%s" % (ts[0:2], ts[2:4], ts[4:6], ts[6:8], ts[8:10], ts[10:12]),
        "timestamp_bcd": ts,
        "pubkey_num": h["pubkey_num"],
        "firmware_length": h["firmware_length"],
        "install_flags": h["install_flags"],
        "hw_compat": h["hw_compat"],
        "hw_compat_names": [n for bit, n in sorted(HW.items()) if h["hw_compat"] & bit],
        "best_ts": h["best_ts"].hex(),
        "future_nonzero": any(h["future"]),
        "signed": any(h["signature"]),
        "signed_digest": digest.hex(),
        "image_sha256": hashlib.sha256(img).hexdigest(),
        "initial_sp": struct.unpack_from("<I", img, 0)[0],
        "reset_handler": struct.unpack_from("<I", img, 4)[0],
        "unreproducible_fields": ["timestamp", "pubkey_num", "signature"],
    }
    if pubkeys is not None:
        pem = os.path.join(pubkeys, "%02d.pubkey.pem" % h["pubkey_num"])
        ok = False
        if os.path.exists(pem):
            pub = pem_pubkey(pem)
            info["pubkey"] = pub.hex()
            try:
                ok = ecdsa_verify_digest(secp_pubkey(pub), h["signature"], digest)
            except ValueError:
                ok = False
        info["signature_ok"] = ok
        if not ok:
            errors.append("the signature does not verify against key %d (%s)" % (h["pubkey_num"], pem))
    info["errors"] = errors
    unsigned = zeroed(img)
    info["unsigned_sha256"] = hashlib.sha256(unsigned).hexdigest()
    info["code_sha256"] = hashlib.sha256(img).hexdigest()
    return info, unsigned


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    p = sub.add_parser("signed-list")
    p.add_argument("signatures")
    p.add_argument("--out", required=True)
    p = sub.add_parser("dfu")
    p.add_argument("file")
    p.add_argument("--out", required=True)
    p = sub.add_parser("firmware")
    p.add_argument("image")
    p.add_argument("--out", required=True)
    p.add_argument("--addr", required=True)
    p.add_argument("--pubkeys")
    p.add_argument("--hw-compat", type=lambda x: int(x, 0))
    p = sub.add_parser("same")
    p.add_argument("a")
    p.add_argument("b")
    a = ap.parse_args()
    if a.cmd == "signed-list":
        with open(a.out, "w") as f:
            for h, n in signed_list(a.signatures):
                f.write("%s\t%s\n" % (h, n))
    elif a.cmd == "dfu":
        info, elements = dfu(open(a.file, "rb").read())
        os.makedirs(a.out, exist_ok=True)
        for e in elements:
            with open(os.path.join(a.out, "%08x.bin" % e["addr"]), "wb") as f:
                f.write(e["data"])
        with open(os.path.join(a.out, "dfu.json"), "w") as f:
            json.dump(info, f, indent=1)
    elif a.cmd == "firmware":
        img = open(a.image, "rb").read()
        info, unsigned = firmware(img, int(a.addr, 16), a.pubkeys, a.hw_compat)
        os.makedirs(a.out, exist_ok=True)
        with open(os.path.join(a.out, "unsigned.bin"), "wb") as f:
            f.write(unsigned)
        with open(os.path.join(a.out, "code.bin"), "wb") as f:
            f.write(img)
        with open(os.path.join(a.out, "image.json"), "w") as f:
            json.dump(info, f, indent=1)
        if info["errors"]:
            raise SystemExit("\n".join(info["errors"]))
    elif a.cmd == "same":
        x, y = open(a.a, "rb").read(), open(a.b, "rb").read()
        sys.exit(0 if len(x) == len(y) and zeroed(x) == zeroed(y) else 1)


if __name__ == "__main__":
    main()
