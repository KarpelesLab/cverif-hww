"""Prepare the data of the results site (site/, VitePress) from results/, docs/ and targets/.

    site_data.py [--root REPO] [--out site/.data]

Writes OUT/catalog.json (vendors, devices, releases, headline numbers), one JSON file per
result (OUT/results/<vendor>/<model>/<version>.json: summary, findings, triage, functions),
OUT/vendor-findings/<vendor>.json, and copies of the documents the site renders (OUT/docs).
Everything is derived; nothing here is committed.
"""

import argparse
import json
import os
import re
import shutil
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import findings as F  # noqa: E402

VENDORS = {
    "trezor": "Trezor",
    "onekey": "OneKey",
    "coldcard": "Coldcard",
    "bitbox": "BitBox",
    "keystone": "Keystone",
    "keepkey": "KeepKey",
}


def load(p, default=None):
    try:
        with open(p) as f:
            return json.load(f)
    except FileNotFoundError:
        return default


def vkey(v):
    return [int(x) if x.isdigit() else x for x in re.split(r"[.\-]", v)]


def targets(root):
    out = {}
    for vendor in sorted(os.listdir(os.path.join(root, "targets"))):
        d = os.path.join(root, "targets", vendor)
        if not os.path.isdir(d):
            continue
        for f in sorted(os.listdir(d)):
            if not f.endswith(".sh") or f == "common.sh":
                continue
            with open(os.path.join(d, f)) as fh:
                m = re.search(r"^# DESC: (.*)$", fh.read(), re.M)
            desc = m.group(1) if m else ""
            out["%s/%s" % (vendor, f[:-3])] = {"desc": desc, "name": desc.split(",")[0].strip() or f[:-3]}
    return out


def cverif_pin(root):
    with open(os.path.join(root, "tools", "cverif.pin")) as f:
        m = re.search(r"^CVERIF_VERSION=(\S+)", f.read(), re.M)
    return m.group(1) if m else None


def headline(s, tri):
    v = s.get("verify", {})
    c = v.get("function_counts", {})
    img = s.get("image", {})
    return {
        "version": s["version"],
        "date": s.get("date"),
        "reproducible": img.get("rebuild_identical"),
        "header_ok": s.get("header_hashes_ok"),
        "functions": v.get("functions", 0),
        "proved": c.get("proved", 0),
        "counts": c,
        "binary_coverage": v.get("binary_coverage"),
        "source_proved": v.get("source_proved"),
        "source_total": v.get("source_total"),
        "mismatches": sum(tri["verdicts"].values()),
        "verdicts": tri["verdicts"],
        "findings": tri["findings"],
        "by_severity": tri["by_severity"],
        "cverif": (s.get("cverif") or {}).get("version"),
        "ct_counts": ((v.get("constant_time") or {}).get("counts")) or {},
        "ct_marked": len((v.get("constant_time") or {}).get("marked", [])),
        "ct_verdicts": tri.get("ct_verdicts", {}),
    }


def functions(result_dir, tri):
    verdict = {m["name"]: m for m in tri["mismatches"]}
    ctv = {m["name"]: m for m in tri.get("ct_violations", [])}
    rows = []
    for fn in F.read_functions(result_dir):
        t = verdict.get(fn["name"]) if fn.get("status") == "mismatch" else ctv.get(fn["name"])
        rows.append([fn.get("address"), int(fn.get("size") or 0), fn["name"], fn.get("status"),
                     fn.get("detail", ""), t["finding"] if t else None, t["verdict"] if t else None,
                     fn.get("ct") or None])
    return rows


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", default=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
    ap.add_argument("--out")
    a = ap.parse_args()
    root = a.root
    out = a.out or os.path.join(root, "site", ".data")
    shutil.rmtree(out, ignore_errors=True)
    os.makedirs(os.path.join(out, "results"))
    os.makedirs(os.path.join(out, "vendor-findings"))
    tg = targets(root)
    pin = cverif_pin(root)
    results = os.path.join(root, "results")

    devices = {}
    for t, info in tg.items():
        devices[t] = {"target": t, "vendor": t.split("/")[0], "model": t.split("/")[1],
                      "name": info["name"], "desc": info["desc"], "releases": []}
    for dirpath, _, names in os.walk(results):
        if "summary.json" not in names:
            continue
        s = load(os.path.join(dirpath, "summary.json"))
        t = s["target"]
        tri = F.triage(dirpath)
        dev = devices.setdefault(t, {"target": t, "vendor": t.split("/")[0], "model": t.split("/")[1],
                                     "name": t, "desc": "", "releases": []})
        dev["releases"].append(dict(headline(s, tri), cverif_pin=pin))
        fdoc = load(os.path.join(dirpath, "findings.json"), {"findings": []})
        rel = os.path.relpath(dirpath, results)
        has_md = os.path.exists(os.path.join(dirpath, "findings.md"))
        page = {"target": t, "name": dev["name"], "desc": dev["desc"], "summary": s, "triage": tri,
                "findings": fdoc.get("findings", []), "findings_md": has_md, "path": rel, "cverif_pin": pin,
                "functions": functions(dirpath, tri)}
        p = os.path.join(out, "results", t, s["version"] + ".json")
        os.makedirs(os.path.dirname(p), exist_ok=True)
        with open(p, "w") as f:
            json.dump(page, f, separators=(",", ":"))

    vendors = []
    vendor_ids = sorted(set(VENDORS) | {d["vendor"] for d in devices.values()},
                        key=lambda v: (list(VENDORS).index(v) if v in VENDORS else 99, v))
    for v in vendor_ids:
        docs = sorted(f for f in os.listdir(os.path.join(root, "docs", "vendors"))
                      if f.endswith(".md") and (f == v + ".md" or f.startswith(v + "-")))
        devs = sorted((d for d in devices.values() if d["vendor"] == v), key=lambda d: d["model"])
        for d in devs:
            d["releases"].sort(key=lambda r: vkey(r["version"]), reverse=True)
        vf = load(os.path.join(results, v, "findings.json"), {"findings": []})
        with open(os.path.join(out, "vendor-findings", v + ".json"), "w") as f:
            json.dump(vf.get("findings", []), f)
        vendors.append({"id": v, "name": VENDORS.get(v, v.capitalize()), "docs": docs, "devices": devs,
                        "findings": len(vf.get("findings", []))})
    with open(os.path.join(out, "catalog.json"), "w") as f:
        json.dump({"vendors": vendors, "kinds": F.KINDS, "verdicts": F.VERDICTS}, f, indent=1)

    dd = os.path.join(out, "docs")
    os.makedirs(os.path.join(dd, "vendors"))
    for f in os.listdir(os.path.join(root, "docs")):
        if f.endswith(".md"):
            shutil.copy(os.path.join(root, "docs", f), dd)
    for f in os.listdir(os.path.join(root, "docs", "vendors")):
        if f.endswith(".md"):
            shutil.copy(os.path.join(root, "docs", "vendors", f), os.path.join(dd, "vendors"))
    print("site_data: %d vendors, %d devices, %d results" % (
        len(vendors), len(devices), sum(len(d["releases"]) for d in devices.values())))


if __name__ == "__main__":
    main()
