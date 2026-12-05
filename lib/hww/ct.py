"""Constant-time marks: from the curated specs in ct/ to the symbol tables cverif reads.

A spec (ct/<codebase>.ct) lists, for one source codebase shared by any number of firmwares
(trezor-crypto, secp256k1-zkp, ...), the functions that must run in constant time and which
of their parameters are secret, and the objects whose contents are secret, each with the
reason:

    # comment
    ecdsa_sign_digest   ct=*priv_key       # ECDSA signing: timing must not depend on the key
    memzero             ct                 # (no secret parameter: checked for its callers' secrets)
    storage_key         secret             # the master key in RAM

The marks are cverif's own (cverif README, "Marks in the symbol table"): ct, ct=<params>
(names or positions, * for the memory a pointer points to, no spaces), secret.

marks_for_groups() turns the specs into one nm-format table per flag group of a run, naming
each marked symbol at its address in the image, and only in the group that holds its source
(cverif refuses a mark it cannot place). Names a firmware doesn't have are skipped and listed.
"""

import os
import re
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import linkmap  # noqa: E402

LINE = re.compile(r"^(\S+)\s+(ct(?:=\S+)?|secret)\s*(?:#\s*(.*))?$")


def load_spec(path):
    entries = []
    name = os.path.splitext(os.path.basename(path))[0]
    with open(path) as f:
        for n, line in enumerate(f, 1):
            s = line.strip()
            if not s or s.startswith("#"):
                continue
            m = LINE.match(s)
            if not m:
                raise SystemExit("%s:%d: expected '<name> ct[=params]|secret  # reason'" % (path, n))
            entries.append({"name": m.group(1), "mark": m.group(2), "why": (m.group(3) or "").strip(),
                            "spec": name, "line": n})
    return entries


def load_specs(names, root):
    out = []
    for n in names:
        p = os.path.join(root, "ct", n + ".ct")
        if not os.path.exists(p):
            raise SystemExit("no constant-time spec %s" % p)
        out += load_spec(p)
    return out


def elf_symbols(path):
    """Functions and objects of an ELF32 little-endian file: name -> [(addr, size, letter)]."""
    with open(path, "rb") as f:
        elf = f.read()
    e_shoff = struct.unpack_from("<I", elf, 0x20)[0]
    e_shentsize, e_shnum = struct.unpack_from("<HH", elf, 0x2E)
    shdrs = [struct.unpack_from("<IIIIIIIIII", elf, e_shoff + i * e_shentsize) for i in range(e_shnum)]
    out = {}
    for sh in shdrs:
        if sh[1] != 2:  # SHT_SYMTAB
            continue
        strtab = shdrs[sh[6]]
        for i in range(sh[5] // 16):
            st_name, st_value, st_size, st_info, _, st_shndx = struct.unpack_from("<IIIBBH", elf, sh[4] + 16 * i)
            typ, bind = st_info & 15, st_info >> 4
            if typ not in (1, 2) or st_shndx == 0 or st_shndx >= 0xFF00:
                continue
            end = elf.index(b"\0", strtab[4] + st_name)
            name = elf[strtab[4] + st_name:end].decode("utf-8", "replace")
            flags, stype = shdrs[st_shndx][2], shdrs[st_shndx][1]
            if typ == 2:
                letter = "T"
                st_value &= ~1
            elif stype == 8:
                letter = "B"
            elif flags & 1:
                letter = "D"
            else:
                letter = "R"
            if bind == 0:
                letter = letter.lower()
            elif bind == 2 and typ == 2:
                letter = "W"
            out.setdefault(name, []).append((st_value, st_size, letter))
    return out


def tu_index(tus):
    """Object path -> source, under both the recorded output (symlinks resolved) and the
    path as the compile command wrote it (what a link map names)."""
    out = {}
    for t in tus:
        if t.get("output"):
            out[os.path.normpath(t["output"])] = t["file"]
        a = t.get("arguments", [])
        for k, x in enumerate(a):
            o = a[k + 1] if x == "-o" and k + 1 < len(a) else (x[2:] if x.startswith("-o") and len(x) > 2 else None)
            if o:
                out.setdefault(os.path.normpath(os.path.join(t["directory"], o)), t["file"])
    return out


def source_of(addr, contribs, sources, cwd):
    """The translation unit (source path) whose code or data is at addr, from the map."""
    for osect, isect, start, size, path in contribs:
        if start <= addr < start + size and isect != "*fill*":
            am = re.match(r"^(.+\.a)\((.+)\)$", path)
            if am:
                arc, member = am.groups()
                d = os.path.dirname(os.path.normpath(os.path.join(cwd, arc))) + "/"
                cands = sorted((o for o in sources if os.path.basename(o) == member),
                               key=lambda o: -len(os.path.commonprefix([o, d])))
                return sources[cands[0]] if cands else None
            return sources.get(os.path.normpath(os.path.join(cwd, path)))
    return None


def marks_for_groups(entries, groups, run, outdir, drop=()):
    """Write outdir/group<i>.ct.nm for each group; return the placement report."""
    import json

    report = {"marked": [], "absent": [], "no_source": [], "dropped": list(drop)}
    lines = {}
    if not entries:
        for i in range(len(groups)):
            p = os.path.join(outdir, "group%d.ct.nm" % i)
            if os.path.exists(p):
                os.remove(p)
        return report
    by_bundle = {}
    for i, g in enumerate(groups):
        bundle = g.get("bundle") or os.path.join(run, "build", "bundle")
        elf = g.get("elf") or os.path.join(run, "extract", "firmware.elf")
        key = (bundle, elf)
        if key not in by_bundle:
            with open(os.path.join(bundle, "compile_commands.json")) as f:
                tus = json.load(f)
            link = {}
            if os.path.exists(os.path.join(bundle, "link.json")):
                with open(os.path.join(bundle, "link.json")) as f:
                    link = json.load(f)
            with open(os.path.join(bundle, "link.map")) as f:
                contribs = linkmap.contributions(f.read())
            by_bundle[key] = {
                "syms": elf_symbols(elf),
                "contribs": contribs,
                "sources": tu_index(tus),
                "cwd": link.get("directory") or "/",  # null for a map the build wrote
                "root": os.path.join(bundle, "root"),
                "groups": [],
            }
        by_bundle[key]["groups"].append(i)
    # A mark cverif refused is dropped from the group that refused it (a group is given the
    # marks of functions other groups define, and cverif refuses one the group neither defines
    # nor calls); a drop without a group (older reports) applies to every group.
    dropped = {(d.get("group"), d["name"]) for d in drop}
    mentions = {}

    def mentioned(i, name):
        # does a source of group i name the function? (else cverif would refuse its mark)
        if i not in mentions:
            text = []
            for src in groups[i].get("sources", []):
                try:
                    with open(src, errors="replace") as f:
                        text.append(f.read())
                except OSError:
                    pass
            mentions[i] = "\n".join(text)
        return re.search(r"\b%s\b" % re.escape(name), mentions[i]) is not None

    for e in entries:
        if (None, e["name"]) in dropped:
            continue
        found = False
        for key, b in by_bundle.items():
            for addr, size, letter in b["syms"].get(e["name"], []):
                found = True
                is_func = letter in "TtWw"
                if (e["mark"] == "secret") == is_func:
                    report["no_source"].append(dict(e, reason="the image's %s is a %s" % (
                        e["name"], "function" if is_func else "data object")))
                    continue
                src = source_of(addr, b["contribs"], b["sources"], b["cwd"])
                gi = [i for i in b["groups"] if src and (b["root"] + src) in groups[i]["sources"]]
                if not gi:
                    report["no_source"].append(dict(e, addr="%#x" % addr, reason="no C source in any group"))
                    continue
                line = "%08x %08x %s %s %s" % (addr, size, letter, e["name"], e["mark"])
                # Every group of the image gets the mark: the defining group proves it, and
                # in the others it is what a caller may assume of a callee whose source the
                # group lacks ("provided X is").
                for i in b["groups"]:
                    if (i, e["name"]) in dropped or (i != gi[0] and not mentioned(i, e["name"])):
                        continue
                    lines.setdefault(i, []).append(line)
                report["marked"].append(dict(e, addr="%#x" % addr, group=gi[0], source=src))
        if not found:
            report["absent"].append(e)
    for i in range(len(groups)):
        p = os.path.join(outdir, "group%d.ct.nm" % i)
        if i in lines:
            with open(p, "w") as f:
                f.write("\n".join(sorted(set(lines[i]))) + "\n")
        elif os.path.exists(p):
            os.remove(p)
    return report


BAD_MARK = re.compile(r"--(?:constant-time|secret) ([^:\s]+)\S*: .*\(a mark of the symbol table\)")
# "--constant-time: no function NAME in the sources (a mark of the symbol table)": the
# marked function's unit was skipped (a parse error) or is not among the sources.
BAD_MARK_NOSRC = re.compile(r"--(?:constant-time|secret): no (?:function|object) (\S+) in the sources"
                            r".*\(a mark of the symbol table\)")


def bad_mark(stderr):
    """(name, message) of a mark cverif refused (its error ends "(a mark of the symbol
    table)"), or None."""
    for line in stderr.splitlines():
        m = BAD_MARK.search(line) or BAD_MARK_NOSRC.search(line)
        if m:
            return m.group(1), line.strip()
    return None
