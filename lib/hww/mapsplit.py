"""Where the bytes of a firmware come from, by the link map: which object (and so which
language and which source) each byte of the loaded sections was linked from, and how many
of them the proofs cover.

    mapsplit.py --run RUN [--section NAME]... [--label PATTERN=LABEL]... [--out FILE]

Reads RUN/build/bundle/{link.map,link.json,compile_commands.json} and, when present,
RUN/verify/merged.json (the proved address ranges). Every input section placed in a
loaded output section is attributed to an origin:

  source:<lang>    an object compiled from a translation unit of the bundle (c, asm)
  nosource:<name>  an input without source in the bundle: an archive (its base name)
                   or an object file. --label gives such inputs a readable name
                   (e.g. 'libtrezor_lib.a=rust', 'libgcc.a=toolchain'); PATTERN is matched
                   against the archive's or object's base name, fnmatch-style
  linker           fill, linker stubs, and bytes the linker script assigns itself

and counted by kind of input section (text, rodata, data, other). By default every
output section of the map that has a load address in flash (the ones the image holds)
is counted; --section limits that.

Writes JSON (to --out, or RUN/verify/split.json) and prints a table.
"""

import argparse
import bisect
import fnmatch
import json
import os
import re
import sys


def load(path, default=None):
    try:
        with open(path) as f:
            return json.load(f)
    except FileNotFoundError:
        return default


OUT_RE = re.compile(r"^(\.\S+|\S+)\s+0x([0-9a-f]+)\s+0x([0-9a-f]+)(?:\s+load address 0x([0-9a-f]+))?\s*$")
OUT_NAME_RE = re.compile(r"^(\.\S+)\s*$")
OUT_CONT_RE = re.compile(r"^\s+0x([0-9a-f]+)\s+0x([0-9a-f]+)(?:\s+load address 0x([0-9a-f]+))?\s*$")
IN_RE = re.compile(r"^ (\S+)\s+0x([0-9a-f]+)\s+0x([0-9a-f]+)\s+(.+?)\s*$")
IN_NAME_RE = re.compile(r"^ (\S+)\s*$")
IN_CONT_RE = re.compile(r"^\s+0x([0-9a-f]+)\s+0x([0-9a-f]+)\s+(.+?)\s*$")
FILL_RE = re.compile(r"^ \*fill\*\s+0x([0-9a-f]+)\s+0x([0-9a-f]+)")


def parse_map(text):
    """Output sections (name, vma, size, lma) and their input sections
    (name, vma, size, file) from the "Linker script and memory map" part of a GNU ld map."""
    lines = text.splitlines()
    try:
        start = next(i for i, l in enumerate(lines) if l.startswith("Linker script and memory map"))
    except StopIteration:
        raise SystemExit("no memory map in the map file")
    outs = []
    cur = None
    pend_out = None
    pend_in = None
    for l in lines[start + 1:]:
        if pend_out is not None:
            m = OUT_CONT_RE.match(l)
            if m:
                cur = {"name": pend_out, "vma": int(m.group(1), 16), "size": int(m.group(2), 16),
                       "lma": int(m.group(3), 16) if m.group(3) else int(m.group(1), 16), "inputs": []}
                outs.append(cur)
            pend_out = None
            continue
        if pend_in is not None:
            m = IN_CONT_RE.match(l)
            if m and cur is not None:
                cur["inputs"].append({"name": pend_in, "vma": int(m.group(1), 16),
                                      "size": int(m.group(2), 16), "file": m.group(3)})
            pend_in = None
            continue
        if not l.startswith(" ") and l.strip():
            m = OUT_RE.match(l)
            if m:
                cur = {"name": m.group(1), "vma": int(m.group(2), 16), "size": int(m.group(3), 16),
                       "lma": int(m.group(4), 16) if m.group(4) else int(m.group(2), 16), "inputs": []}
                outs.append(cur)
                continue
            m = OUT_NAME_RE.match(l)
            if m:
                pend_out = m.group(1)
                continue
            cur = None  # something else (LOAD, OUTPUT, ...)
            continue
        if cur is None:
            continue
        m = FILL_RE.match(l)
        if m:
            cur["inputs"].append({"name": "*fill*", "vma": int(m.group(1), 16), "size": int(m.group(2), 16),
                                  "file": None})
            continue
        m = IN_RE.match(l)
        if m and not m.group(1).startswith("0x"):
            cur["inputs"].append({"name": m.group(1), "vma": int(m.group(2), 16),
                                  "size": int(m.group(3), 16), "file": m.group(4)})
            continue
        m = IN_NAME_RE.match(l)
        if m and not m.group(1).startswith(("0x", "*(", "KEEP", "PROVIDE", "SORT")) and "=" not in l:
            pend_in = m.group(1)
    return outs


def kind_of(name):
    for k in ("text", "rodata", "data", "bss"):
        if name == "." + k or name.startswith("." + k + ".") or name.startswith("." + k + "*"):
            return k
    if name.startswith(".ARM.ex") or name.startswith(".ARM.extab"):
        return "unwind"
    return "other"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--run", required=True)
    ap.add_argument("--section", action="append", default=[])
    ap.add_argument("--label", action="append", default=[])
    ap.add_argument("--flash", action="append", default=[], metavar="START-END",
                    help="load address ranges that are in the image (hex); default: any section "
                         "whose load address differs from 0x2xxxxxxx/0x3xxxxxxx RAM")
    ap.add_argument("--out")
    a = ap.parse_args()
    bundle = os.path.join(a.run, "build", "bundle")
    link = load(os.path.join(bundle, "link.json"), {})
    tus = load(os.path.join(bundle, "compile_commands.json"), [])
    with open(os.path.join(bundle, "link.map")) as f:
        outs = parse_map(f.read())
    cwd = link.get("directory", "/")
    labels = [x.split("=", 1) for x in a.label]
    lang = {}
    for e in tus:
        lang[os.path.normpath(e["output"])] = "asm" if e["file"].endswith((".s", ".S")) else "c"
    nosrc = set(link.get("inputs_without_source", []))

    member_lang = {}
    for out_path, lg in lang.items():
        member_lang.setdefault(os.path.basename(out_path), lg)

    def origin(file):
        if file is None:
            return "linker"
        if file == "linker stubs":
            return "linker"
        m = re.match(r"^(.*\.a)\((.*)\)$", file)
        path = m.group(1) if m else file
        p = os.path.normpath(os.path.join(cwd, path))
        if m is None and p in lang:
            return "source:" + lang[p]
        # An archive member is compiled here unless export_bundle found no compile for it.
        if m is not None and "%s(%s)" % (p, m.group(2)) not in nosrc:
            return "source:" + member_lang.get(m.group(2), "c")
        base = os.path.basename(path)
        for pat, lab in labels:
            if fnmatch.fnmatch(base, pat):
                return "nosource:" + lab
        return "nosource:" + base

    flash = []
    for r in a.flash:
        s, e = r.split("-")
        flash.append((int(s, 16), int(e, 16)))

    def in_image(o):
        if a.section:
            return o["name"] in a.section
        if flash:
            return any(s <= o["lma"] < e for s, e in flash)
        return o["size"] > 0 and not (0x20000000 <= o["lma"] < 0x40000000) and not (o["lma"] >= 0xC0000000)

    merged = load(os.path.join(a.run, "verify", "merged.json"), {})
    proved = sorted(tuple(r) for r in merged.get("proved_ranges", []))
    pstarts = [s for s, _ in proved]

    def proved_in(s, e):
        n = 0
        i = max(0, bisect.bisect_right(pstarts, s) - 1)
        while i < len(proved) and proved[i][0] < e:
            ps, pe = proved[i]
            n += max(0, min(pe, e) - max(ps, s))
            i += 1
        return n

    table = {}
    sections = []
    for o in outs:
        if not in_image(o):
            continue
        sections.append({"name": o["name"], "vma": o["vma"], "lma": o["lma"], "size": o["size"]})
        acc = 0
        for i in o["inputs"]:
            if i["size"] == 0:
                continue
            org = origin(i["file"])
            k = "fill" if i["file"] is None else kind_of(i["name"])
            t = table.setdefault(org, {})
            c = t.setdefault(k, {"bytes": 0, "proved": 0})
            c["bytes"] += i["size"]
            c["proved"] += proved_in(i["vma"], i["vma"] + i["size"])
            acc += i["size"]
        if acc < o["size"]:
            t = table.setdefault("linker", {})
            c = t.setdefault("script", {"bytes": 0, "proved": 0})
            c["bytes"] += o["size"] - acc
    total = sum(c["bytes"] for t in table.values() for c in t.values())
    res = {"sections": sections, "total_bytes": total,
           "origins": {k: dict(v, total={"bytes": sum(c["bytes"] for c in v.values()),
                                         "proved": sum(c["proved"] for c in v.values())})
                       for k, v in sorted(table.items())}}
    out = a.out or os.path.join(a.run, "verify", "split.json")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    with open(out, "w") as f:
        json.dump(res, f, indent=1)
    print("%-28s %10s %10s %10s %10s %10s" % ("origin", "bytes", "text", "rodata", "data", "proved"))
    for k, v in sorted(res["origins"].items(), key=lambda kv: -kv[1]["total"]["bytes"]):
        print("%-28s %10d %10d %10d %10d %10d" % (k, v["total"]["bytes"], v.get("text", {}).get("bytes", 0),
                                                  v.get("rodata", {}).get("bytes", 0),
                                                  v.get("data", {}).get("bytes", 0), v["total"]["proved"]))
    print("%-28s %10d" % ("total", total))


if __name__ == "__main__":
    main()
