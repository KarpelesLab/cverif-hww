"""What a published image is made of, from the link map(s) of its rebuild.

    linkmap.py --run RUN

Reads, for each part of the run (RUN/extract/image.json "parts", or the single bundle):
  RUN/build/<bundle>/link.map, compile_commands.json   which input gave which bytes
  RUN/extract/<elf>.json                                 the ELF's sections in the image
and writes RUN/extract/composition.json, with a table on stdout: the bytes of the image by
origin (C, assembly, Rust, toolchain libraries, embedded binaries, linker fill) and kind
(code, read-only data, initialised data, header). cverif verifies C and assembly code only;
this says how much of the image that is.

Only input sections inside the sections the image holds are counted (at their load
address). Parts are listed with the firmware last: bytes of a later part that lie in an
earlier part's sections (the kernel, embedded as a binary in the firmware) are counted
once, as the earlier part's. A part linked at another alias of the same flash (the T3W1
secmon, at the secure alias) has its "code_addr" in image.json; its addresses are moved by
the difference with the firmware part's before they are compared.

Only the Python standard library is used.
"""

import argparse
import hashlib
import json
import os
import re
import struct
import sys
import zlib

TOOLCHAIN_LIBS = re.compile(r"(^|/)(libgcc|libc|libc_nano|libm|libnosys|libg|libg_nano|libstdc\+\+)\.a$")


def contributions(text):
    """(output section, input section, address, size, input file) for every input section
    line of the memory map part of a GNU ld map, *fill* included. The map gives the size of
    an input section before merging (strings, -fmerge-constants), so they overlap: a byte
    is attributed to the first input section (by address) that covers it."""
    out = []
    on = False
    osect = None
    pending = None
    for line in text.splitlines():
        if not on:
            on = line.startswith("Linker script and memory map")
            continue
        m = re.match(r"^(\.\S+|/DISCARD/)(?:\s+0x([0-9a-fA-F]+)\s+0x([0-9a-fA-F]+).*)?$", line)
        if m:
            osect = m.group(1)
            pending = None
            continue
        m = re.match(r"^ (\S+)\s+0x([0-9a-fA-F]+)\s+0x([0-9a-fA-F]+)(?:\s+(\S.*?))?\s*$", line)
        if m is None and pending is not None:
            m2 = re.match(r"^\s+0x([0-9a-fA-F]+)\s+0x([0-9a-fA-F]+)\s+(\S.*)$", line)
            if m2:
                m = (pending,) + m2.groups()
        pending = None
        if m is None:
            m1 = re.match(r"^ (\.\S+|COMMON)$", line)
            if m1:
                pending = m1.group(1)
            continue
        isect, addr, size, path = m if isinstance(m, tuple) else m.groups()
        size = int(size, 16)
        if not size or osect is None:
            continue
        out.append((osect, isect, int(addr, 16), size, (path or "").strip()))
    clipped = []
    done = {}  # output section -> address up to which bytes are attributed
    for osect, isect, addr, size, path in sorted(out, key=lambda c: (c[0], c[2], -c[3])):
        start = max(addr, done.get(osect, 0))
        if start < addr + size:
            clipped.append((osect, isect, start, addr + size - start, path))
            done[osect] = addr + size
    return clipped


def origin_of(isect, path, sources, cwd="/"):
    if isect == "*fill*":
        return "linker fill"
    if path == "linker stubs":
        return "linker veneers"
    obj = path
    am = re.match(r"^(.+(?:\.(?:a|rlib)|/lib[^/()]+))\((.+)\)$", path)
    if am:
        arc, member = am.groups()
        if arc.endswith(".rlib") or ".rcgu.o" in member:
            if "compiler_builtins" in os.path.basename(arc):
                return "Rust compiler_builtins (toolchain)"
            return "Rust"
        if TOOLCHAIN_LIBS.search(arc):
            return "toolchain libraries (newlib, libgcc)"
        d = os.path.dirname(os.path.normpath(os.path.join(cwd, arc))) + "/"
        cands = [s for o, s in sources.items() if os.path.basename(o) == member and o.startswith(d)]
        if not cands:
            # CMake: archives in <build>/lib, their objects in each target's CMakeFiles/
            cands = [s for o, s in sources.items() if os.path.basename(o) == member]
        # several objects of one name (base58.o of two directories): their kind is enough
        src = cands[0] if cands and len({os.path.splitext(c)[1] for c in cands}) == 1 else None
    else:
        if ".rcgu.o" in obj:
            return "Rust"
        # a map names inputs as the link command did: relative to the link's directory
        src = sources.get(os.path.normpath(os.path.join(cwd, obj)))
        if src is None:
            # an object a partial link (gcc -r) made: its inputs (export_bundle's link.json)
            src = next((sources[i] for i in PARTIALS.get(os.path.normpath(os.path.join(cwd, obj)), [])
                        if i in sources), None)
    if src is None:
        if re.search(r"\.(ltrans\d*\.ltrans|debug\.temp)\.o$", obj):
            # GCC's link-time optimisation output (-flto): C units optimised together, whose
            # functions the map gives no unit (the bundle has the units, link.json "lto")
            return "C, link-time optimised (-flto)"
        if not isect.startswith((".text", ".rodata", ".data")):
            return "embedded binary %s" % isect
        return "no source (%s)" % os.path.basename(obj)
    if src.endswith((".s", ".S")):
        return "assembly"
    if os.path.basename(src).startswith(("frozen_mpy", "frozen_content")):
        return "MicroPython frozen bytecode (generated C)"
    return "C"


# Output of a partial link (gcc -r) -> its input objects, from the bundle's link.json.
PARTIALS = {}


def kind_of(osect, isect):
    if isect == "*fill*":
        return "fill"
    s = osect if isect == "COMMON" else isect
    if s.startswith((".text", ".vector_table")):
        return "code"
    if s.startswith(".rodata"):
        return "read-only data"
    if s.startswith(".data"):
        return "initialised data"
    if s.startswith((".vendorheader", ".header", ".coreapp_header")):
        return "header"
    return "other"


EMBEDDED = []  # binaries embedded in the image (published bytes), see identify()


def elf_bytes(path, addr, size):
    """SIZE bytes at virtual address ADDR of the ELF32 file PATH (a PROGBITS section)."""
    with open(path, "rb") as f:
        b = f.read()
    shoff, = struct.unpack_from("<I", b, 0x20)
    shentsize, shnum = struct.unpack_from("<HH", b, 0x2E)
    for i in range(shnum):
        _, sh_type, _, sh_addr, sh_offset, sh_size = struct.unpack_from("<IIIIII", b, shoff + i * shentsize)
        if sh_type == 1 and sh_addr <= addr and addr + size <= sh_addr + sh_size:
            return b[sh_offset + addr - sh_addr:sh_offset + addr - sh_addr + size]
    return None


def identify(data):
    """What an embedded binary is: its sha256, and if it is a raw-deflate stream (xbuild's
    embed_compressed_binary), the same of its content; with the Trezor header it starts
    with (magic, version), when it has one."""
    out = {"size": len(data), "sha256": hashlib.sha256(data).hexdigest()}
    try:
        d = zlib.decompress(data, -15)
        out["deflated"] = {"size": len(d), "sha256": hashlib.sha256(d).hexdigest()}
        data = d
        where = out["deflated"]
    except zlib.error:
        where = out
    if data[:3] == b"TRZ":
        where["magic"] = data[:4].decode("ascii", "replace")
        if data[:4] in (b"TRZB", b"TRZF"):
            where["version"] = "%d.%d.%d" % tuple(data[0x10:0x13])
    return out


def part_composition(run, part, claimed, shift=0):
    bundle = os.path.join(run, "build", part.get("bundle", "bundle"))
    with open(os.path.join(bundle, "link.map")) as f:
        contribs = contributions(f.read())
    # map paths relative to the link's directory (a replayed gcc link) made absolute
    with open(os.path.join(bundle, "link.json")) as f:
        lj = json.load(f)
    ldir = lj.get("directory") or "/"
    PARTIALS.clear()
    PARTIALS.update(lj.get("partial_links") or {})
    contribs = [(o, i, a, n, os.path.normpath(os.path.join(ldir, p)) if p and not p.startswith("linker") else p)
                for o, i, a, n, p in contribs]
    with open(os.path.join(bundle, "compile_commands.json")) as f:
        sources = {os.path.normpath(e["output"]): e["file"] for e in json.load(f)}
    try:
        with open(os.path.join(bundle, "link.json")) as f:
            cwd = json.load(f).get("directory") or "/"
    except FileNotFoundError:
        cwd = "/"
    with open(os.path.join(run, "extract", part["elf"] + ".json")) as f:
        sections = json.load(f)["sections"]
    # address -> load address, per section of the image
    secs = [(s["name"], s["addr"], s["load_addr"], s["size"]) for s in sections]
    rows = {}
    embedded = EMBEDDED
    ranges = [(s[2] - shift, s[2] + s[3] - shift) for s in secs]
    merged = []
    for a, b in sorted(claimed):
        if merged and a <= merged[-1][1]:
            merged[-1][1] = max(merged[-1][1], b)
        else:
            merged.append([a, b])
    for osect, isect, addr, size, path in contribs:
        sec = [s for s in secs if s[0] == osect and s[1] <= addr < s[1] + s[3]]
        if not sec:
            continue  # not in the image (.bss, RAM-only, discarded)
        size = min(size, sec[0][1] + sec[0][3] - addr)  # merged strings listed past the end
        lma = sec[0][2] + addr - sec[0][1] - shift  # in the firmware part's addressing
        # Bytes an earlier part already counted are left out (the kernel or the secmon,
        # embedded as a binary in the firmware); the earlier part's sections may leave gaps
        # (NOBITS, padding) in what the later part sees as one input section.
        size -= sum(max(0, min(lma + size, e) - max(lma, s)) for s, e in merged)
        if size <= 0:
            continue
        key = (origin_of(isect, path, sources, cwd), kind_of(osect, isect))
        rows[key] = rows.get(key, 0) + size
        if key[0].startswith("embedded binary"):
            data = elf_bytes(os.path.join(run, "extract", part["elf"]), addr, size)
            if data is not None:
                embedded.append(dict(identify(data), section=isect, addr=lma, part=part.get("name")))
    return rows, ranges


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--run", required=True)
    a = ap.parse_args()
    with open(os.path.join(a.run, "extract", "image.json")) as f:
        img = json.load(f)
    parts = img.get("parts") or [{"name": None, "elf": img["elf"], "bundle": "bundle"}]
    claimed = []
    table = {}
    per_part = {}
    # A part linked at another alias of the same flash (T3W1's secmon, at the secure alias)
    # gives its code_addr; its addresses are moved to the firmware part's before comparing.
    base = parts[-1].get("code_addr")
    for p in parts:
        shift = p["code_addr"] - base if base is not None and p.get("code_addr") is not None else 0
        rows, ranges = part_composition(a.run, p, claimed, shift)
        claimed += ranges
        per_part[p.get("name") or "firmware"] = sum(rows.values())
        for (o, k), n in rows.items():
            table.setdefault(o, {}).setdefault(k, 0)
            table[o][k] += n
    total = sum(sum(v.values()) for v in table.values())
    out = {"total_bytes": total, "image_code_len": img.get("code_len"), "per_part": per_part, "embedded": EMBEDDED,
           "by_origin": {o: dict(sorted(v.items())) for o, v in sorted(table.items())}}
    with open(os.path.join(a.run, "extract", "composition.json"), "w") as f:
        json.dump(out, f, indent=1)
    kinds = sorted({k for v in table.values() for k in v})
    w = max(len(o) for o in table) if table else 10
    print("%-*s %s %10s %6s" % (w, "origin", " ".join("%16s" % k[:16] for k in kinds), "total", "%"))
    for o, v in sorted(table.items(), key=lambda x: -sum(x[1].values())):
        t = sum(v.values())
        print("%-*s %s %10d %5.1f%%" % (w, o, " ".join("%16d" % v.get(k, 0) for k in kinds), t,
                                       100.0 * t / total if total else 0))
    print("%-*s %s %10d" % (w, "total", " " * (17 * len(kinds) - 1), total))
    if img.get("code_len"):
        print("(the image header's code length: %d; the sections also hold the headers)" % img["code_len"],
              file=sys.stderr)


if __name__ == "__main__":
    main()
