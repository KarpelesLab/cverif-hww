"""A container image from a registry, as a root filesystem: for build environments where no
container engine is available. The build then runs in it with bwrap (see bin/../targets that
use it), in a user namespace, without privileges.

    oci.py pull REPO[:TAG|@DIGEST] --out DIR [--registry HOST] [--platform linux/amd64]

Writes, in DIR:
  rootfs/       the image's layers applied in order (whiteouts honoured; device nodes, which
                an unprivileged user cannot create, are skipped and listed)
  image.json    the reference, the manifest digest the registry gave, the config's digest,
                the layers' digests, Env/WorkingDir/User of the config, skipped entries
DIR/rootfs is complete only when image.json exists. Every blob is checked against its digest.

Only the Python standard library is used. Layers are read as data: entries are extracted with
tarfile's "tar" filter (no absolute names, nothing outside the root), and an existing entry is
unlinked before it is replaced, so that nothing is written through a symlink.
"""

import argparse
import hashlib
import json
import os
import shutil
import sys
import tarfile
import urllib.request

ACCEPT = ", ".join([
    "application/vnd.oci.image.index.v1+json",
    "application/vnd.docker.distribution.manifest.list.v2+json",
    "application/vnd.oci.image.manifest.v1+json",
    "application/vnd.docker.distribution.manifest.v2+json",
])


def parse_ref(ref):
    digest = None
    if "@" in ref:
        ref, digest = ref.split("@", 1)
    tag = "latest"
    name = ref
    if ":" in ref.rsplit("/", 1)[-1]:
        name, tag = ref.rsplit(":", 1)
    if "/" not in name:
        name = "library/" + name
    return name, tag, digest


class Registry:
    def __init__(self, host, name):
        self.host = host
        self.name = name
        self.token = None

    def _auth(self):
        if self.host != "registry-1.docker.io":
            return
        url = ("https://auth.docker.io/token?service=registry.docker.io&scope=repository:%s:pull"
               % self.name)
        with urllib.request.urlopen(url) as r:
            self.token = json.load(r)["token"]

    def get(self, path, accept=None):
        if self.token is None:
            self._auth()
        req = urllib.request.Request("https://%s/v2/%s/%s" % (self.host, self.name, path))
        if self.token:
            req.add_header("Authorization", "Bearer " + self.token)
        if accept:
            req.add_header("Accept", accept)
        return urllib.request.urlopen(req)

    def manifest(self, ref):
        with self.get("manifests/" + ref, ACCEPT) as r:
            body = r.read()
            return body, r.headers.get("Docker-Content-Digest")

    def blob(self, digest, dest):
        algo, want = digest.split(":", 1)
        h = hashlib.new(algo)
        with self.get("blobs/" + digest) as r, open(dest + ".part", "wb") as f:
            while True:
                b = r.read(1 << 20)
                if not b:
                    break
                h.update(b)
                f.write(b)
        if h.hexdigest() != want:
            raise SystemExit("blob %s: got %s" % (digest, h.hexdigest()))
        os.replace(dest + ".part", dest)


def remove(path):
    if os.path.isdir(path) and not os.path.islink(path):
        shutil.rmtree(path)
    elif os.path.lexists(path):
        os.unlink(path)


def resolve_in_root(root, rel):
    """REL (a directory path relative to ROOT) with its symlinks resolved as they would be
    with ROOT as /: an absolute link target is taken from ROOT, `..` stops at ROOT."""
    parts = [p for p in rel.split("/") if p not in ("", ".")]
    done = []
    hops = 0
    while parts:
        p = parts.pop(0)
        if p == "..":
            if done:
                done.pop()
            continue
        cur = os.path.join(root, *done, p)
        if os.path.islink(cur):
            hops += 1
            if hops > 40:
                raise SystemExit("symlink loop under %s" % rel)
            t = os.readlink(cur)
            if t.startswith("/"):
                done = []
            parts = [x for x in t.split("/") if x not in ("", ".")] + parts
            continue
        done.append(p)
    return "/".join(done)


def apply_layer(path, root, skipped):
    root = os.path.realpath(root)
    with tarfile.open(path, "r:*") as t:
        for m in t:
            name = os.path.normpath(m.name.lstrip("/"))
            if name in (".", "") or name.startswith(".."):
                continue
            d, base = os.path.split(name)
            d = resolve_in_root(root, d)
            name = os.path.join(d, base)
            parent = os.path.join(root, d)
            if base == ".wh..wh..opq":
                if os.path.isdir(parent):
                    for n in os.listdir(parent):
                        remove(os.path.join(parent, n))
                continue
            if base.startswith(".wh."):
                remove(os.path.join(parent, base[4:]))
                continue
            if m.ischr() or m.isblk() or m.isfifo():
                skipped.append(name)
                continue
            target = os.path.join(root, name)
            if os.path.lexists(target) and not (m.isdir() and os.path.isdir(target) and not os.path.islink(target)):
                remove(target)
            m.name = name
            m.uid = m.gid = 0
            m.uname = m.gname = ""
            if m.isdir():
                m.mode |= 0o700  # later layers must be able to write into it
            elif not m.issym():
                m.mode |= 0o600
            t.extract(m, root, set_attrs=not m.issym(), filter="tar")


def pull(ref, out, host, platform):
    name, tag, digest = parse_ref(ref)
    reg = Registry(host, name)
    body, mdigest = reg.manifest(digest or tag)
    if digest and hashlib.sha256(body).hexdigest() != digest.split(":", 1)[1]:
        raise SystemExit("manifest digest mismatch for %s" % ref)
    index_digest = mdigest
    m = json.loads(body)
    if "manifests" in m:
        osn, arch = platform.split("/", 1)
        sel = [x for x in m["manifests"] if x.get("platform", {}).get("os") == osn
               and x.get("platform", {}).get("architecture") == arch]
        if not sel:
            raise SystemExit("no %s manifest in %s" % (platform, ref))
        body, mdigest = reg.manifest(sel[0]["digest"])
        if hashlib.sha256(body).hexdigest() != sel[0]["digest"].split(":", 1)[1]:
            raise SystemExit("platform manifest digest mismatch")
        mdigest = sel[0]["digest"]
        m = json.loads(body)
    blobs = os.path.join(out, "blobs")
    os.makedirs(blobs, exist_ok=True)
    cfgf = os.path.join(blobs, m["config"]["digest"].replace(":", "_"))
    if not os.path.exists(cfgf):
        reg.blob(m["config"]["digest"], cfgf)
    with open(cfgf) as f:
        cfg = json.load(f)
    rootfs = os.path.join(out, "rootfs")
    remove(rootfs)
    os.makedirs(rootfs)
    skipped = []
    for layer in m["layers"]:
        lf = os.path.join(blobs, layer["digest"].replace(":", "_"))
        if not os.path.exists(lf):
            print("oci: layer %s (%d bytes)" % (layer["digest"], layer.get("size", 0)), file=sys.stderr)
            reg.blob(layer["digest"], lf)
        apply_layer(lf, rootfs, skipped)
    c = cfg.get("config", {})
    info = {"reference": ref, "registry": host, "repository": name, "tag": tag,
            "index_digest": index_digest, "manifest_digest": mdigest,
            "config_digest": m["config"]["digest"], "layers": [x["digest"] for x in m["layers"]],
            "created": cfg.get("created"), "env": c.get("Env", []), "workdir": c.get("WorkingDir", ""),
            "user": c.get("User", ""), "skipped_device_nodes": skipped}
    with open(os.path.join(out, "image.json"), "w") as f:
        json.dump(info, f, indent=1)
    shutil.rmtree(blobs)
    print(json.dumps({k: info[k] for k in ("reference", "manifest_digest", "config_digest")}))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("cmd", choices=["pull"])
    ap.add_argument("ref")
    ap.add_argument("--out", required=True)
    ap.add_argument("--registry", default="registry-1.docker.io")
    ap.add_argument("--platform", default="linux/amd64")
    a = ap.parse_args()
    pull(a.ref, a.out, a.registry, a.platform)


if __name__ == "__main__":
    main()
