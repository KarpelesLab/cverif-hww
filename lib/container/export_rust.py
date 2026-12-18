#!/usr/bin/env python3
"""Add a Cargo build's Rust sources to a source bundle, from inside the build environment.

Run after export_bundle.py, with what Cargo said about the build of the Rust library the
firmware links:

  export_rust.py --messages FILE --metadata FILE --cfg FILE --crate NAME --out BUNDLE

  --messages  the build's `cargo build --message-format=json` output (crate roots, features,
              build-script cfgs and out dirs, profiles)
  --metadata  `cargo metadata --format-version=1` of the same manifest (dependency renames)
  --cfg       `rustc --print cfg` with the build's target and RUSTFLAGS
  --crate     the crate cverif starts from (its library dependencies come with it)

Copies into BUNDLE/root/<absolute path> every package directory the messages name (the
directory of each compiler-artifact's manifest_path, without its target/ directory) and every
build script's out_dir (without objects and archives), and writes BUNDLE/rust/: the three files
as given and rust.json. verify.py moves the absolute paths of the messages and the metadata
under root/ before passing them to cverif (--cargo-messages, --cargo-metadata, --cargo-crate,
--rust-cfg).
"""

import argparse
import hashlib
import json
import os
import shutil

SKIP_EXT = (".o", ".a", ".rlib", ".rmeta", ".so", ".d", ".elf", ".bin")


def copy_tree(src, root, manifest, skip_ext=()):
    src = os.path.normpath(src)
    for dirpath, dirnames, names in os.walk(src):
        # a package's own build output, and VCS data, are not sources
        dirnames[:] = [d for d in dirnames if not (dirpath == src and d == "target") and d != ".git"]
        for n in names:
            if n.endswith(skip_ext):
                continue
            p = os.path.join(dirpath, n)
            if not os.path.isfile(p):
                continue
            dst = os.path.join(root, p.lstrip("/"))
            if os.path.exists(dst):
                continue
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            shutil.copyfile(p, dst)
            with open(p, "rb") as f:
                manifest.append((hashlib.sha256(f.read()).hexdigest(), p))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--messages", required=True)
    ap.add_argument("--metadata", required=True)
    ap.add_argument("--cfg", required=True)
    ap.add_argument("--crate", required=True)
    ap.add_argument("--out", required=True)
    o = ap.parse_args()

    root = os.path.join(o.out, "root")
    pkgs, outs = set(), set()
    with open(o.messages) as f:
        for line in f:
            line = line.strip()
            if not line.startswith("{"):
                continue
            m = json.loads(line)
            if m.get("reason") == "compiler-artifact":
                pkgs.add(os.path.dirname(m["manifest_path"]))
            elif m.get("reason") == "build-script-executed" and m.get("out_dir"):
                outs.add(m["out_dir"])
    with open(o.metadata) as f:
        md = json.load(f)
    manifest = []
    if md.get("workspace_root"):
        # the workspace manifest and lock file (members inherit from it)
        for n in ("Cargo.toml", "Cargo.lock"):
            p = os.path.join(md["workspace_root"], n)
            if os.path.isfile(p):
                dst = os.path.join(root, p.lstrip("/"))
                os.makedirs(os.path.dirname(dst), exist_ok=True)
                shutil.copyfile(p, dst)
                with open(p, "rb") as f:
                    manifest.append((hashlib.sha256(f.read()).hexdigest(), p))
    for d in sorted(pkgs):
        copy_tree(d, root, manifest)
    for d in sorted(outs):
        copy_tree(d, root, manifest, SKIP_EXT)
    # Directories the messages name as written (`/bb02/src/rust/../../external/vendor/x`):
    # a path through `..` resolves in the bundle as long as its directories exist there.
    for d in sorted(pkgs | outs):
        os.makedirs(os.path.join(root, os.path.normpath(d).lstrip("/")), exist_ok=True)
        cur = d
        while "/.." in cur:
            head = cur[:cur.index("/..")]
            os.makedirs(os.path.join(root, head.lstrip("/")), exist_ok=True)
            cur = cur[cur.index("/..") + 3:]

    rdir = os.path.join(o.out, "rust")
    os.makedirs(rdir, exist_ok=True)
    shutil.copyfile(o.messages, os.path.join(rdir, "cargo-messages.json"))
    shutil.copyfile(o.metadata, os.path.join(rdir, "cargo-metadata.json"))
    shutil.copyfile(o.cfg, os.path.join(rdir, "rust-cfg.txt"))
    tops = sorted({p.split("/")[1] for _, p in manifest} |
                  {os.path.normpath(d).split("/")[1] for d in pkgs | outs})
    with open(os.path.join(rdir, "rust.json"), "w") as f:
        json.dump({"crate": o.crate, "messages": "cargo-messages.json", "metadata": "cargo-metadata.json",
                   "cfg": "rust-cfg.txt", "packages": len(pkgs), "out_dirs": len(outs),
                   "path_roots": ["/" + t for t in tops]}, f, indent=1)
    # The bundle's manifest lists the Rust files too.
    mf = os.path.join(o.out, "manifest.tsv")
    have = set()
    if os.path.exists(mf):
        with open(mf) as f:
            have = {l.rstrip("\n").split("\t", 1)[1] for l in f if "\t" in l}
    with open(mf, "a") as f:
        for h, p in sorted(manifest, key=lambda x: x[1]):
            if p not in have:
                f.write("%s\t%s\n" % (h, p))
    print("export_rust: %d packages, %d build-script out dirs, %d files" % (len(pkgs), len(outs), len(manifest)))


if __name__ == "__main__":
    main()
