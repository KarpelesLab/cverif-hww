#!/usr/bin/env python3
"""Export the source bundle of one firmware ELF, from inside the build environment.

Run after an instrumented build (see ccwrap.sh). It finds the link that produced the ELF,
links it again with a map (into a scratch file, which must come out identical
to the ELF), works out which translation units ended up in it, and copies every file the
compiler read for them (sources, headers, generated headers, the toolchain's own headers)
into OUT/root/<absolute path>. Everything cverif needs then travels without the container.

Writes, in OUT:
  compile_commands.json  the translation units linked into the ELF (original paths)
  link.json              the link command, whether the relink was identical, inputs
                         without source (toolchain libraries)
  toolchain.json         each compiler's version and default include directories
  link.map               GNU ld map of the relink (symbols with object files)
  firmware.elf           a copy of the ELF
  manifest.tsv           sha256 and path of every file under root/
  root/                  the files themselves

Usage: export_bundle.py --log DIR [--compdb FILE]... --elf FILE [--map FILE [--link-dir DIR]] --out DIR

With --map (the map the build wrote with the ELF), the linked units are read from that
map instead of a relink: for links that cannot be replayed (rustc links from temporary
files). A unit is linked when it gives bytes to an output section. The map's relative paths
are taken from the logged link's directory; when the link is not logged (a build that runs
ld itself), from --link-dir, else from the map's own directory.
"""

import argparse
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys

C_EXT = (".c",)
ASM_EXT = (".s", ".S")


def read_log(logdir):
    invs = []
    for name in sorted(os.listdir(logdir)):
        with open(os.path.join(logdir, name), "rb") as f:
            parts = f.read().split(b"\0")
        if parts and parts[-1] == b"":
            parts.pop()
        parts = [p.decode("utf-8", "surrogateescape") for p in parts]
        if len(parts) < 2:
            continue
        invs.append({"directory": parts[0], "tool": parts[1], "args": parts[2:]})
    return invs


def read_compdb(path):
    out = []
    with open(path) as f:
        for e in json.load(f):
            if "arguments" in e:
                argv = list(e["arguments"])
            else:
                import shlex

                argv = shlex.split(e["command"])
            out.append({"directory": e["directory"], "tool": argv[0], "args": argv[1:]})
    return out


def absp(directory, p):
    return os.path.normpath(os.path.join(directory, p))


def is_compiler(tool):
    b = os.path.basename(tool)
    return b.endswith("gcc") or b.endswith("cc") or b.endswith("clang") or b.endswith("g++")


def is_ar(tool):
    return os.path.basename(tool).endswith("ar")


def is_assembler(tool):
    b = os.path.basename(tool)
    return b == "as" or b.endswith("-as")


# An archive in a map: name.a, name.rlib, or an archive the build named without an
# extension (OneKey's SConscript: `$AR rcs libzbar ...`).
ARCHIVE_RE = r"(.+(?:\.(?:a|rlib)|/lib[^/()]+))\((.+)\)"


def output_of(inv):
    a = inv["args"]
    for i, x in enumerate(a):
        if x == "-o" and i + 1 < len(a):
            return absp(inv["directory"], a[i + 1])
        if x.startswith("-o") and len(x) > 2:
            return absp(inv["directory"], x[2:])
    return None


# Options of GCC that take a separate argument.
ARG_OPTS = {
    "-o", "-I", "-D", "-U", "-include", "-imacros", "-isystem", "-iquote", "-idirafter",
    "-MF", "-MT", "-MQ", "-x", "-L", "-l", "-T", "-Xlinker", "-specs", "-iprefix",
    "-iwithprefix", "-isysroot", "--sysroot", "-aux-info", "-u", "-z",
}


def inputs_of(inv):
    a = inv["args"]
    i = 0
    out = []
    while i < len(a):
        x = a[i]
        if x in ARG_OPTS:
            i += 2
            continue
        if not x.startswith("-"):
            out.append(x)
        i += 1
    return out


def classify(inv):
    if is_assembler(inv["tool"]):
        # a .s file assembled directly (SCons' AS): read as written, like a .s through gcc
        srcs = [x for x in inputs_of(inv) if x.endswith(ASM_EXT)]
        return "compile" if len(srcs) == 1 and output_of(inv) else "other"
    if is_ar(inv["tool"]) and not is_compiler(inv["tool"]):
        return "ar"
    if not is_compiler(inv["tool"]):
        return "other"
    a = inv["args"]
    if "-E" in a or "-M" in a or "-MM" in a or "-S" in a:
        return "other"
    srcs = [x for x in inputs_of(inv) if x.endswith(C_EXT + ASM_EXT)]
    if "-c" in a and len(srcs) == 1:
        return "compile"
    if "-c" not in a and output_of(inv):
        return "link"
    return "other"


def compile_source(inv):
    return absp(inv["directory"], [x for x in inputs_of(inv) if x.endswith(C_EXT + ASM_EXT)][0])


def compile_output(inv):
    o = output_of(inv)
    if o:
        return o
    src = compile_source(inv)
    return absp(inv["directory"], os.path.splitext(os.path.basename(src))[0] + ".o")


def strip_output_opts(args):
    """The compile arguments without what names outputs or dependency files."""
    out = []
    i = 0
    while i < len(args):
        x = args[i]
        if x in ("-o", "-MF", "-MT", "-MQ"):
            i += 2
            continue
        if x in ("-c", "-MD", "-MMD", "-MP") or (x.startswith("-o") and len(x) > 2):
            i += 1
            continue
        if x.startswith(("-MF", "-MT", "-MQ")) and len(x) > 3:
            i += 1
            continue
        if x.startswith("-Wp,-M"):
            i += 1
            continue
        out.append(x)
        i += 1
    return out


def parse_depfile(text):
    text = text.replace("\\\n", " ")
    deps = []
    for line in text.splitlines():
        if ":" not in line:
            continue
        # "target: deps" -- the first unescaped ':' followed by space ends the target
        m = re.match(r"^((?:\\.|[^:])*?):(?:\s|$)(.*)$", line)
        if not m:
            continue
        rest = m.group(2)
        cur = ""
        i = 0
        while i < len(rest):
            c = rest[i]
            if c == "\\" and i + 1 < len(rest) and rest[i + 1] == " ":
                cur += " "
                i += 2
                continue
            if c.isspace():
                if cur:
                    deps.append(cur)
                cur = ""
            else:
                cur += c
            i += 1
        if cur:
            deps.append(cur)
        break  # only the first rule: -MP adds phony rules for headers
    return deps


def deps_of(inv, scratch):
    dep = os.path.join(scratch, "dep.d")
    args = strip_output_opts(inv["args"]) + ["-M", "-MF", dep]
    r = subprocess.run([inv["tool"]] + args, cwd=inv["directory"],
                       stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
    if r.returncode != 0:
        raise SystemExit("dependency listing failed for %s:\n%s" % (compile_source(inv), r.stderr.decode()))
    with open(dep) as f:
        deps = parse_depfile(f.read())
    out = []
    for d in deps:
        lex = absp(inv["directory"], d)
        real = os.path.realpath(os.path.join(inv["directory"], d))
        if lex != real and not os.path.isfile(lex) and os.path.isfile(real):
            # `dir/symlink/../x` (an include through a symlinked -I directory): the bundle has
            # real directories, where a reader resolves `..` lexically; copy the file there.
            LEXICAL_SOURCE[lex] = real
        out.append(lex)
    # A header reached through a symlink (`x.h -> ../x.h`) is listed by GCC under the name it
    # resolves to: the symlink's own name, which the source includes, would then be missing
    # from the bundle. Add the symlinks of the directories the compiler searched (the unit's,
    # the -I ones and the headers' own) that point to a listed file.
    reals = {os.path.realpath(p) for p in out}
    dirs = {inv["directory"], os.path.dirname(absp(inv["directory"], compile_source(inv)))}
    dirs |= {os.path.dirname(p) for p in out}
    a = inv["args"]
    for i, x in enumerate(a):
        if x in ("-I", "-iquote", "-isystem", "-idirafter") and i + 1 < len(a):
            dirs.add(absp(inv["directory"], a[i + 1]))
        elif x.startswith(("-I", "-iquote")) and len(x) > 2:
            dirs.add(absp(inv["directory"], x[2:] if x.startswith("-I") else x[7:]))
    known = set(out)
    for d in sorted(dirs):
        try:
            names = os.listdir(d)
        except OSError:
            continue
        for n in names:
            p = os.path.join(d, n)
            if p not in known and os.path.islink(p) and os.path.isfile(p) and os.path.realpath(p) in reals:
                out.append(p)
                known.add(p)
    return out


# Bundle path -> the file it is copied from, where the two differ (see deps_of).
LEXICAL_SOURCE = {}


def toolchain_info(tool, mflags):
    r = subprocess.run([tool] + mflags + ["-E", "-Wp,-v", "-xc", "/dev/null"],
                       stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
    lines = r.stderr.decode().splitlines()
    dirs = []
    on = False
    for l in lines:
        if l.startswith("#include <...>"):
            on = True
            continue
        if l.startswith("End of search"):
            break
        if on and l.startswith(" "):
            dirs.append(os.path.normpath(l.strip()))
    v = subprocess.run([tool, "--version"], stdout=subprocess.PIPE).stdout.decode().splitlines()
    fortify = subprocess.run([tool] + mflags + ["-Os", "-dM", "-E", "-xc", "/dev/null"],
                             stdout=subprocess.PIPE).stdout.decode()
    m = re.search(r"^#define _FORTIFY_SOURCE (\S+)", fortify, re.M)
    return {"tool": tool, "version": v[0] if v else "", "include_dirs": dirs,
            "fortify_source": m.group(1) if m else None}


def is_archive(path):
    """An ar archive whatever its name (`$AR rcs libzbar ...` makes one without .a)."""
    try:
        with open(path, "rb") as f:
            return f.read(8) == b"!<arch>\n"
    except OSError:
        return False


def parse_map(text, cwd):
    """Linked inputs from a GNU ld map: objects named on LOAD lines, and the archive members
    listed under "Archive member included to satisfy reference by file"."""
    objs = []
    in_members = False
    for line in text.splitlines():
        if line.startswith("Archive member included"):
            in_members = True
            continue
        if in_members:
            if line.startswith(("Discarded input sections", "Allocating common symbols",
                                "Memory Configuration")):
                in_members = False
                continue
            # "archive(member)", then on the same line or the next one the input and symbol
            # that pulled it in: only the first token is the member
            m = re.match("^" + ARCHIVE_RE + "$", line.split()[0]) if line.strip() else None
            if m and not line.startswith(" "):
                objs.append(("member", absp(cwd, m.group(1)), m.group(2)))
            continue
        if line.startswith("LOAD "):
            path = line[5:].strip()
            if path == "linker stubs":  # ld's pseudo input for veneers
                continue
            if not path.endswith(".a") and not is_archive(absp(cwd, path)):
                objs.append(("object", absp(cwd, path), None))
    return objs


def parse_map_contributions(text, cwd):
    """Linked inputs from the memory map part of a GNU ld map: every input that gives
    bytes to an output section (an input section line with a non-zero size), with the
    names of those input sections. Unlike the "Archive member included" list, this also
    sees members linked with --whole-archive, and leaves out inputs whose sections
    --gc-sections dropped entirely."""
    objs = []
    seen = {}
    on = False
    pending = None  # input section name alone on its line; address, size, file follow
    for line in text.splitlines():
        if not on:
            on = line.startswith("Linker script and memory map")
            continue
        m = re.match(r"^ (\S+)\s+0x([0-9a-fA-F]+)\s+0x([0-9a-fA-F]+)\s+(\S.*)$", line)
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
        sect, _addr, size, path = m if isinstance(m, tuple) else m.groups()
        if sect.startswith("*") or int(size, 16) == 0:
            continue
        path = path.strip()
        am = re.match("^" + ARCHIVE_RE + "$", path)
        key = (("member", absp(cwd, am.group(1)), am.group(2)) if am
               else ("object", absp(cwd, path), None))
        if key not in seen:
            seen[key] = set()
            objs.append(key)
        seen[key].add(sect)
    return [k + (seen[k],) for k in objs]


def elf_section_names(path):
    """Section names of an ELF32 relocatable object (little-endian)."""
    import struct
    with open(path, "rb") as f:
        b = f.read()
    if b[:4] != b"\x7fELF" or b[4] != 1:
        return set()
    shoff, = struct.unpack_from("<I", b, 0x20)
    shentsize, shnum, shstrndx = struct.unpack_from("<HHH", b, 0x2E)
    sh = [struct.unpack_from("<IIIIII", b, shoff + i * shentsize) for i in range(shnum)]
    stroff = sh[shstrndx][4]
    return {b[stroff + n:b.index(b"\0", stroff + n)].decode("utf-8", "replace") for n, *_ in sh}


def archive_fallback(compiles, arc, member, sections):
    """The compile outputs an archive member came from, when no archiver call was logged:
    the objects of that name in the archive's directory tree. Several objects of one name
    (vendor/x/base58.c, vendor/x/monero/base58.c) are told apart by the input sections the
    map took from the member: the objects that have them."""
    d = os.path.dirname(arc) + os.sep
    cands = [o for o in compiles if o.startswith(d) and os.path.basename(o) == member]
    if len(cands) > 1:
        cands = [o for o in cands if os.path.isfile(o) and sections & elf_section_names(o)]
    return cands


def defsyms(args):
    """The (name, value) pairs of -Wa,--defsym,NAME=VALUE (or --defsym=NAME=VALUE) options."""
    out = []
    for x in args:
        if not x.startswith("-Wa,"):
            continue
        parts = x[4:].split(",")
        i = 0
        while i < len(parts):
            p = parts[i]
            if p == "--defsym" and i + 1 < len(parts) and "=" in parts[i + 1]:
                out.append(tuple(parts[i + 1].split("=", 1)))
                i += 2
                continue
            if p.startswith("--defsym=") and "=" in p[9:]:
                out.append(tuple(p[9:].split("=", 1)))
            i += 1
    return out


def expand_partial(partials, compiles, obj, sections):
    """The objects a linked object stands for: itself, or when a logged partial link
    (gcc -r) made it, its inputs (recursively); with the input sections the map took from it,
    only the inputs that have one of them."""
    if obj in compiles or obj not in partials:
        return [obj]
    out = []
    for x in partials[obj]:
        for y in expand_partial(partials, compiles, x, sections):
            if sections is None or not os.path.isfile(y) or sections & elf_section_names(y):
                out.append(y)
    return out


# GCC's link-time optimisation temporaries, as a map names them.
LTO_TEMP_RE = re.compile(r"/[^/]*\.(ltrans\d*\.ltrans|debug\.temp)\.o$")


def elf_func_symbols(path):
    """Names of the functions an ELF32 file (little-endian) defines, from its symbol table,
    without GCC's clone suffixes (.lto_priv.N, .constprop.N, .isra.N, .part.N, ...)."""
    import struct
    try:
        with open(path, "rb") as f:
            b = f.read()
    except OSError:
        return set()
    if b[:4] != b"\x7fELF" or b[4] != 1:
        return set()
    shoff, = struct.unpack_from("<I", b, 0x20)
    shentsize, shnum, _ = struct.unpack_from("<HHH", b, 0x2E)
    sh = [struct.unpack_from("<IIIIIIIIII", b, shoff + i * shentsize) for i in range(shnum)]
    out = set()
    for _n, typ, _fl, _ad, off, size, link, _inf, _al, ent in sh:
        if typ != 2:  # SHT_SYMTAB
            continue
        stroff = sh[link][4]
        for i in range(1, size // (ent or 16)):
            name, _v, _s, info, _o, shndx = struct.unpack_from("<IIIBBH", b, off + i * (ent or 16))
            if info & 0xF == 2 and shndx != 0:
                n = b[stroff + name:b.index(b"\0", stroff + name)].decode("utf-8", "replace")
                out.add(n.split(".", 1)[0])
    return out


def elf_globals(path):
    """(defined, undefined) global symbol names of an ELF32 object (little-endian)."""
    import struct
    try:
        with open(path, "rb") as f:
            b = f.read()
    except OSError:
        return set(), set()
    if b[:4] != b"\x7fELF" or b[4] != 1:
        return set(), set()
    shoff, = struct.unpack_from("<I", b, 0x20)
    shentsize, shnum, _ = struct.unpack_from("<HHH", b, 0x2E)
    sh = [struct.unpack_from("<IIIIIIIIII", b, shoff + i * shentsize) for i in range(shnum)]
    d, u = set(), set()
    for _n, typ, _fl, _ad, off, size, link, _inf, _al, ent in sh:
        if typ != 2:  # SHT_SYMTAB
            continue
        stroff = sh[link][4]
        for i in range(1, size // (ent or 16)):
            name, _v, _s, info, _o, shndx = struct.unpack_from("<IIIBBH", b, off + i * (ent or 16))
            if info >> 4 not in (1, 2):  # GLOBAL, WEAK
                continue
            n = b[stroff + name:b.index(b"\0", stroff + name)].decode("utf-8", "replace")
            (d if shndx != 0 else u).add(n)
    return d, u


def lto_units(link, compiles, archives, elf):
    """The units of an -flto link: the objects on its command line, and the members of the
    archives on it (as archived) that the link pulls in, compiled with -flto (the units are
    compiled with -ffat-lto-objects or not; their symbol table names their symbols either way).
    A member is pulled in as the linker does it: it defines a symbol a unit already taken
    leaves undefined, or a function the ELF has. A unit whose functions were all inlined at
    link time is kept: its callers' code holds them, and the verifier needs their source."""
    have = elf_func_symbols(elf)
    objs, members = [], []
    for x in inputs_of(link):
        p = os.path.realpath(absp(link["directory"], x))
        if p in compiles:
            objs.append(p)
        elif p in archives:
            members += [o for o in archives[p].values() if o in compiles]
    syms = {o: elf_globals(o) for o in set(objs + members)}
    out = []
    for o in objs:
        if o not in out:
            out.append(o)
    need = set().union(*(syms[o][1] for o in out)) if out else set()
    pending = [o for o in dict.fromkeys(members) if o not in out]
    changed = True
    while changed:
        changed = False
        for o in list(pending):
            if syms[o][0] & need or elf_func_symbols(o) & have:
                out.append(o)
                pending.remove(o)
                need |= syms[o][1]
                changed = True
    return [o for o in out if "-flto" in compiles[o]["args"]]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--log")
    ap.add_argument("--compdb", action="append", default=[])
    ap.add_argument("--elf", required=True)
    ap.add_argument("--map", help="the link map the build itself wrote with the ELF; for links "
                    "that can't be replayed (driven by rustc, with temporary inputs)")
    ap.add_argument("--link-dir", help="with --map and no logged link: the directory the link "
                    "ran in (the map's relative paths are relative to it)")
    ap.add_argument("--out", required=True)
    o = ap.parse_args()

    invs = []
    if o.log:
        invs += read_log(o.log)
    for c in o.compdb:
        invs += read_compdb(c)
    elf = os.path.realpath(o.elf)
    out = o.out
    os.makedirs(os.path.join(out, "root"), exist_ok=True)
    scratch = os.path.join(out, ".scratch")
    os.makedirs(scratch, exist_ok=True)

    compiles = {}
    archives = {}
    links = []
    partials = {}
    for inv in invs:
        k = classify(inv)
        if k == "compile":
            compiles[os.path.realpath(compile_output(inv))] = inv
        elif k == "ar":
            a = inv["args"]
            # r (replace) or q (quick append: CMake's `ar qc`, then `ar q` for more members)
            if len(a) >= 2 and ("r" in a[0].lstrip("-") or "q" in a[0].lstrip("-")):
                arc = os.path.realpath(absp(inv["directory"], a[1]))
                for m in a[2:]:
                    archives.setdefault(arc, {})[os.path.basename(m)] = os.path.realpath(absp(inv["directory"], m))
        elif k == "link":
            if "-r" in inv["args"]:
                # a partial link (gcc -r -o x.o a.o b.o): x.o stands for its input objects
                partials[os.path.realpath(output_of(inv))] = [
                    os.path.realpath(absp(inv["directory"], x)) for x in inputs_of(inv) if x.endswith(".o")]
            else:
                links.append(inv)

    link = None
    for inv in links:
        if os.path.realpath(output_of(inv)) == elf:
            link = inv
    if o.map and link is None:
        # The ELF may be a copy of the link output: find the link by the map it wrote.
        want = os.path.realpath(o.map)
        for inv in links:
            for x in inv["args"]:
                if x.startswith(("-Wl,-Map=", "-Wl,--Map=")) and \
                        os.path.realpath(absp(inv["directory"], x.split("=", 1)[1])) == want:
                    link = inv
    linkinfo = {"elf": elf}
    if partials:
        linkinfo["partial_links"] = partials
    linked = []
    if o.map:
        # The build's own map, written by the same link as the ELF: no relink.
        mapf = os.path.join(out, "link.map")
        shutil.copyfile(o.map, mapf)
        cwd = link["directory"] if link else (os.path.realpath(o.link_dir) if o.link_dir
                                              else os.path.dirname(os.path.realpath(o.map)))
        linkinfo.update({"map_from_build": os.path.realpath(o.map), "relink_identical": None,
                         "directory": link["directory"] if link else (os.path.realpath(o.link_dir) if o.link_dir else None),
                         "command": [link["tool"]] + link["args"] if link else None})
        no_source = []
        with open(mapf) as f:
            for kind, path, member, sects in parse_map_contributions(f.read(), cwd):
                if kind == "object":
                    objs = expand_partial(partials, compiles, os.path.realpath(path), sects)
                else:
                    arc = os.path.realpath(path)
                    objs = [archives[arc][member]] if member in archives.get(arc, {}) else \
                        archive_fallback(compiles, arc, member, sects)
                    if not objs:
                        no_source.append("%s(%s)" % (path, member))
                        continue
                for obj in objs:
                    if obj in compiles:
                        linked.append(obj)
                    else:
                        no_source.append(obj)
        if link is not None and any(LTO_TEMP_RE.search(x) for x in no_source):
            # A link-time optimised link (-flto): the map gives the bytes to GCC's ltrans
            # temporaries, not to the units. Take the -flto units the link read whose
            # functions are in the ELF (see lto_units).
            lto = lto_units(link, compiles, archives, elf)
            linked += [o for o in lto if o not in linked]
            no_source = [x for x in no_source if not LTO_TEMP_RE.search(x)]
            linkinfo["lto"] = True
            linkinfo["lto_units"] = len(lto)
        linkinfo["inputs_without_source"] = sorted(set(no_source))
    elif link is not None:
        relinked = os.path.join(scratch, "relink.elf")
        mapf = os.path.join(out, "link.map")
        args = []
        a = link["args"]
        i = 0
        while i < len(a):
            if a[i] == "-o":
                i += 2
                continue
            if a[i].startswith("-o") and len(a[i]) > 2:
                i += 1
                continue
            if a[i].startswith("-Wl,-Map") or a[i].startswith("-Wl,--Map"):
                i += 1
                continue
            args.append(a[i])
            i += 1
        args += ["-o", relinked, "-Wl,-Map=" + mapf]
        r = subprocess.run([link["tool"]] + args, cwd=link["directory"],
                           stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        if r.returncode != 0:
            raise SystemExit("relink failed:\n" + r.stderr.decode())
        with open(relinked, "rb") as f1, open(elf, "rb") as f2:
            identical = f1.read() == f2.read()
        linkinfo.update({"directory": link["directory"], "command": [link["tool"]] + link["args"],
                         "relink_identical": identical})
        if not identical:
            print("export_bundle: warning: the relink with a map differs from %s" % elf, file=sys.stderr)
        no_source = []
        with open(mapf) as f:
            linked_inputs = parse_map(f.read(), link["directory"])
        for kind, path, member in linked_inputs:
            if kind == "object":
                objs = expand_partial(partials, compiles, os.path.realpath(path), None)
            else:
                obj = archives.get(os.path.realpath(path), {}).get(member)
                if obj is None:
                    no_source.append("%s(%s)" % (path, member))
                    continue
                objs = [obj]
            for obj in objs:
                if obj in compiles:
                    linked.append(obj)
                else:
                    no_source.append(obj)
        linkinfo["inputs_without_source"] = sorted(set(no_source))
    else:
        print("export_bundle: no logged link produced %s; taking every translation unit" % elf,
              file=sys.stderr)
        linkinfo["relink_identical"] = None
        linked = sorted(compiles)

    seen = set()
    tus = []
    files = set()
    tools = {}
    for obj in linked:
        if obj in seen:
            continue
        seen.add(obj)
        inv = compiles[obj]
        src = compile_source(inv)
        entry = {"directory": inv["directory"], "file": src, "output": obj,
                 "arguments": [inv["tool"]] + inv["args"]}
        if src.endswith(C_EXT):
            for d in deps_of(inv, scratch):
                files.add(d)
        else:
            files.add(src)
            if src.endswith(".S"):
                # cverif reads assembly as written: preprocess with the unit's own flags.
                # -g0 last: with -g3 (Trezor, OneKey) GCC's -E output keeps every macro's
                # #define, and cverif then skips the whole file.
                pp = os.path.join(out, "root", src.lstrip("/") + ".pp.s")
                os.makedirs(os.path.dirname(pp), exist_ok=True)
                r = subprocess.run([inv["tool"]] + strip_output_opts(inv["args"]) + ["-g0", "-E", "-P", "-o", pp],
                                   cwd=inv["directory"], stderr=subprocess.PIPE)
                if r.returncode != 0:
                    raise SystemExit("preprocessing %s failed:\n%s" % (src, r.stderr.decode()))
                # Symbols the assembler was given on its command line (-Wa,--defsym,X=V:
                # Coldcard's bootloader) go first in the text, as `.set`, which is what
                # --defsym does.
                defs = defsyms(inv["args"])
                if defs:
                    with open(pp) as f:
                        text = f.read()
                    with open(pp, "w") as f:
                        f.write("".join("\t.set %s, %s\n" % d for d in defs) + text)
                entry["preprocessed"] = src + ".pp.s"
        mflags = [x for x in inv["args"] if x.startswith(("-mcpu", "-mfloat-abi", "-mfpu", "-mthumb", "-march"))]
        key = inv["tool"] + "\0" + " ".join(mflags)
        if key not in tools:
            tools[key] = toolchain_info(inv["tool"], mflags)
            tools[key]["mflags"] = mflags
        entry["toolchain"] = list(tools).index(key)
        tus.append(entry)

    # The toolchain's header directories go in whole: a reader other than GCC may take
    # branches of them (#if __STDC_HOSTED__ ...) that GCC's own run did not read.
    for t in tools.values():
        for d in t["include_dirs"]:
            for dirpath, _, names in os.walk(d):
                for n in names:
                    files.add(os.path.join(dirpath, n))

    manifest = []
    for p in sorted(files):
        src = LEXICAL_SOURCE.get(p, p)
        if not os.path.isfile(src):
            continue
        dst = os.path.join(out, "root", p.lstrip("/"))
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.copyfile(src, dst)
        with open(src, "rb") as f:
            manifest.append((hashlib.sha256(f.read()).hexdigest(), p))
    shutil.copyfile(elf, os.path.join(out, "firmware.elf"))

    with open(os.path.join(out, "compile_commands.json"), "w") as f:
        json.dump(tus, f, indent=1)
    with open(os.path.join(out, "link.json"), "w") as f:
        json.dump(linkinfo, f, indent=1)
    with open(os.path.join(out, "toolchain.json"), "w") as f:
        json.dump(list(tools.values()), f, indent=1)
    with open(os.path.join(out, "manifest.tsv"), "w") as f:
        for h, p in manifest:
            f.write("%s\t%s\n" % (h, p))
    shutil.rmtree(scratch)
    print("export_bundle: %d translation units, %d files" % (len(tus), len(manifest)))


if __name__ == "__main__":
    main()
