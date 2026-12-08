"""Write the published result of one run, and refresh the results index.

    report.py --run RUN --out RESULTS/<target>/<version> --target T --version V

Writes into the output directory:
  summary.json    the facts of every step, machine-readable
  README.md       the same for people
  functions.tsv   every binary function cverif looked at: address, size, name, status, detail
  sources.tsv     sha256 and path of every file of the source bundle (paths as in the build)
  cverif/         cverif's text report of each flag group, and the flags of each group
The findings of a result are findings.json in that directory (docs/findings.md: the
triage of each mismatch, reproducibility, integrity, ...), kept across runs; a hand-written
findings.md next to it, for longer analysis, is kept and linked.
Then rewrites RESULTS/README.md, the index of all results.
"""

import argparse
import datetime
import glob
import json
import os
import re
import shutil
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import findings  # noqa: E402


def load(path, default=None):
    try:
        with open(path) as f:
            return json.load(f)
    except FileNotFoundError:
        return default


def pin(root):
    out = {}
    with open(os.path.join(root, "tools", "cverif.pin")) as f:
        for line in f:
            m = re.match(r"^(\w+)=(\S+)", line)
            if m:
                out[m.group(1)] = m.group(2)
    return out


# Where vendor builds put the tree: Trezor's snapshot images, and the older build-docker.sh
# (OneKey's forks), which clones it to /tmp/trezor-firmware.
BUILD_ROOT = r"(?:reproducible-build/[^/]+|tmp/trezor-firmware)/"


def strip_root(p):
    return re.sub(r"^/" + BUILD_ROOT, "", p)


def pct(a, b):
    return "%.1f%%" % (100.0 * a / b) if b else "n/a"


def bundles_of(run):
    img = load(os.path.join(run, "extract", "image.json"), {})
    return [os.path.join(run, "build", p.get("bundle", "bundle")) for p in img.get("parts") or [{}]]


def summarise(a, root):
    run = a.run
    pub = load(os.path.join(run, "published", "published.json"), {})
    src = load(os.path.join(run, "source.json"), {})
    img = load(os.path.join(run, "extract", "image.json"), {})
    # An image linked from several ELF files has one bundle per part (image.json "parts").
    links, tools, tus = [], [], []
    for b in bundles_of(run):
        links.append(load(os.path.join(b, "link.json"), {}))
        tools += [t for t in load(os.path.join(b, "toolchain.json"), []) if t not in tools]
        tus += load(os.path.join(b, "compile_commands.json"), [])
    link = {"relink_identical": links[0].get("relink_identical") if links else None,
            "map_from_build": all(l.get("map_from_build") for l in links) if links else False,
            "inputs_without_source": sorted({x for l in links for x in l.get("inputs_without_source", [])})}
    composition = load(os.path.join(run, "extract", "composition.json"))
    merged = load(os.path.join(run, "verify", "merged.json"), {})
    groups = load(os.path.join(run, "verify", "groups.json"), [])
    p = pin(root)

    src_proved = src_total = 0
    for g in merged.get("groups", []):
        s = g.get("source") or {}
        src_proved += s.get("proved", 0)
        src_total += s.get("total", 0)
    fns = merged.get("functions", [])
    mism = [f for f in fns if f["status"] == "mismatch"]
    transplant = img.get("transplant", {})
    return {
        "target": a.target,
        "version": a.version,
        # the day the verification ran (a report made again later keeps it)
        "date": (datetime.date.fromtimestamp(os.path.getmtime(os.path.join(run, "verify", "merged.json")))
                 if os.path.exists(os.path.join(run, "verify", "merged.json")) else datetime.date.today()).isoformat(),
        "published": pub,
        "source": src,
        "image": {k: img.get(k) for k in ("format", "version", "header_addr", "code_addr", "code_len",
                                          "signed", "image_sha256", "unsigned_sha256", "code_sha256",
                                          "rebuild_identical", "rebuild_sha256", "cpu",
                                          "fingerprint", "fingerprint_matches_vendor")},
        "parts": [{"name": p.get("name"), "elf": p.get("elf")} for p in img.get("parts", [])],
        "composition": composition,
        "header_hashes_ok": all(c["ok"] for c in img.get("chunk_hashes", [])) if img.get("chunk_hashes") else None,
        "transplant": {
            "sections": transplant.get("sections", []),
            "uncovered": transplant.get("uncovered", []),
        },
        "build": {
            "relink_identical": link.get("relink_identical"),
            "map_from_build": link.get("map_from_build"),
            "translation_units": len(tus),
            "inputs_without_source": len(link.get("inputs_without_source", [])),
            "toolchains": [t.get("version") for t in tools],
        },
        # As recorded by the verify step; older runs predate that record: the pin then.
        "cverif": merged.get("cverif") or {"version": p.get("CVERIF_VERSION"),
                                            "work_limit": os.environ.get("HWW_WORK_LIMIT") or "default"},
        "verify": {
            "groups": len(groups),
            "function_counts": merged.get("function_counts", {}),
            "functions": len(fns),
            "binary_proved_bytes": merged.get("binary_proved_bytes"),
            "binary_counted_bytes": merged.get("binary_counted_bytes"),
            "binary_coverage": merged.get("binary_coverage"),
            "source_proved": src_proved,
            "source_total": src_total,
            "data_compared": merged.get("data_compared"),
            "data_issues": len(merged.get("data_issues", [])),
            "mismatches": [{"name": f["name"], "address": "%#x" % f["address"], "detail": f.get("detail", "")}
                           for f in mism],
            "constant_time": constant_time(run, merged),
            "skipped_units": skipped_units(run),
        },
    }


def skipped_units(run):
    """The units cverif could not read (its warnings), so a result says what it leaves out."""
    out = []
    vdir = os.path.join(run, "verify")
    for n in sorted(os.listdir(vdir)) if os.path.isdir(vdir) else []:
        if not re.match(r"group\d+\.err$", n):
            continue
        with open(os.path.join(vdir, n), errors="replace") as f:
            for line in f:
                m = re.match(r"cverif: warning: skipping (\S+?): (.*)$", line.rstrip()) or \
                    re.match(r"cverif: warning: (\S+?): (.*; its routines are not verified)$", line.rstrip())
                if not m:
                    continue
                unit = re.sub(r"^.*?/build/[^/]+/root/", "/", m.group(1))
                reason = re.sub(r"\S*/build/[^/]+/root/", "/", m.group(2))
                if not any(u["unit"] == unit for u in out):
                    out.append({"unit": unit, "reason": reason})
    return out


def constant_time(run, merged):
    """Constant-time results: what was marked (ct-marks.json) and what cverif found."""
    marks = load(os.path.join(run, "verify", "ct-marks.json"), {}) or {}
    ct = merged.get("constant_time") or {}
    if not marks.get("specs") and not ct.get("functions"):
        return None
    return {
        "specs": marks.get("specs", []),
        "marked": [{"name": m["name"], "mark": m["mark"], "spec": m["spec"], "why": m.get("why", "")}
                   for m in marks.get("marked", [])],
        "absent": sorted({m["name"] for m in marks.get("absent", [])}),
        "dropped": marks.get("dropped", []),
        "counts": ct.get("counts", {}),
        "functions": [{"name": f["name"], "address": "%#x" % f["address"], "claim": f.get("claim"),
                       "note": f.get("note"), "checked_for": f.get("checked_for"),
                       "violation": f.get("violation")} for f in ct.get("functions", [])],
    }


def readme(s, has_findings, tri=None):
    v = s["verify"]
    pub = s["published"]
    src = s["source"]
    img = s["image"]
    c = v["function_counts"]
    L = []
    L.append("# %s %s" % (s["target"], s["version"]))
    L.append("")
    L.append("Verified on %s with cverif %s." % (s["date"], s["cverif"].get("version") or "?"))
    L.append("")
    L.append("## Result")
    L.append("")
    L.append("| | |")
    L.append("|---|---|")
    L.append("| functions | %s |" % ", ".join("%d %s" % (c[k], k) for k in
                                                ("proved", "bounded", "mismatch", "inconclusive", "unsupported") if c.get(k)))
    if v["binary_counted_bytes"]:
        L.append("| code bytes proved | %d of %d (%s) |" % (v["binary_proved_bytes"], v["binary_counted_bytes"],
                                                           pct(v["binary_proved_bytes"], v["binary_counted_bytes"])))
    if v["source_total"]:
        L.append("| source statements and branches proved | %d of %d (%s) |" % (
            v["source_proved"], v["source_total"], pct(v["source_proved"], v["source_total"])))
    L.append("| initialised data | %s objects compared, %d differ |" % (v["data_compared"], v["data_issues"]))
    skipped = v.get("skipped_units") or []
    if skipped:
        L.append("| source files cverif could not read | %d (their functions are not verified; listed below) |" % len(skipped))
    L.append("")
    if skipped:
        L.append("### Source files not read")
        L.append("")
        for u in skipped:
            L.append("- `%s`: %s" % (u["unit"], u["reason"]))
        L.append("")
    if v["mismatches"]:
        L.append("### Mismatches")
        L.append("")
        L.append("Each is triaged in [findings.json](findings.json): a real difference, a construct C "
                 "leaves open, or a cverif false alarm." + (" Analysis: [findings.md](findings.md)." if has_findings else ""))
        L.append("")
        if tri:
            L.append("Verdicts: " + ", ".join("%d %s" % (n, k) for k, n in sorted(tri["verdicts"].items())) + ".")
            L.append("")
        verdict = {m["name"]: m for m in (tri or {}).get("mismatches", [])}
        for m in v["mismatches"]:
            t = verdict.get(m["name"])
            L.append("- `%s` at %s: %s%s" % (m["name"], m["address"], m["detail"],
                                           " (**%s**, %s)" % (t["verdict"], t["finding"]) if t and t["finding"]
                                           else " (**untriaged**)"))
        L.append("")
    elif has_findings:
        L.append("See [findings.md](findings.md).")
        L.append("")
    ct = v.get("constant_time")
    if ct:
        L.append("## Constant time")
        L.append("")
        L.append("Functions marked constant time by the specs %s (%d marks placed; %d names absent from this image): "
                 "cverif checks that their machine code's timing does not depend on the marked secrets, nor does "
                 "that of every helper they pass secrets to." % (
                     ", ".join("`ct/%s.ct`" % x for x in ct["specs"]), len(ct["marked"]), len(ct["absent"])))
        L.append("")
        if ct["counts"]:
            L.append("Claims: " + ", ".join("%d %s" % (n, k) for k, n in sorted(ct["counts"].items())) + ".")
            L.append("")
        cv = {m["name"]: m for m in (tri or {}).get("ct_violations", [])}
        for f in ct["functions"]:
            if f["claim"] == "violation":
                t = cv.get(f["name"])
                viol = f.get("violation") or {}
                L.append("- `%s`: %s%s%s" % (f["name"], viol.get("reason", f.get("note") or ""),
                                           " (%s:%s)" % (viol.get("file"), viol.get("line")) if viol.get("file") else "",
                                           " (**%s**, %s)" % (t["verdict"], t["finding"]) if t and t["finding"] else " (**untriaged**)"))
        for d in ct["dropped"]:
            L.append("- mark dropped: `%s`: %s" % (d["name"], d.get("error", "")))
        L.append("")
    L.append("## Chain of evidence")
    L.append("")
    L.append("| step | fact |")
    L.append("|---|---|")
    L.append("| fetch | `%s`, sha256 `%s` |" % (pub.get("url", "?"), pub.get("sha256", "?")))
    if img.get("fingerprint_matches_vendor") is not None:
        L.append("| fingerprint | the header's fingerprint `%s` %s the one the vendor's release metadata gives |" % (
            img.get("fingerprint"), "is" if img["fingerprint_matches_vendor"] else "**is not**"))
    if s["header_hashes_ok"] is not None:
        L.append("| header | the signed header's code hashes %s the code |" % (
            "match" if s["header_hashes_ok"] else "**do not match**"))
    L.append("| source | %s, tag `%s`, commit `%s`%s |" % (
        src.get("repo", "?"), src.get("tag", "?"), src.get("commit", "?"),
        " (the commit the vendor's release metadata names)" if pub.get("source_commit") == src.get("commit") else ""))
    if img.get("rebuild_identical") is not None:
        L.append("| build | the vendor's reproducible build %s the published image, signatures zeroed (sha256 `%s`) |" % (
            "**reproduces**" if img["rebuild_identical"] else "**does not reproduce**", img.get("rebuild_sha256")))
    b = s["build"]
    if b.get("map_from_build"):
        L.append("| bundle | %d translation units linked into the firmware%s (from the link map the build wrote); %d linked inputs without C source (Rust, toolchain libraries, embedded binaries) |" % (
            b["translation_units"], " (parts: %s)" % ", ".join(p["name"] for p in s.get("parts", [])) if s.get("parts") else "",
            b["inputs_without_source"]))
    else:
        L.append("| bundle | %d translation units linked into the firmware; relink with a map %s; %d linked inputs without source (toolchain libraries) |" % (
            b["translation_units"], "identical" if b["relink_identical"] else "**not identical**", b["inputs_without_source"]))
    L.append("| toolchain | %s |" % "; ".join(b["toolchains"]))
    gaps = [g for g in s["transplant"]["uncovered"]]
    L.append("| extract | code at %s, %s bytes; every published byte is in a section of the ELF verified%s |" % (
        "%#x" % img["code_addr"] if img.get("code_addr") is not None else "?", img.get("code_len"),
        "" if not gaps else " (except %d bytes of erased flash)" % sum(g["size"] for g in gaps)))
    L.append("| verify | cverif on the published bytes, %d flag group(s); see [functions.tsv](functions.tsv) and [cverif/](cverif/) |" % v["groups"])
    L.append("")
    L.append("Source files verified against: [sources.tsv](sources.tsv) (sha256 of each file the compiler read).")
    L.append("")
    comp = s.get("composition")
    if comp:
        L.append("## What the image is made of")
        L.append("")
        L.append("Bytes of the image by origin, from the link map%s. cverif verifies C and assembly code; "
                 "the rest is out of its scope and counts as unverified." % ("s" if s.get("parts") else ""))
        L.append("")
        kinds = sorted({k for v in comp["by_origin"].values() for k in v})
        L.append("| origin | " + " | ".join(kinds) + " | total | share |")
        L.append("|---|" + "---:|" * (len(kinds) + 2))
        tot = comp["total_bytes"]
        for o, v in sorted(comp["by_origin"].items(), key=lambda x: -sum(x[1].values())):
            t = sum(v.values())
            L.append("| %s | %s | %d | %s |" % (o, " | ".join(str(v.get(k, 0)) for k in kinds), t, pct(t, tot)))
        L.append("| total | %s | %d | |" % (" | ".join("" for _ in kinds), tot))
        L.append("")
        if comp.get("embedded"):
            L.append("Binaries embedded in the image (the published bytes):")
            L.append("")
            for e in comp["embedded"]:
                d = e.get("deflated") or e
                L.append("- `%s` at %#x, %d bytes, sha256 `%s`%s%s" % (
                    e["section"], e["addr"], e["size"], e["sha256"],
                    "; raw deflate of %d bytes, sha256 `%s`" % (d["size"], d["sha256"]) if e.get("deflated") else "",
                    "; a `%s` image%s" % (d["magic"], " version " + d["version"] if d.get("version") else "")
                    if d.get("magic") else ""))
            L.append("")
    return "\n".join(L)


def index(results_root):
    cur = pin(os.path.dirname(os.path.abspath(results_root))).get("CVERIF_VERSION")
    rows = []
    for f in sorted(glob.glob(os.path.join(results_root, "*", "*", "*", "summary.json"))):
        s = load(f)
        v = s["verify"]
        c = v["function_counts"]
        rel = os.path.relpath(os.path.dirname(f), results_root)
        rows.append("| [%s](%s/) | %s | %s | %s | %d / %d | %s | %d | %d | %s | %s |" % (
            s["target"], rel, s["version"],
            {True: "yes", False: "**no**", None: "n/a"}[s["image"].get("rebuild_identical")],
            "yes" if s.get("header_hashes_ok") else "n/a" if s.get("header_hashes_ok") is None else "**no**",
            c.get("proved", 0), v["functions"],
            pct(v["binary_proved_bytes"] or 0, v["binary_counted_bytes"] or 0),
            len(v["mismatches"]), (s["findings"]["verdicts"].get("untriaged", 0) if s.get("findings") else len(v["mismatches"])),
            (s.get("cverif") or {}).get("version") or "?" if (s.get("cverif") or {}).get("version") == cur
            else "**%s** (pin %s: rerun)" % ((s.get("cverif") or {}).get("version") or "?", cur),
            s["date"]))
    text = ["# Results", "",
            "`bin/hww stale` lists the results verified with a cverif other than the pinned one (%s)." % cur, "",
            "One directory per target and published version. Mismatches are listed as cverif reports them; "
            "each result's `findings.json` holds their triage (docs/findings.md).", "",
            "| target | version | reproducible | header hashes | proved functions | code bytes proved | mismatches | untriaged | cverif | date |",
            "|---|---|---|---|---|---|---|---|---|---|"] + rows + [""]
    with open(os.path.join(results_root, "README.md"), "w") as f:
        f.write("\n".join(text))


def main():
    if len(sys.argv) == 3 and sys.argv[1] == "--refresh":
        # Apply an edited findings.json to an existing result, without its run directory.
        out = sys.argv[2]
        write_summary_and_readme(out, load(os.path.join(out, "summary.json")))
        index(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(out)))))
        return
    ap = argparse.ArgumentParser()
    ap.add_argument("--run", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--target", required=True)
    ap.add_argument("--version", required=True)
    a = ap.parse_args()
    root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    out = a.out
    os.makedirs(out, exist_ok=True)
    s = summarise(a, root)
    with open(os.path.join(out, "summary.json"), "w") as f:
        json.dump(s, f, indent=1)
    merged = load(os.path.join(a.run, "verify", "merged.json"), {})
    with open(os.path.join(out, "functions.tsv"), "w") as f:
        f.write("address\tsize\tname\tstatus\tgroup\tdetail\tct\n")
        for fn in merged.get("functions", []):
            f.write("%#x\t%d\t%s\t%s\t%s\t%s\t%s\n" % (fn["address"], fn.get("size", 0), fn["name"], fn["status"],
                                                     fn.get("group", ""), (fn.get("detail") or "").replace("\t", " "),
                                                     (fn.get("constant_time") or {}).get("claim") or ""))
    lines = set()
    for b in bundles_of(a.run):
        with open(os.path.join(b, "manifest.tsv")) as fi:
            for line in fi:
                h, p = line.rstrip("\n").split("\t", 1)
                lines.add((strip_root(p), h))
    with open(os.path.join(out, "sources.tsv"), "w") as fo:
        for p, h in sorted(lines):
            fo.write("%s\t%s\n" % (h, p))
    cv = os.path.join(out, "cverif")
    shutil.rmtree(cv, ignore_errors=True)
    os.makedirs(cv)
    groups = load(os.path.join(a.run, "verify", "groups.json"), [])
    for i, g in enumerate(groups):
        txt = os.path.join(a.run, "verify", "group%d.txt" % i)
        if os.path.exists(txt):
            with open(txt) as fi, open(os.path.join(cv, "group%d.txt" % i), "w") as fo:
                fo.write(re.sub(r"/\S*/bundle[^/]*/root/" + BUILD_ROOT, "", fi.read()))
        with open(os.path.join(cv, "group%d.flags" % i), "w") as fo:
            fo.write("\n".join(re.sub(r"^-I/\S*/bundle[^/]*/root", "-I", x) for x in g["flags"]) + "\n")
            fo.write("\n# sources\n" + "\n".join(strip_root(re.sub(r"^/\S*/bundle[^/]*/root", "", x))
                                                 for x in g["sources"]) + "\n")
    write_summary_and_readme(out, s)
    index(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(out)))))


def write_summary_and_readme(out, s):
    """summary.json and README.md, with the triage of findings.json applied."""
    tri = findings.triage(out)
    s["findings"] = {k: tri[k] for k in ("verdicts", "ct_verdicts", "findings", "by_severity")}
    with open(os.path.join(out, "summary.json"), "w") as f:
        json.dump(s, f, indent=1)
    with open(os.path.join(out, "README.md"), "w") as f:
        f.write(readme(s, os.path.exists(os.path.join(out, "findings.md")), tri))


if __name__ == "__main__":
    main()
