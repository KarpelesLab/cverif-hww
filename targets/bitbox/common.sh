# BitBox02: shared steps of the firmware targets. Sourced by targets/bitbox/<name>.sh, which sets
#   BB_EDITION   the edition as the release files and assertions name it (multi, btconly)
#   BB_MAKE_EDITION  as the Makefile takes it (EDITION=multi, EDITION=btc-only)
#   BB_FW        the image name the build gives it (firmware, firmware-btc): <name>.bin/.elf/.map
# See docs/vendors/bitbox.md.
#
# One tag (firmware/vX.Y.Z) serves both editions and both products (BitBox02, BitBox02 Nova);
# the Nova file holds the same unsigned binary. The signed file is a 588-byte signature
# prefix and the build output unchanged. The unsigned hash and the commit are in
# releases/firmware-vX.Y.Z/assertion-bitbox02-<edition>.txt on master, with the GPG signatures
# of the people who reproduced it.
#
# Build environment: releases/build.sh builds the repository's Dockerfile and runs
# `make firmware EDITION=...` in it with the checkout at /bb02. Here the same make command runs,
# with the checkout at /bb02, in the vendor's published build container
# (shiftcrypto/firmware_v2:<.containerversion>, the image `make dockerpull` fetches, built from
# that Dockerfile by their CI), pulled from Docker Hub by lib/hww/oci.py and run with bwrap in a
# user namespace (no container engine or privileges needed), without network.
# shellcheck shell=bash

BB_GH=BitBoxSwiss/bitbox02-firmware
BB_REPO=https://github.com/$BB_GH.git
BB_CONTAINER_REPO=shiftcrypto/firmware_v2
BB_CODE_ADDR=10000 # FLASH_APP_START (src/flags.h; firmware.ld rom ORIGIN)
BB_CPU=cortex-m4   # CMakeLists.txt: -mcpu=cortex-m4 -mfloat-abi=softfp -mfpu=fpv4-sp-d16
BB_FPU=fpv4-sp-d16
BB_BUILD_DIR=build-bitbox02-cmake-relwithdebinfo # scripts/build_config.py build_dir()

# Constant-time specs: secp256k1-zkp is compiled into the Rust library (bitbox-secp256k1).
CT_SPECS=${CT_SPECS:-"secp256k1-zkp"}

bb_tag() { echo "firmware/v$VERSION"; }
bb_src() { echo "$RUN/src/bitbox02-firmware"; }

bb_gh_api() {
    if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
        gh api "$1"
    else
        curl -fsSL -H 'Accept: application/vnd.github+json' "https://api.github.com/$1"
    fi
}

t_releases() {
    local page=1 p
    while :; do
        p=$(bb_gh_api "repos/$BB_GH/releases?per_page=100&page=$page")
        [ "$(jq length <<<"$p")" -gt 0 ] || break
        jq -r --arg e "$BB_EDITION" '.[] | select(.draft | not) | select(.tag_name | startswith("firmware/v"))
            | (.tag_name | ltrimstr("firmware/")) as $v
            | select(any(.assets[]; .name == "firmware-bitbox02-\($e).\($v).signed.bin"))
            | "\(.tag_name | ltrimstr("firmware/v")) \(.tag_name) \(.published_at)\(if .prerelease then " prerelease" else "" end)"' <<<"$p"
        page=$((page + 1))
    done
}

# The release of $VERSION: the BitBox02 and BitBox02 Nova files of the edition (each checked
# against GitHub's asset digest), and from master the maintainers' assertion (tag, commit,
# sha256 of the unsigned binary) with its GPG signatures and the signers' keys.
t_fetch() {
    local dir=$RUN/published tag v
    tag=$(bb_tag)
    v=v$VERSION
    mkdir -p "$dir"
    bb_gh_api "repos/$BB_GH/releases/tags/$tag" >"$dir/release.json.new" || die "no GitHub release $tag"
    mv "$dir/release.json.new" "$dir/release.json"
    local prod asset url digest
    for prod in bitbox02 bitbox02nova; do
        asset=firmware-$prod-$BB_EDITION.$v.signed.bin
        url=$(jq -r --arg a "$asset" '.assets[] | select(.name == $a) | .browser_download_url' "$dir/release.json")
        [ -n "$url" ] || { [ $prod = bitbox02nova ] && continue; die "release $tag has no $asset"; }
        digest=$(jq -r --arg a "$asset" '.assets[] | select(.name == $a) | .digest // ""' "$dir/release.json")
        fetch "$url" "$dir/$asset" "${digest#sha256:}"
    done
    ln -sf "firmware-bitbox02-$BB_EDITION.$v.signed.bin" "$dir/image.bin"
    # The assertion and its signatures, from master as it is now (its commit is recorded).
    local master adir f
    master=$(bb_gh_api "repos/$BB_GH/commits/master" | jq -r .sha)
    adir=releases/firmware-$v
    mkdir -p "$dir/assertion" "$dir/pubkeys"
    if bb_gh_api "repos/$BB_GH/contents/$adir?ref=$master" >"$dir/assertion/list.json" 2>/dev/null; then
        for f in $(jq -r --arg e "$BB_EDITION" '.[].name | select(startswith("assertion-bitbox02-\($e)"))' "$dir/assertion/list.json"); do
            fetch "https://raw.githubusercontent.com/$BB_GH/$master/$adir/$f" "$dir/assertion/$f"
        done
        for f in $(bb_gh_api "repos/$BB_GH/contents/releases/pubkeys?ref=$master" | jq -r '.[].name'); do
            fetch "https://raw.githubusercontent.com/$BB_GH/$master/releases/pubkeys/$f" "$dir/pubkeys/$f"
        done
    else
        rm -f "$dir/assertion/list.json"
        warn "no $adir on master yet: the commit rests on the tag alone"
    fi
    # The signatures on the assertion: each against the key of the name in its file name.
    local sigs='[]' sig name st
    if command -v gpgv >/dev/null 2>&1 && command -v gpg >/dev/null 2>&1; then
        for sig in "$dir"/assertion/assertion-bitbox02-"$BB_EDITION"-*.sig; do
            [ -e "$sig" ] || continue
            name=${sig##*/assertion-bitbox02-"$BB_EDITION"-}
            name=${name%.sig}
            st=no_key
            if [ -f "$dir/pubkeys/$name.asc" ]; then
                gpg --dearmor <"$dir/pubkeys/$name.asc" >"$dir/pubkeys/$name.gpg"
                if gpgv --keyring "$dir/pubkeys/$name.gpg" "$sig" "$dir/assertion/assertion-bitbox02-$BB_EDITION.txt" \
                    >"$sig.verify" 2>&1; then st=good; else st=bad; fi
            fi
            sigs=$(jq -c --arg n "$name" --arg s "$st" '. + [{signer: $n, status: $s}]' <<<"$sigs")
        done
    fi
    python3 -I - "$dir" "$BB_EDITION" "$v" "$tag" "$master" "$sigs" <<'EOF' ||
import hashlib, json, os, re, struct, sys
d, edition, v, tag, master, sigs = sys.argv[1:]
r = json.load(open(os.path.join(d, "release.json")))
errors = []
p = {"release_url": r["html_url"], "published_at": r["published_at"], "release_author": r["author"]["login"],
     "prerelease": r["prerelease"], "assets": [a["name"] for a in r["assets"]], "files": {}}
body = r.get("body") or ""
names = {"bitbox02": "BitBox02 ", "bitbox02nova": "BitBox02 Nova "}
ed_name = {"multi": "Multi", "btconly": "Bitcoin-only"}[edition]
pid = {("bitbox02", "multi"): 1, ("bitbox02", "btconly"): 2, ("bitbox02nova", "multi"): 3, ("bitbox02nova", "btconly"): 4}
payloads = {}
for prod in ("bitbox02", "bitbox02nova"):
    f = "firmware-%s-%s.%s.signed.bin" % (prod, edition, v)
    path = os.path.join(d, f)
    if not os.path.exists(path):
        continue
    data = open(path, "rb").read()
    fw = data[588:]
    version = data[392:396]
    mono = struct.unpack("<I", version)[0]
    padded = fw + b"\xff" * (884736 - len(fw))
    pidb = struct.pack("<H", pid[(prod, edition)])
    if mono >= 57:
        shown = hashlib.sha256(b"\x01" + pidb + version + padded).hexdigest()
    elif mono >= 51:
        shown = hashlib.sha256(pidb + version + padded).hexdigest()
    else:
        shown = hashlib.sha256(hashlib.sha256(version + padded).digest()).hexdigest()
    m = re.search(r"-\s*%s%s:\s*`([0-9a-f]{64})`" % (re.escape(names[prod]), re.escape(ed_name)), body)
    e = {"url": next(a["browser_download_url"] for a in r["assets"] if a["name"] == f),
         "sha256": hashlib.sha256(data).hexdigest(),
         "github_digest": next((a.get("digest") for a in r["assets"] if a["name"] == f), None),
         "unsigned_sha256": hashlib.sha256(fw).hexdigest(), "monotonic_version": mono,
         "hash_shown": shown, "release_hash_shown": m.group(1) if m else None}
    if e["release_hash_shown"] != shown:
        errors.append("%s: startup hash %s, the release body gives %s" % (f, shown, e["release_hash_shown"]))
    p["files"][f] = e
    payloads[prod] = e["unsigned_sha256"]
main = "firmware-bitbox02-%s.%s.signed.bin" % (edition, v)
p.update({"file": main, "url": p["files"][main]["url"], "sha256": p["files"][main]["sha256"],
          "unsigned_sha256": payloads["bitbox02"]})
if len(set(payloads.values())) > 1:
    errors.append("the BitBox02 and Nova files hold different unsigned binaries: %s" % payloads)
p["nova_same_unsigned"] = len(payloads) == 2 and len(set(payloads.values())) == 1
a = os.path.join(d, "assertion", "assertion-bitbox02-%s.txt" % edition)
p["assertion_master_commit"] = master
p["assertion_signatures"] = json.loads(sigs)
if any(s["status"] == "bad" for s in p["assertion_signatures"]):
    errors.append("a GPG signature on the assertion does not verify: %s" % p["assertion_signatures"])
if os.path.exists(a):
    t = open(a).read()
    mt = re.search(r"git tag\s+(\S+)", t)
    mc = re.search(r"git commit hash\s+([0-9a-f]{40})", t)
    ms = re.search(r"sha256sum:\s*([0-9a-f]{64})", t)
    p["assertion"] = {"file": "releases/firmware-%s/%s" % (v, os.path.basename(a)), "tag": mt and mt.group(1),
                      "commit": mc and mc.group(1), "unsigned_sha256": ms and ms.group(1)}
    if p["assertion"]["tag"] != tag:
        errors.append("the assertion names tag %s, not %s" % (p["assertion"]["tag"], tag))
    if p["assertion"]["unsigned_sha256"] != p["unsigned_sha256"]:
        errors.append("the assertion gives unsigned sha256 %s, the published file holds %s"
                      % (p["assertion"]["unsigned_sha256"], p["unsigned_sha256"]))
    p["source_commit"] = p["assertion"]["commit"]
else:
    p["assertion"] = None
    p["source_commit"] = None
json.dump(p, open(os.path.join(d, "published.json"), "w"), indent=1)
if errors:
    sys.exit("\n".join(errors))
EOF
        die "the release metadata does not agree with the published image"
    log "published image firmware-bitbox02-$BB_EDITION.$v.signed.bin sha256 $(jq -r .sha256 "$dir/published.json"), unsigned $(jq -r .unsigned_sha256 "$dir/published.json")"
    log "as the assertion says (commit $(jq -r .source_commit "$dir/published.json"); GPG: $(jq -r '[.assertion_signatures[] | "\(.signer) \(.status)"] | join(", ")' "$dir/published.json")); Nova file same unsigned binary: $(jq -r .nova_same_unsigned "$dir/published.json")"
}

# build.sh's checkout: the tag with submodules, then every tag (the build reads them to decide
# on pre-release version metadata). The tag must resolve to the assertion's commit; its GPG
# signature is checked with the keys of releases/pubkeys.
t_source() {
    local tag rev want src
    tag=$(bb_tag)
    src=$(bb_src)
    want=$(jq -r '.source_commit // ""' "$RUN/published/published.json")
    rev=$(git_checkout "$BB_REPO" "$tag" "$src" "$want")
    [ -n "$want" ] || warn "no assertion names the source commit; the tag is the only link"
    git -C "$src" submodule update --init --recursive --quiet
    git -C "$src" fetch --quiet --tags
    git -C "$src" submodule status --recursive >"$RUN/submodules.txt"
    local tagsig=unchecked
    if command -v gpg >/dev/null 2>&1 && ls "$RUN"/published/pubkeys/*.asc >/dev/null 2>&1; then
        local gh=$RUN/gnupg
        rm -rf "$gh"
        mkdir -m 700 "$gh"
        GNUPGHOME=$gh gpg --quiet --import "$RUN"/published/pubkeys/*.asc >/dev/null 2>&1 || true
        if GNUPGHOME=$gh git -C "$src" verify-tag "$tag" >"$RUN/tag-verify.txt" 2>&1; then
            tagsig=good
        else
            tagsig=bad
        fi
        rm -rf "$gh"
    fi
    jq -n --arg repo "$BB_REPO" --arg tag "$tag" --arg commit "$rev" \
        --arg tagobj "$(git -C "$src" rev-parse "refs/tags/$tag" 2>/dev/null || true)" \
        --arg tagsig "$tagsig" --rawfile subs "$RUN/submodules.txt" \
        '{repo: $repo, tag: $tag, commit: $commit, tag_object: $tagobj, tag_signature: $tagsig,
          submodules: ($subs | split("\n") | map(select(length > 0) | ltrimstr(" ")))}' >"$RUN/source.json"
    [ "$tagsig" != bad ] || die "the tag's GPG signature does not verify with releases/pubkeys (see $RUN/tag-verify.txt)"
    grep -q '^EDITION ?=' "$src/Makefile" ||
        die "this target builds releases whose Makefile takes EDITION= (v9.28.0 and later)"
    log "source $tag at $rev${want:+ (the commit the assertion names)}, tag signature $tagsig"
}

# The build environment: the vendor's container of this source's .containerversion, as a root
# filesystem under work/env (shared by the runs that use the same version).
bb_env() {
    local ver ref dir
    ver=$(cat "$(bb_src)/.containerversion")
    ref=$BB_CONTAINER_REPO:$ver
    dir=$HWW_WORK/env/bitbox02-firmware_v2-$ver
    mkdir -p "$HWW_WORK/env"
    (
        flock 9
        if [ ! -f "$dir/image.json" ]; then
            log "pull the build container $ref into $dir"
            rm -rf "$dir"
            hwwpy oci pull "$ref" --out "$dir" >&2 || die "cannot pull $ref"
        fi
    ) 9>"$HWW_WORK/env/.bitbox02-$ver.lock"
    [ -f "$dir/image.json" ] || die "no build container in $dir"
    echo "$dir"
}

# bb_in_env OUT SCRIPT: run SCRIPT (bash) in the build container, the checkout at /bb02 (as
# build.sh mounts it), OUT at /hww and lib/container at /hww-lib (read-only). The container's
# file system is a throw-away overlay, as docker run --rm's; no network (Cargo runs --offline).
bb_in_env() {
    local out=$1 script=$2 env
    need bwrap
    env=$(bb_env)
    local args=(--unshare-user --uid 0 --gid 0 --unshare-net --unshare-pid --unshare-ipc --unshare-uts
        --hostname bitbox02-build --die-with-parent --new-session
        --overlay-src "$env/rootfs" --tmp-overlay / --proc /proc --dev /dev
        --bind "$(bb_src)" /bb02 --bind "$out" /hww --ro-bind "$HWW_ROOT/lib/container" /hww-lib
        --clearenv --setenv HOME /root --setenv HOSTNAME bitbox02-build)
    local e
    while IFS= read -r e; do
        args+=(--setenv "${e%%=*}" "${e#*=}")
    done < <(jq -r '.env[]' "$env/image.json")
    bwrap "${args[@]}" /bin/bash "$script"
}

bb_env_record() {
    local env
    env=$(bb_env)
    jq '{reference, manifest_digest, config_digest, created, layers}' "$env/image.json"
}

# The vendor's build: build.sh's command in the container, from a clean tree.
bb_official_build() {
    local src
    src=$(bb_src)
    if [ -f "$RUN/official.ok" ]; then
        log "official build already done"
        return
    fi
    mkdir -p "$RUN/official"
    cat >"$RUN/official/.build.sh" <<EOF
set -e
git config --global --add safe.directory /bb02
cd /bb02
make clean >/dev/null
make firmware EDITION=$BB_MAKE_EDITION
cp $BB_BUILD_DIR/bin/$BB_FW.bin $BB_BUILD_DIR/bin/$BB_FW.elf /hww/
EOF
    log "official build: make firmware EDITION=$BB_MAKE_EDITION in $BB_CONTAINER_REPO:$(cat "$src/.containerversion") (log: $RUN/official-build.log)"
    bb_in_env "$RUN/official" /hww/.build.sh </dev/null >"$RUN/official-build.log" 2>&1 ||
        die "official build failed, see $RUN/official-build.log"
    local got want
    got=$(sha256 "$RUN/official/$BB_FW.bin")
    want=$(jq -r .unsigned_sha256 "$RUN/published/published.json")
    jq -n --arg got "$got" --arg want "$want" --argjson env "$(bb_env_record)" \
        --arg cmd "make firmware EDITION=$BB_MAKE_EDITION" \
        '{environment: $env, command: $cmd, unsigned_sha256: $got, published_unsigned_sha256: $want, reproduces: ($got == $want)}' \
        >"$RUN/official.json"
    if [ "$got" = "$want" ]; then
        log "official build reproduces the published unsigned binary ($got)"
    else
        warn "official build $got differs from the published unsigned binary $want"
    fi
    touch "$RUN/official.ok"
}

# The instrumented rebuild: the same command from a clean tree (make clean), with the compiler
# and archiver wrappers first on PATH. They catch CMake's calls (arm.cmake names
# arm-none-eabi-gcc and arm-none-eabi-gcc-ar) and those of the cc crate in Cargo build scripts
# (secp256k1-zkp, fatfs: for thumbv7em-none-eabi it calls arm-none-eabi-gcc/-ar, as
# scripts/bootstrap-cargo-config sets CC_ only for the thumbv8m target).
bb_instrumented_build() {
    if [ -f "$RUN/build/bundle/manifest.tsv" ]; then
        log "instrumented build already done"
        return
    fi
    rm -rf "$RUN/build"
    mkdir -p "$RUN/build"
    cat >"$RUN/build/.build.sh" <<EOF
set -e
git config --global --add safe.directory /bb02
cd /bb02
make clean >/dev/null
mkdir -p /hww/cclog /hww/ccwrap /hww/cargolog
for t in arm-none-eabi-gcc arm-none-eabi-cc arm-none-eabi-gcc-ar arm-none-eabi-ar; do
    ln -s /hww-lib/ccwrap.sh /hww/ccwrap/\$t
done
# cargo too (CMake's find_program finds the wrapper first on PATH): arguments and environment
HWW_REAL_CARGO=\$(command -v cargo)
cp /hww/.cargowrap.sh /hww/ccwrap/cargo
chmod +x /hww/ccwrap/cargo
export HWW_CCLOG=/hww/cclog HWW_CARGOLOG=/hww/cargolog HWW_REAL_CARGO PATH=/hww/ccwrap:\$PATH
make firmware EDITION=$BB_MAKE_EDITION >/hww/build.log 2>&1
unset HWW_CCLOG HWW_CARGOLOG HWW_REAL_CARGO
B=$BB_BUILD_DIR/bin
cp \$B/$BB_FW.bin \$B/$BB_FW.elf \$B/$BB_FW.map /hww/
python3 -I /hww/.members.py /hww/cclog $BB_BUILD_DIR >/hww/members.log
python3 -I /hww-lib/export_bundle.py --log /hww/cclog --elf \$B/$BB_FW.elf --map \$B/$BB_FW.map --out /hww/bundle
python3 -I /hww/.rust.py /hww/cargolog /hww/rust-in
python3 -I /hww-lib/export_rust.py --messages /hww/rust-in/cargo-messages.json \\
    --metadata /hww/rust-in/cargo-metadata.json --cfg /hww/rust-in/rust-cfg.txt \\
    --crate bitbox02_rust_c --out /hww/bundle
EOF
    # Not a shell script: sh drops variables whose names are not identifiers from the
    # environment it passes on, and the build sets CFLAGS_thumbv7em-none-eabi for the cc crate.
    cat >"$RUN/build/.cargowrap.sh" <<'EOF'
#!/usr/bin/python3 -I
# cargo, logged: working directory and arguments (NUL-separated), and the environment.
import os, sys, tempfile
log = os.environ.get("HWW_CARGOLOG")
if log:
    fd, f = tempfile.mkstemp(prefix="c.", dir=log)
    with os.fdopen(fd, "wb") as out:
        out.write(b"".join(x.encode() + b"\0" for x in [os.getcwd()] + sys.argv[1:]))
    with open(f + ".env", "wb") as out:
        out.write(b"".join(k.encode() + b"=" + v.encode() + b"\0" for k, v in os.environ.items()))
os.execv(os.environ["HWW_REAL_CARGO"], [os.environ["HWW_REAL_CARGO"]] + sys.argv[1:])
EOF
    # Cargo's view of the Rust library's build, for cverif: the logged `cargo rustc ...
    # --crate-type=staticlib` run again as it ran (directory, environment) with
    # --message-format=json (nothing is rebuilt: the library must be the same before and
    # after); `cargo metadata` of its manifest; `rustc --print cfg` for its target with the
    # build's RUSTFLAGS.
    cat >"$RUN/build/.rust.py" <<'EOF'
import glob, hashlib, json, os, subprocess, sys
log, out = sys.argv[1:]
os.makedirs(out, exist_ok=True)
calls = []
for f in sorted(glob.glob(os.path.join(log, "c.*"))):
    if f.endswith(".env"):
        continue
    parts = open(f, "rb").read().split(b"\0")[:-1]
    env = dict(x.decode().split("=", 1) for x in open(f + ".env", "rb").read().split(b"\0") if b"=" in x)
    calls.append((parts[0].decode(), [x.decode() for x in parts[1:]], env))
lib = [c for c in calls if "--crate-type=staticlib" in c[1]]
if len(lib) != 1:
    sys.exit("expected one cargo call building the static library, found %d" % len(lib))
cwd, args, env = lib[0]
env["PATH"] = ":".join(p for p in env["PATH"].split(":") if p != "/hww/ccwrap")
for k in ("HWW_CARGOLOG", "HWW_CCLOG", "HWW_REAL_CARGO"):
    env.pop(k, None)
def opt(name):
    for i, x in enumerate(args):
        if x == name:
            return args[i + 1]
        if x.startswith(name + "="):
            return x.split("=", 1)[1]
tdir, target, manifest = opt("--target-dir"), opt("--target"), opt("--manifest-path")
profile = "release" if "--release" in args else "debug"
built = sorted(glob.glob(os.path.join(tdir, target, profile, "lib*.a")))
def digest():
    return {p: hashlib.sha256(open(p, "rb").read()).hexdigest() for p in built}
before = digest()
with open(os.path.join(out, "cargo-messages.json"), "w") as f:
    subprocess.run(["cargo"] + args + ["--message-format=json"], cwd=cwd, env=env, stdout=f, check=True)
if digest() != before:
    sys.exit("running cargo again changed %s" % built)
with open(os.path.join(out, "cargo-metadata.json"), "w") as f:
    subprocess.run(["cargo", "metadata", "--format-version=1", "--offline", "--manifest-path", manifest],
                   cwd=cwd, env=env, stdout=f, check=True)
with open(os.path.join(out, "rust-cfg.txt"), "w") as f:
    subprocess.run(["rustc", "--print", "cfg", "--target", target] + env.get("RUSTFLAGS", "").split(),
                   cwd=cwd, env=env, stdout=f, check=True)
json.dump({"directory": cwd, "arguments": args, "rustflags": env.get("RUSTFLAGS"), "library": before},
          open(os.path.join(out, "cargo-call.json"), "w"), indent=1)
EOF
    # The Rust static library (lib<fw>_rust_c.a, written by rustc) holds the objects of the
    # cc crate's archives (libsecp256k1.a, ...) under their member names: log one archiver
    # call per such member, naming the archive the firmware links, so that export_bundle
    # traces the member to its compile call.
    cat >"$RUN/build/.members.py" <<'EOF'
import glob, os, sys
sys.path.insert(0, "/hww-lib")
import export_bundle as eb
log, bdir = sys.argv[1:]
invs = eb.read_log(log)
compiles = {}
for inv in invs:
    if eb.classify(inv) == "compile":
        compiles[os.path.realpath(eb.compile_output(inv))] = inv
members = {}
for inv in invs:
    if eb.classify(inv) == "ar":
        a = inv["args"]
        for m in a[2:]:
            p = os.path.realpath(eb.absp(inv["directory"], m))
            if p in compiles:
                members.setdefault(os.path.basename(p), set()).add(p)
def names(path):
    b = open(path, "rb").read()
    out, i, tab = [], 8, b""
    while i + 60 <= len(b):
        h = b[i:i + 60]
        n = h[:16].decode().strip()
        size = int(h[48:58])
        if n == "//":
            tab = b[i + 60:i + 60 + size]
        elif n.startswith("/") and n[1:].isdigit():
            o = int(n[1:])
            out.append(tab[o:tab.index(b"\n", o)].decode().rstrip("/"))
        elif n not in ("/", "/SYM64/"):
            out.append(n.rstrip("/"))
        i += 60 + size + (size & 1)
    return out
for lib in glob.glob(os.path.join(bdir, "lib", "*_rust_c.a")):
    lib = os.path.realpath(lib)
    for n in names(lib):
        objs = members.get(n, set())
        if len(objs) == 1:
            obj = objs.pop()
            f = os.path.join(log, "zz-rust-member.%s.%s" % (os.path.basename(lib), n))
            with open(f, "wb") as fh:
                fh.write(b"\0".join(x.encode() for x in [os.path.dirname(lib), "arm-none-eabi-ar", "q", lib, obj]) + b"\0")
            print("%s(%s) <- %s" % (lib, n, obj))
        elif len(objs) > 1:
            print("%s(%s): ambiguous: %s" % (lib, n, sorted(objs)))
EOF
    log "instrumented rebuild (log: $RUN/build/run.log)"
    bb_in_env "$RUN/build" /hww/.build.sh </dev/null >"$RUN/build/run.log" 2>&1 ||
        die "instrumented rebuild failed, see $RUN/build/run.log and $RUN/build/build.log"
    cmp -s "$RUN/build/$BB_FW.bin" "$RUN/official/$BB_FW.bin" ||
        die "the instrumented rebuild differs from the official build"
    log "instrumented rebuild is identical to the official build; bundle: $(jq length "$RUN/build/bundle/compile_commands.json") units"
}

t_build() {
    bb_official_build
    bb_instrumented_build
}

t_extract() {
    local ex=$RUN/extract src official same=false
    src=$(bb_src)
    official=$RUN/official/$BB_FW.bin
    hwwpy fwimage bitbox02 "$RUN/published/image.bin" --out "$ex" --code-addr "$BB_CODE_ADDR" \
        --root-keys "$src/src/bootloader/bootloader.c" ||
        die "the published image does not parse"
    [ "$(jq -r .signatures_ok "$ex/image.json")" = true ] ||
        die "the published image's signatures do not verify against the bootloader's root keys"
    [ "$(jq -r .product "$ex/image.json")" = "bitbox02-$BB_EDITION" ] || die "not a bitbox02-$BB_EDITION image"
    cmp -s "$ex/unsigned.bin" "$official" && same=true
    jq --argjson same "$same" --arg built "$(sha256 "$official")" --arg cpu "$BB_CPU" --arg fpu "$BB_FPU" \
        --argjson blen "$(stat -c %s "$official")" \
        '. + {rebuild_identical: $same, rebuild_sha256: $built, rebuild_len: $blen, cpu: $cpu, fpu: $fpu}' \
        "$ex/image.json" >"$ex/image.json.new" && mv "$ex/image.json.new" "$ex/image.json"
    log "signed file: $(jq -r .product "$ex/image.json"), monotonic version $(jq .monotonic_version "$ex/image.json"), signing keys certified by 2 of 3 root keys, firmware signed by 2 of 3 signing keys; startup hash $(jq -r .firmware_hash_shown "$ex/image.json")"
    if $same; then
        log "published image (588-byte signature prefix removed) is byte-identical to the reproducible build"
    else
        warn "published image differs from the reproducible build ($(cmp -l "$ex/unsigned.bin" "$official" 2>/dev/null | wc -l) bytes differ; sizes $(stat -c %s "$ex/unsigned.bin") / $(stat -c %s "$official"))"
    fi
    hwwpy fwimage transplant "$RUN/build/bundle/firmware.elf" "$ex/unsigned.bin" \
        --code-addr "$BB_CODE_ADDR" --outside-ok --out "$ex/firmware.elf"
    [ "$(jq '[.outside[] | select(.code)] | length' "$ex/firmware.elf.json")" = 0 ] ||
        die "a code section is outside the published image"
    jq --slurpfile t "$ex/firmware.elf.json" '. + {elf: "firmware.elf", transplant: $t[0]}' \
        "$ex/image.json" >"$ex/image.json.new" && mv "$ex/image.json.new" "$ex/image.json"
    local gaps
    gaps=$(jq '[.uncovered[] | select(.all_ff | not)] | length' "$ex/firmware.elf.json")
    [ "$gaps" = 0 ] || die "$gaps range(s) of the published image are in no section of the ELF"
    log "transplanted: $(jq '[.sections[].bytes_changed] | add' "$ex/firmware.elf.json") bytes differ from the rebuild"
    hwwpy linkmap --run "$RUN" >"$ex/composition.txt" || warn "linkmap failed"
}

t_verify() {
    # All units in one run (cross-unit inlining under LTO needs them together). cverif 0.2.3/0.2.4
    # held each unit's reading (~1.3 GB with the SAMD51 headers) and ran out of 96 GB
    # (KarpelesLab/cverif#199, fixed in 0.2.5); HWW_MAX_UNITS=32 splits the run if needed.
    export HWW_MAX_UNITS=${HWW_MAX_UNITS:-0}
    # shellcheck disable=SC2086
    hwwpy verify --run "$RUN" --cverif "$(cverif_bin)" --jobs "$HWW_JOBS" ${HWW_VERIFY_ARGS:-}
}

t_report() {
    hwwpy report --run "$RUN" --out "$RESULTS" --target "$TARGET" --version "$VERSION"
}
