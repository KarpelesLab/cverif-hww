"""Machine-readable findings: validation, and the triage of cverif's mismatches.

    findings.py check [RESULTS_DIR]    validate every findings.json, list untriaged mismatches
    findings.py triage RESULT_DIR      the triage of one result, as JSON

A findings file is results/<vendor>/<model>/<version>/findings.json (one release) or
results/<vendor>/findings.json (the whole vendor: build environment, release channel, ...).
The format is described in docs/findings.md. Only the standard library is used.
"""

import json
import os
import re
import sys

SCHEMA = "cverif-hww/findings/1"
KINDS = {
    "mismatch-triage": "what a cverif MISMATCH turned out to be",
    "ct-triage": "what a constant-time violation (CT-VIOLATION) turned out to be",
    "reproducibility": "whether and how the vendor's build gives the published image",
    "integrity": "hashes, signatures, headers and metadata of the published image",
    "supply-chain": "the build environment and inputs: images, toolchains, binary blobs",
    "documentation": "vendor documentation that disagrees with the source or the image",
    "coverage": "what limits what is proved: unsupported constructs, skipped files",
    "scope": "parts of the device or image that cannot be verified here, and why",
    "security": "a weakness in the firmware itself",
}
SEVERITIES = ["info", "low", "medium", "high", "critical"]
VERDICTS = {
    "real-difference": "the published code does not do what the source says",
    "unspecified-behaviour": "the code differs only where C leaves the behaviour open",
    "cverif-false-alarm": "the code does what the source says; cverif could not show it",
    "untriaged": "not looked at yet",
}
CT_VERDICTS = {
    "timing-leak": "the published code's timing depends on a secret",
    "declassified-by-design": "it reveals only what the protocol reveals anyway (a PIN check's verdict)",
    "spec-too-broad": "the mark calls secret something that is not secret there (fix the spec in ct/)",
    "cverif-false-alarm": "the code is constant time; cverif could not show it",
    "untriaged": "not looked at yet",
}
CONFIDENCE = ["low", "medium", "high"]


def load_file(path):
    with open(path) as f:
        return json.load(f)


def validate(doc, where="findings.json"):
    """Return a list of problems (empty when the document is valid)."""
    errs = []

    def err(msg):
        errs.append("%s: %s" % (where, msg))

    if not isinstance(doc, dict):
        return ["%s: not a JSON object" % where]
    if doc.get("schema") != SCHEMA:
        err("schema must be %r" % SCHEMA)
    if not isinstance(doc.get("target"), str):
        err("target missing")
    fs = doc.get("findings")
    if not isinstance(fs, list):
        err("findings must be a list")
        return errs
    ids = set()
    for i, f in enumerate(fs):
        w = "finding %d (%s)" % (i, f.get("id", "?") if isinstance(f, dict) else "?")
        if not isinstance(f, dict):
            err("%s: not an object" % w)
            continue
        for k in ("id", "kind", "severity", "title", "summary"):
            if not isinstance(f.get(k), str) or not f.get(k):
                err("%s: %s missing" % (w, k))
        if f.get("id") in ids:
            err("%s: duplicate id" % w)
        ids.add(f.get("id"))
        if f.get("kind") not in KINDS:
            err("%s: kind must be one of %s" % (w, ", ".join(KINDS)))
        if f.get("severity") not in SEVERITIES:
            err("%s: severity must be one of %s" % (w, ", ".join(SEVERITIES)))
        if "confidence" in f and f["confidence"] not in CONFIDENCE:
            err("%s: confidence must be one of %s" % (w, ", ".join(CONFIDENCE)))
        if f.get("kind") in ("mismatch-triage", "ct-triage"):
            allowed = VERDICTS if f["kind"] == "mismatch-triage" else CT_VERDICTS
            if f.get("verdict") not in allowed:
                err("%s: verdict must be one of %s" % (w, ", ".join(allowed)))
            if not f.get("functions") and not f.get("detail_match"):
                err("%s: a %s needs functions or detail_match" % (w, f["kind"]))
            if f.get("detail_match"):
                try:
                    re.compile(f["detail_match"])
                except re.error as e:
                    err("%s: detail_match is not a regular expression: %s" % (w, e))
        if "functions" in f and not (isinstance(f["functions"], list)
                                     and all(isinstance(x, str) for x in f["functions"])):
            err("%s: functions must be a list of names" % w)
        if "cverif_issue" in f and not isinstance(f["cverif_issue"], int):
            err("%s: cverif_issue must be a number (an issue of KarpelesLab/cverif)" % w)
        if "references" in f and not isinstance(f["references"], list):
            err("%s: references must be a list" % w)
    return errs


def read_functions(result_dir):
    out = []
    path = os.path.join(result_dir, "functions.tsv")
    if not os.path.exists(path):
        return out
    with open(path) as f:
        head = f.readline().rstrip("\n").split("\t")
        for line in f:
            row = dict(zip(head, line.rstrip("\n").split("\t")))
            out.append(row)
    return out


def _match(rows, rules):
    compiled = [(f, set(f.get("functions", [])),
                 re.compile(f["detail_match"]) if f.get("detail_match") else None) for f in rules]
    out = []
    for fn in rows:
        hit = None
        for f, names, rx in compiled:
            if fn["name"] in names or (rx and rx.search(fn.get("detail", ""))):
                hit = f
                break
        out.append({"name": fn["name"], "address": fn.get("address"), "detail": fn.get("detail", ""),
                    "finding": hit["id"] if hit else None,
                    "verdict": hit["verdict"] if hit else "untriaged"})
    return out


def _count(rows):
    c = {}
    for r in rows:
        c[r["verdict"]] = c.get(r["verdict"], 0) + 1
    return c


def triage(result_dir):
    """Match each mismatch (and each constant-time violation) of a result to the finding
    that triages it.

    A mismatch-triage (ct-triage) finding applies to a function when the function's name is
    in its `functions` list, or cverif's detail text matches its `detail_match` regex; the
    first finding that applies wins."""
    path = os.path.join(result_dir, "findings.json")
    doc = load_file(path) if os.path.exists(path) else {"findings": []}
    fs = doc.get("findings", [])
    funcs = read_functions(result_dir)
    rows = _match([f for f in funcs if f.get("status") == "mismatch"],
                  [f for f in fs if f.get("kind") == "mismatch-triage"])
    ct_rows = _match([f for f in funcs if f.get("status") == "ct-violation" or f.get("ct") == "violation"],
                     [f for f in fs if f.get("kind") == "ct-triage"])
    by_sev = {}
    for f in fs:
        by_sev[f.get("severity")] = by_sev.get(f.get("severity"), 0) + 1
    return {"mismatches": rows, "verdicts": _count(rows), "ct_violations": ct_rows,
            "ct_verdicts": _count(ct_rows), "findings": len(fs), "by_severity": by_sev}


def all_findings_files(results):
    for dirpath, _, names in os.walk(results):
        if "findings.json" in names:
            yield os.path.join(dirpath, "findings.json")


def main():
    if len(sys.argv) >= 2 and sys.argv[1] == "check":
        results = sys.argv[2] if len(sys.argv) > 2 else "results"
        bad = 0
        for p in sorted(all_findings_files(results)):
            try:
                errs = validate(load_file(p), p)
            except ValueError as e:
                errs = ["%s: invalid JSON: %s" % (p, e)]
            for e in errs:
                print(e)
            bad += len(errs)
        for s in sorted(os.path.dirname(p) for p in _summaries(results)):
            t = triage(s)
            n = t["verdicts"].get("untriaged", 0)
            if n:
                print("%s: %d mismatch(es) untriaged" % (s, n))
            n = t["ct_verdicts"].get("untriaged", 0)
            if n:
                print("%s: %d constant-time violation(s) untriaged" % (s, n))
        sys.exit(1 if bad else 0)
    if len(sys.argv) == 3 and sys.argv[1] == "triage":
        json.dump(triage(sys.argv[2]), sys.stdout, indent=1)
        print()
        return
    print(__doc__, file=sys.stderr)
    sys.exit(2)


def _summaries(results):
    for dirpath, _, names in os.walk(results):
        if "summary.json" in names:
            yield os.path.join(dirpath, "summary.json")


if __name__ == "__main__":
    main()
