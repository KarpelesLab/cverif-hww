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

cverif takes one set of -I/-D for all its sources, while a firmware build gives some
translation units flags of their own. The units are therefore grouped by the flags that
change how a source reads (-I, -D, -U, -include, and the few -f options cverif knows), and
cverif runs once per group on the same image and symbol table. Each run proves the
functions whose source it was given; the results are merged in RUN/verify/merged.json.

Environment: HWW_WORK_LIMIT (cverif --work-limit), HWW_TIMEOUT (--timeout, per group;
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

# cverif takes the C standard from the image's records, one for the whole image; a unit built
# with its own -std is read with that standard through -D__STDC_VERSION__ (-D overrides).
STD_VERSION = {"c99": "199901L", "gnu99": "199901L", "c9x": "199901L", "gnu9x": "199901L",
               "c11": "201112L", "gnu11": "201112L", "c1x": "201112L", "gnu1x": "201112L",
               "c17": "201710L", "gnu17": "201710L", "c18": "201710L", "gnu18": "201710L",
               "c2x": "202311L", "gnu2x": "202311L", "c23": "202311L", "gnu23": "202311L"}
CVERIF_F_FLAGS = {"-fshort-enums", "-fno-short-enums", "-fno-strict-aliasing", "-ffreestanding", "-fhosted"}
ARMV8M_CPUS = {"cortex-m23", "cortex-m33", "cortex-m35p", "cortex-m52", "cortex-m55", "cortex-m85", "star-mc1"}
STATUS_ORDER = ["mismatch", "ct-violation", "proved", "bounded", "inconclusive", "unsupported"]


def norm_flags(entry, root, toolchain):
    d = entry["directory"]
    a = entry["arguments"][1:]
    flags = []
    notes = []

    def path(p):
        p = os.path.normpath(os.path.join(d, p))
        return root + p

    i = 0
    while i < len(a):
        x = a[i]
        nxt = a[i + 1] if i + 1 < len(a) else None
        if x in ("-I", "-isystem", "-iquote", "-idirafter"):
            flags.append("-I" + path(nxt))
            i += 2
            continue
        if x.startswith("-I") and len(x) > 2:
            flags.append("-I" + path(x[2:]))
        elif x in ("-D", "-U"):
            flags.append(x + nxt)
            i += 2
            continue
        elif x.startswith(("-D", "-U")) and len(x) > 2:
            flags.append(x)
        elif x in ("-include", "-imacros"):
            if x == "-imacros":
                notes.append("-imacros %s read as -include" % nxt)
            flags += ["-include", path(nxt)]
            i += 2
            continue
        elif x in CVERIF_F_FLAGS:
            flags.append(x)
        elif x == "-mcmse":
            # GCC predefines __ARM_FEATURE_CMSE as 3 with -mcmse (1 without it on ARMv8-M);
            # cverif takes no -m options, and the STM32 headers pick the secure peripheral
            # aliases and secure-only code on this macro.
            flags.append("-D__ARM_FEATURE_CMSE=3")
        elif x.startswith("-std=") and x[5:] in STD_VERSION:
            std = "-D__STDC_VERSION__=" + STD_VERSION[x[5:]]
            flags = [f for f in flags if not f.startswith("-D__STDC_VERSION__=")] + [std]
        i += 1
    # GCC predefines __ARM_FEATURE_CMSE as 1 on every ARMv8-M core (3 with -mcmse, above);
    # cverif predefines nothing, and code tests it (Trezor's system_fault_t has sfsr/sfar
    # only under it).
    cpu = next((x.split("=", 1)[1] for x in a if x.startswith(("-mcpu=", "-march="))), "")
    if not any(f.startswith("-D__ARM_FEATURE_CMSE=") for f in flags) and \
            (cpu.split("+")[0] in ARMV8M_CPUS or cpu.startswith("armv8-m") or cpu.startswith("armv8.1-m")):
        flags.append("-D__ARM_FEATURE_CMSE=1")
    for inc in toolchain.get("include_dirs", []):
        flags.append("-I" + root + inc)
    if toolchain.get("fortify_source"):
        flags.append("-D_FORTIFY_SOURCE=" + toolchain["fortify_source"])
    return flags, notes


def groups_of(bundle):
    root = os.path.join(bundle, "root")
    with open(os.path.join(bundle, "compile_commands.json")) as f:
        tus = json.load(f)
    with open(os.path.join(bundle, "toolchain.json")) as f:
        tools = json.load(f)
    groups = {}
    asm = []
    for e in tus:
        src = e["file"]
        if src.endswith((".s", ".S")):
            asm.append(root + e.get("preprocessed", src))
            continue
        flags, notes = norm_flags(e, root, tools[e.get("toolchain", 0)])
        g = groups.setdefault(tuple(flags), {"flags": flags, "sources": [], "notes": []})
        g["sources"].append(root + src)
        g["notes"] += notes
    out = sorted(groups.values(), key=lambda g: -len(g["sources"]))
    if out:
        out[0]["sources"] += asm  # assembly is read as written: any group will do
    return out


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
    if os.environ.get("HWW_WORK_LIMIT"):
        cmd += ["--work-limit", os.environ["HWW_WORK_LIMIT"]]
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
    cmd += a.extra + g["flags"] + g["sources"]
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
    with open(os.path.join(outdir, "group%d.txt" % i), "w") as out, \
            open(os.path.join(outdir, "group%d.err" % i), "w") as err:
        rc = subprocess.call(cmd, stdout=out, stderr=err)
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
    """The last directory and the stem of a source or object path (`lib.a(x.o)` -> x)."""
    m = re.search(r"\(([^()]+)\)$", path)
    if m:
        return (None, os.path.splitext(os.path.basename(m.group(1)))[0])
    d, b = os.path.split(os.path.normpath(path))
    return (os.path.basename(d), os.path.splitext(b)[0])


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
        for g in groups_of(bundle):
            if p.get("name"):
                g.update(part=p["name"], bundle=bundle, elf=os.path.join(a.run, "extract", p["elf"]))
            groups.append(g)
    outdir = os.path.join(a.run, "verify")
    os.makedirs(outdir, exist_ok=True)
    with open(os.path.join(outdir, "groups.json"), "w") as f:
        json.dump(groups, f, indent=1)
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
    if any(r["exit"] >= 2 for r in runs):
        sys.exit(2)


if __name__ == "__main__":
    main()
