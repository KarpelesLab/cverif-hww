"""Run cverif on the published code bytes of one run, against its source bundle.

    verify.py --run RUN --cverif PATH [--jobs N] [--group N] [--extra ARG]...

Inputs (written by the earlier steps):
  RUN/extract/image.json     load address of the code, the core (cpu/fpu)
  RUN/extract/code.bin       the published code, headers stripped
  RUN/build/bundle/          compile_commands.json, toolchain.json, link.map, root/

An image built from several ELF files (a kernel and an application linked separately, the
kernel embedded in the application's image) lists them in image.json as
  "parts": [{"name": N, "elf": FILE in RUN/extract, "bundle": DIR in RUN/build}, ...]
and each part's units are verified against its own ELF and map; the results of all the
parts' groups are merged as one (their code does not overlap).

cverif reads every unit with its own command line (--compile-commands: -I, -D, -include,
-std, -ffreestanding, -mcmse, ... of each), so one run verifies all the units of an image,
and a function is checked with what its callees in other units do. Only the few options it
does not take per unit (GROUP_FLAGS) split the units into groups, verified in runs of their
own on the same image; the results are merged in RUN/verify/merged.json.

Environment: HWW_MAX_UNITS (at most this many C units per run; default: all in one),
HWW_WORK_LIMIT (cverif --work-limit), HWW_TIMEOUT (--timeout, per group;
default 1800 s, so a run always ends: functions unfinished at the deadline are BOUNDED, and
with HWW_CACHE a rerun keeps what finished; 0 for no deadline),
HWW_CACHE (--cache DIR: keep per-function results, so that an interrupted run resumes).
"""

import argparse
import json
import re
import os
import subprocess
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ct as ctmarks  # noqa: E402

STATUS_ORDER = ["mismatch", "ct-violation", "proved", "bounded", "inconclusive", "unsupported"]


# Options cverif does not take from a unit's own command line: units that differ in them run
# separately.
GROUP_FLAGS = ("-fshort-enums", "-fno-short-enums")
PATH_OPTS = ("-I", "-isystem", "-iquote", "-idirafter", "-include", "-imacros")
PREFIX_MAPS = ("-ffile-prefix-map=", "-fmacro-prefix-map=", "-fdebug-prefix-map=")


def compdb_entry(e, root, toolchain):
    """A compilation-database entry for cverif: the build's command line, read in the bundle.

    Relative paths stay relative to the (bundle's copy of the) build directory, absolute ones
    move under root/. The source keeps the name the build gave the compiler, so __FILE__ is
    the build's; a name that had to move under root/ is mapped back by -ffile-prefix-map."""
    d = e["directory"]
    src = e["file"]
    if src.endswith((".s", ".S")):
        f = root + e.get("preprocessed", src)  # assembly is read as written
        return {"directory": root + d, "file": f, "arguments": [e["arguments"][0], f]}

    def rp(x):
        return root + x if x.startswith("/") else x

    def define(x):
        # -DNAME=/abs/file or -DNAME="/abs/file" naming a file the bundle has (LVGL's
        # LV_CONF_PATH, #include'd through the macro): the bundle's copy
        m = re.match(r'^([A-Za-z_]\w*=)("?)(/[^"]*)("?)$', x)
        if m and m.group(2) == m.group(4) and os.path.isfile(root + m.group(3)):
            return m.group(1) + m.group(2) + root + m.group(3) + m.group(4)
        return x
    a = e["arguments"][1:]
    out = [e["arguments"][0], "-ffile-prefix-map=%s/=/" % root]
    given = None
    i = 0
    while i < len(a):
        x = a[i]
        if x in PATH_OPTS and i + 1 < len(a):
            out += [x, rp(a[i + 1])]
            i += 2
            continue
        if x == "-D" and i + 1 < len(a):
            out += [x, define(a[i + 1])]
            i += 2
            continue
        if x.startswith("-D") and len(x) > 2:
            out.append("-D" + define(x[2:]))
            i += 1
            continue
        joined = next((o for o in ("-isystem", "-iquote", "-idirafter", "-I") if x.startswith(o) and len(x) > len(o)), None)
        if joined:
            out.append(joined + rp(x[len(joined):]))
        elif x.startswith(PREFIX_MAPS) and "=" in x[len(x.split("=", 1)[0]) + 1:]:
            opt, rest = x.split("=", 1)
            old, new = rest.split("=", 1)
            out.append("%s=%s=%s" % (opt, rp(old), new))
        elif not x.startswith("-") and given is None and os.path.normpath(os.path.join(d, x)) == src:
            given = x
            out.append(rp(x))
        else:
            out.append(x)
        i += 1
    for inc in toolchain.get("include_dirs", []):
        out += ["-isystem", root + inc]
    if toolchain.get("fortify_source"):
        out.append("-D_FORTIFY_SOURCE=" + toolchain["fortify_source"])
    return {"directory": root + d, "file": rp(given or src), "arguments": out}


def groups_of(bundle):
    """The units of a bundle, one group per value of the options in GROUP_FLAGS (usually one)."""
    root = os.path.join(bundle, "root")
    with open(os.path.join(bundle, "compile_commands.json")) as f:
        tus = json.load(f)
    with open(os.path.join(bundle, "toolchain.json")) as f:
        tools = json.load(f)
    groups = {}
    asm = []
    for e in tus:
        src = e["file"]
        ce = compdb_entry(e, root, tools[e.get("toolchain", 0)])
        if src.endswith((".s", ".S")):
            asm.append((root + e.get("preprocessed", src), ce))
            continue
        key = tuple(x for x in e["arguments"] if x in GROUP_FLAGS)
        g = groups.setdefault(key, {"flags": list(key), "sources": [], "entries": [], "notes": [],
                                    "compilers": []})
        g["sources"].append(root + src)
        g["entries"].append(ce)
        cc = compiler_name(tools[e.get("toolchain", 0)])
        if cc not in g["compilers"]:
            g["compilers"].append(cc)
    out = sorted(groups.values(), key=lambda g: -len(g["sources"]))
    # HWW_MAX_UNITS=N: at most N C units per cverif run (in source path order, so that a
    # directory's units stay together). For images whose units are each heavy for cverif's
    # memory (the SAMD51 device headers), where one run over all of them does not fit.
    n = int(os.environ.get("HWW_MAX_UNITS", "0") or 0)
    if n > 0:
        split = []
        for g in out:
            pairs = sorted(zip(g["sources"], g["entries"]))
            for k in range(0, len(pairs), n):
                split.append(dict(g, sources=[x for x, _ in pairs[k:k + n]],
                                  entries=[y for _, y in pairs[k:k + n]], notes=list(g["notes"])))
        out = split
    if out:
        out[0]["sources"] += [s for s, _ in asm]  # assembly is read as written: any group will do
        out[0]["entries"] += [ce for _, ce in asm]
    return out


def compiler_name(tool):
    """gcc-X.Y.Z or clang-X.Y.Z from the --version line toolchain.json records, else None."""
    v = tool.get("version", "")
    m = re.search(r"\b(\d+\.\d+\.\d+)\b", re.sub(r"^.*\)\s*", "", v)) or re.search(r"\b(\d+\.\d+\.\d+)\b", v)
    if not m:
        return None
    return ("clang-" if "clang" in v.lower() else "gcc-") + m.group(1)


def compiler_flag(g):
    """--compiler for the units with no debug record of their compiler, where one compiler
    (toolchain.json) built every unit of the group: an image that names several (BitBox02:
    GCC 15.2.1 and the 5.2.1 of a prebuilt library) otherwise leaves cverif to read such
    units both ways (`long` as `int` or not), and their functions "not_sure"."""
    c = g.get("compilers") or []
    if len(c) == 1 and c[0]:
        return ["--compiler", c[0]]
    return []


def hosted_flag(g):
    """-fhosted where no C unit of the group is built with -ffreestanding or -fno-builtin*
    (GCC then takes the C library's functions as its built-ins). An image without debug
    information records neither way, and cverif then checks such functions both ways and
    leaves those proved only as built-ins "not_sure" (Keycard Shell, Cypherock X1 with 0.2.9
    and 0.2.10). Where the image records it, the flag agrees with the record."""
    for e in g["entries"]:
        if e["file"].endswith((".s", ".S")):
            continue
        if any(x == "-ffreestanding" or x.startswith("-fno-builtin") for x in e["arguments"]):
            return []
    return ["-fhosted"]


def rust_args(bundle, outdir, tag):
    """cverif's Rust options for a bundle with Rust (BUNDLE/rust/rust.json, export_rust.py),
    none otherwise or with HWW_RUST=0. The absolute paths in Cargo's messages and metadata
    are moved under the bundle's root/ (written to OUTDIR/rust-TAG-*)."""
    rj = os.path.join(bundle, "rust", "rust.json")
    if os.environ.get("HWW_RUST", "1") == "0" or not os.path.exists(rj):
        return []
    with open(rj) as f:
        info = json.load(f)
    root = os.path.join(bundle, "root")

    def moved(text):
        for p in info.get("path_roots", []):
            for lead in ('"', "=", "file://"):
                text = text.replace(lead + p + "/", lead + root + p + "/")
        return text
    out = []
    for key, opt in (("messages", "--cargo-messages"), ("metadata", "--cargo-metadata")):
        if not info.get(key):
            continue
        with open(os.path.join(bundle, "rust", info[key])) as f:
            text = moved(f.read())
        dst = os.path.join(outdir, "rust-%s-%s" % (tag, info[key]))
        with open(dst, "w") as f:
            f.write(text)
        out += [opt, dst]
    if info.get("crate"):
        out += ["--cargo-crate", info["crate"]]
    if info.get("cfg"):
        out += ["--rust-cfg", os.path.join(bundle, "rust", info["cfg"])]
    return out


# cverif refusing its Rust input (exit 2 with one of these in the message): the group is run
# again without Rust, so that the C is still verified, and the refusal is reported.
RUST_INPUT_ERROR = re.compile(r"^cverif: .*(Cargo|cargo|Rust|rust)", re.M)


def limit_memory():
    """Cap cverif's memory (HWW_MEM_GB, default 96): a run that grows past it fails on its own
    instead of the kernel's out-of-memory killer taking it, or another run, at random."""
    import resource
    gb = int(os.environ.get("HWW_MEM_GB", "96") or 0)
    if gb > 0:
        resource.setrlimit(resource.RLIMIT_DATA, (gb << 30, gb << 30))


def run_group(i, g, a, image, outdir):
    jsonf = os.path.join(outdir, "group%d.json" % i)
    if g.get("elf") or image.get("elf"):
        # The rebuilt ELF with the published bytes transplanted in (fwimage.py transplant).
        cmd = [a.cverif, g.get("elf") or image["elf"]]
    else:
        cmd = [a.cverif, image["code"], "--base", "%x" % image["code_addr"]]
    cmd += ["--symbols", os.path.join(g.get("bundle") or os.path.join(a.run, "build", "bundle"), "link.map"),
           "--json", jsonf, "-j", str(a.jobs)]
    if image.get("cpu"):
        cmd += ["--cpu", image["cpu"]]
    if image.get("fpu"):
        cmd += ["--fpu", image["fpu"]]
    gb = int(os.environ.get("HWW_MEM_GB", "96") or 0)
    if gb > 0:
        # cverif's own limit, under the hard one (limit_memory): it gives a function up
        # (BOUNDED, out of memory) as memory runs short, best effort. Left at the hard limit,
        # an allocation can fail first and the run ends with no report (Classic 1S, 0.2.8).
        cmd += ["--memory-limit", "%dG" % (gb * 7 // 8)]
    if os.environ.get("HWW_WORK_LIMIT"):
        cmd += ["--work-limit", os.environ["HWW_WORK_LIMIT"]]
    # cverif's per-function wall-clock safety net (300 s by default) ends functions before
    # their work limit when the machine is loaded (64 jobs): results then depend on the load.
    # A wider net leaves the decision to --work-limit, which gives the same result anywhere.
    cmd += ["--time-limit", os.environ.get("HWW_TIME_LIMIT", "1800")]
    timeout = os.environ.get("HWW_TIMEOUT", "1800")
    if timeout not in ("", "0"):
        cmd += ["--timeout", timeout]
    ctnm = os.path.join(outdir, "group%d.ct.nm" % i)
    if os.path.exists(ctnm):
        # constant-time marks (ct/*.ct, see ct.py), alongside the ELF's own symbols
        cmd += ["--symbols", ctnm]
    if os.environ.get("HWW_CACHE"):
        # cverif --cache: per-function results kept as they finish, so an interrupted run
        # resumes (a result is reused only if nothing a proof depends on changed)
        cmd += ["--cache", os.environ["HWW_CACHE"]]
    compdb = os.path.join(outdir, "group%d.compdb.json" % i)
    with open(compdb, "w") as f:
        json.dump(g["entries"], f, indent=1)
    cmd += a.extra + g["flags"] + g.get("rust", []) + hosted_flag(g) + compiler_flag(g) + ["--compile-commands", compdb]
    cmdf = os.path.join(outdir, "group%d.cmd" % i)
    if a.keep and os.path.exists(jsonf) and os.path.exists(cmdf):
        # cverif's results don't depend on -j: a finished run of the same command is kept
        def no_j(c):
            return [x for k, x in enumerate(c) if x != "-j" and (k == 0 or c[k - 1] != "-j")]
        with open(cmdf) as f:
            old = f.read().split("\0")
        if no_j(old) == no_j(cmd):
            exitf = os.path.join(outdir, "group%d.exit" % i)
            rc = int(open(exitf).read()) if os.path.exists(exitf) else 0
            print("verify: group %d (%d sources): kept the earlier run" % (i, len(g["sources"])), file=sys.stderr)
            return {"group": i, "exit": rc, "seconds": None, "sources": len(g["sources"]),
                    "json": jsonf, "part": g.get("part"), "kept": True}
    if os.path.exists(jsonf):
        os.remove(jsonf)
    with open(cmdf, "w") as f:
        f.write("\0".join(cmd))
    t0 = time.time()
    # cverif --progress: a line as each function starts and ends, so that a run that hangs
    # shows which functions are running (not in groupN.cmd: no effect on the results)
    progress = ["--progress", os.path.join(outdir, "group%d.progress.jsonl" % i)]
    with open(os.path.join(outdir, "group%d.txt" % i), "w") as out, \
            open(os.path.join(outdir, "group%d.err" % i), "w") as err:
        rc = subprocess.call(cmd[:1] + progress + cmd[1:], stdout=out, stderr=err,
                             preexec_fn=limit_memory)
    dt = time.time() - t0
    with open(os.path.join(outdir, "group%d.exit" % i), "w") as f:
        f.write("%d\n" % rc)
    print("verify: group %d (%d sources): exit %d in %.0f s" % (i, len(g["sources"]), rc, dt),
          file=sys.stderr)
    return {"group": i, "exit": rc, "seconds": round(dt, 1), "sources": len(g["sources"]),
            "json": jsonf if os.path.exists(jsonf) else None, "part": g.get("part")}


def merge_ranges(ranges):
    ranges = sorted(ranges)
    out = []
    for s, e in ranges:
        if out and s <= out[-1][1]:
            out[-1][1] = max(out[-1][1], e)
        else:
            out.append([s, e])
    return out


def text_definers(bundle):
    """Address -> the object file whose .text.<name> section the link map puts there."""
    out = {}
    path = os.path.join(bundle or "", "link.map")
    if not bundle or not os.path.exists(path):
        return out
    pending = None
    with open(path, errors="replace") as f:
        for line in f:
            m = re.match(r"^ \.text\.(\S+)\s*(0x[0-9a-f]+\s+0x[0-9a-f]+\s+(\S+))?\s*$", line)
            if m:
                pending = None if m.group(2) else True
                if m.group(2):
                    a, _, obj = m.group(2).split(None, 2)
                    out[int(a, 16)] = obj
                continue
            if pending:
                m = re.match(r"^\s+(0x[0-9a-f]+)\s+0x[0-9a-f]+\s+(\S+)\s*$", line)
                if m:
                    out[int(m.group(1), 16)] = m.group(2)
                pending = None
    return out


def unit_key(path):
    """The last directory and the stem of a source or object path (`lib.a(x.o)` -> x).
    CMake names objects after the whole source name (`x.c.obj`, `x.S.o`): that is x too."""
    def stem(b):
        b = os.path.splitext(b)[0]
        r, e = os.path.splitext(b)
        return r if e in (".c", ".S", ".s", ".cc", ".cpp", ".cxx") else b
    m = re.search(r"\(([^()]+)\)$", path)
    if m:
        return (None, stem(os.path.basename(m.group(1))))
    d, b = os.path.split(os.path.normpath(path))
    # A bare object name (`fault_entry.o` in a link map) says no directory: like an archive member.
    return (os.path.basename(d) or None, stem(b))


def defines(group, obj):
    k = unit_key(obj)
    return any(unit_key(s) == k or (k[0] is None and unit_key(s)[1] == k[1])
               for s in group.get("sources", []))


def merge(runs, groups, bundle=None):
    functions = {}
    proved = []
    counted = []
    data_issues = []
    data_compared = 0
    per_group = []
    # A static function is local to its unit: two units may each have one of the same name,
    # and a group that has only the other's source (one inlined everywhere, so with no symbol
    # of its own) compares it with the symbol that exists. When the link map says which unit
    # defines the code at an address, the result of the group holding that unit is the one.
    definers = {}
    for g in groups:
        b = g.get("bundle") or bundle
        if b not in definers:
            definers[b] = text_definers(b)
    for r, g in zip(runs, groups):
        if not r["json"]:
            per_group.append(dict(r, error=True))
            continue
        with open(r["json"]) as f:
            rep = json.load(f)
        bc = rep.get("binary_coverage", {})
        for rg in bc.get("ranges", []):
            if rg.get("state") == "padding":
                continue
            counted.append((rg["start"], rg["end"]))
            if rg.get("state") == "proved":
                proved.append((rg["start"], rg["end"]))
        d = rep.get("data", {})
        data_compared = max(data_compared, d.get("compared", 0))
        data_issues += d.get("issues", [])
        for fn in rep.get("functions", []):
            key = "%s@%x" % (fn["name"], fn["address"])
            prev = functions.get(key)
            fn = dict(fn, group=r["group"])
            obj = definers.get(g.get("bundle") or bundle, {}).get(fn["address"])
            fn_here = obj is not None and defines(g, obj)
            if prev is not None and obj is not None and prev.get("defined_here") != fn_here:
                # exactly one of the two groups holds the defining unit
                keep, other = (fn, prev) if fn_here else (prev, fn)
                note = {"group": other["group"], "status": other["status"],
                        "not_defining_unit": True}
                keep.setdefault("other_groups", []).extend(other.pop("other_groups", []) + [note])
                functions[key] = keep
                continue
            fn["defined_here"] = fn_here
            if prev is None:
                functions[key] = fn
            elif prev["status"] != fn["status"]:
                prev.setdefault("other_groups", []).append({"group": r["group"], "status": fn["status"]})
                if STATUS_ORDER.index(fn["status"]) < STATUS_ORDER.index(prev["status"]):
                    fn["other_groups"] = prev.pop("other_groups")
                    functions[key] = fn
        src = rep.get("source", {})
        per_group.append(dict(r, verdict=rep.get("verdict"), score=rep.get("score"),
                              binary_proved=bc.get("proved"), binary_total=bc.get("total"),
                              source=src if isinstance(src, dict) else None,
                              flags=[x for x in g["flags"] if not x.startswith("-I")],
                              notes=g["notes"]))
    proved_u = merge_ranges(proved)
    counted_u = merge_ranges(counted)
    nproved = sum(e - s for s, e in proved_u)
    ntotal = sum(e - s for s, e in counted_u)
    counts = {}
    ct_counts = {}
    ct_funcs = []
    for fn in functions.values():
        counts[fn["status"]] = counts.get(fn["status"], 0) + 1
        c = fn.get("constant_time")
        if c:
            ct_counts[c.get("claim")] = ct_counts.get(c.get("claim"), 0) + 1
            ct_funcs.append({"name": fn["name"], "address": fn["address"], "status": fn["status"],
                             "claim": c.get("claim"), "note": c.get("note"),
                             "checked_for": c.get("checked_for"), "violation": c.get("violation"),
                             "rests_on": c.get("rests_on")})
    return {
        "constant_time": {"counts": ct_counts, "functions": ct_funcs},
        "functions": sorted(functions.values(), key=lambda f: f["address"]),
        "function_counts": counts,
        "binary_proved_bytes": nproved,
        "binary_counted_bytes": ntotal,
        "binary_coverage": (100.0 * nproved / ntotal) if ntotal else None,
        "proved_ranges": proved_u,
        "data_compared": data_compared,
        "data_issues": data_issues,
        "groups": per_group,
    }


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--run", required=True)
    ap.add_argument("--cverif", required=True)
    ap.add_argument("--jobs", type=int, default=os.cpu_count())
    ap.add_argument("--group", type=int, action="append", help="run only these groups")
    ap.add_argument("--extra", action="append", default=[], help="extra cverif argument")
    ap.add_argument("--keep", action="store_true",
                    help="keep the result of a group already run with the same command (any -j)")
    a = ap.parse_args()
    a.cverif = os.path.abspath(a.cverif)
    a.run = os.path.abspath(a.run)

    with open(os.path.join(a.run, "extract", "image.json")) as f:
        img = json.load(f)
    image = {"code": os.path.join(a.run, "extract", "code.bin"), "code_addr": img["code_addr"],
             "cpu": img.get("cpu"), "fpu": img.get("fpu"),
             "elf": os.path.join(a.run, "extract", img["elf"]) if img.get("elf") else None}
    if image["elf"]:
        # The ELF's build attributes say the architecture (ARMv7E-M) but not the core, whose
        # instruction timings (UMULL: early termination on the Cortex-M3, one cycle on the M4,
        # unspecified on the M7) the constant-time check depends on: pass the target's core.
        image["fpu"] = None
    groups = []
    for p in img.get("parts") or [{"bundle": "bundle"}]:
        bundle = os.path.join(a.run, "build", p["bundle"])
        outdir = os.path.join(a.run, "verify")
        os.makedirs(outdir, exist_ok=True)
        for k, g in enumerate(groups_of(bundle)):
            if p.get("name"):
                g.update(part=p["name"], bundle=bundle, elf=os.path.join(a.run, "extract", p["elf"]))
            if k == 0:
                # Rust (when the bundle has it) goes with the part's first group, as assembly
                rust = rust_args(bundle, outdir, p["bundle"])
                if rust:
                    g["rust"] = rust
            groups.append(g)
    outdir = os.path.join(a.run, "verify")
    os.makedirs(outdir, exist_ok=True)
    # Files of groups an earlier run had and this one hasn't (the units were grouped otherwise):
    # the report would take their warnings and results for this run's.
    for n in os.listdir(outdir):
        m = re.match(r"group(\d+)\.", n)
        if m and int(m.group(1)) >= len(groups):
            os.remove(os.path.join(outdir, n))
    with open(os.path.join(outdir, "groups.json"), "w") as f:
        json.dump([{k: v for k, v in g.items() if k != "entries"} for g in groups], f, indent=1)
    print("verify: %d translation units in %d flag groups"
          % (sum(len(g["sources"]) for g in groups), len(groups)), file=sys.stderr)
    specs = [x for x in re.split(r"[\s,]+", os.environ.get("HWW_CT_SPECS", "")) if x]
    entries, drop, ctreport = [], [], None
    root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    if specs:
        entries = ctmarks.load_specs(specs, root)
    ctreport = ctmarks.marks_for_groups(entries, groups, a.run, outdir, drop)
    runs = []
    for i, g in enumerate(groups):
        if a.group and i not in a.group:
            continue
        while True:
            r = run_group(i, g, a, image, outdir)
            bad = None
            err = ""
            if r["exit"] == 2:
                with open(os.path.join(outdir, "group%d.err" % i)) as f:
                    err = f.read()
                bad = ctmarks.bad_mark(err)
                rerr = RUST_INPUT_ERROR.search(err)
                if not bad and g.get("rust") and rerr:
                    # cverif refused the Rust input: verify the C without it, and say so
                    line = err[rerr.start():].splitlines()[0]
                    print("verify: group %d: cverif refused the Rust input (%s); running it without Rust"
                          % (i, line), file=sys.stderr)
                    g["rust_error"] = line
                    g["rust_refused"] = g.pop("rust")
                    continue
            if not bad or any(d["name"] == bad[0] and d.get("group") == i for d in drop):
                break
            # A mark the source or image contradicts (a parameter the function doesn't have):
            # drop it, say so in the report, and run the group again.
            print("verify: group %d: dropping the constant-time mark of %s: %s" % ((i,) + bad), file=sys.stderr)
            drop.append({"name": bad[0], "error": bad[1], "group": i})
            # Marks in units cverif skipped (a parse error) would each fail the same way, one
            # run at a time: drop them all now.
            skipped = set(re.findall(r"warning: skipping (\S+?): ", err))
            for m in (ctreport or {}).get("marked", []):
                if m.get("group") == i and m["name"] not in {d["name"] for d in drop if d.get("group") == i} and \
                        any(s.endswith(m.get("source") or "\0") for s in skipped):
                    print("verify: dropping the constant-time mark of %s: its unit %s was skipped"
                          % (m["name"], m["source"]), file=sys.stderr)
                    drop.append({"name": m["name"], "error": "unit skipped by cverif: %s" % m["source"], "group": i})
            ctreport = ctmarks.marks_for_groups(entries, groups, a.run, outdir, drop)
        runs.append(r)
    ctreport["specs"] = specs
    with open(os.path.join(outdir, "ct-marks.json"), "w") as f:
        json.dump(ctreport, f, indent=1)
    sel = [g for i, g in enumerate(groups) if not a.group or i in a.group]
    merged = merge(runs, sel, os.path.join(a.run, "build", "bundle"))
    if any(g.get("rust") or g.get("rust_refused") for g in sel):
        merged["rust"] = [{"group": groups.index(g), "verified": bool(g.get("rust")),
                           "error": g.get("rust_error")}
                          for g in sel if g.get("rust") or g.get("rust_refused")]
    # What ran, so a result says which cverif proved it (and stale results can be found).
    ver = subprocess.run([a.cverif, "--version"], capture_output=True, text=True).stdout.split()
    merged["cverif"] = {"version": ver[-1] if ver else None,
                        "work_limit": os.environ.get("HWW_WORK_LIMIT") or "default",
                        "timeout": os.environ.get("HWW_TIMEOUT", "1800") or "0"}
    with open(os.path.join(outdir, "merged.json"), "w") as f:
        json.dump(merged, f, indent=1)
    c = merged["function_counts"]
    print("verify: functions %s; binary coverage %s" % (
        ", ".join("%d %s" % (v, k) for k, v in sorted(c.items())),
        "%.1f%%" % merged["binary_coverage"] if merged["binary_coverage"] is not None else "n/a"),
        file=sys.stderr)
    if any(r["exit"] >= 2 or r["exit"] < 0 for r in runs):
        # a run that failed or was killed (out of memory: -9) did not verify its units: the
        # result would silently leave them out
        sys.exit(2)


if __name__ == "__main__":
    main()
