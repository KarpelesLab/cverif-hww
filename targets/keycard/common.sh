# Keycard Shell (Keycard / Status, keycard-tech/keycard-shell): shared steps. Sourced by
# targets/keycard/<name>.sh, which sets
#   KC_ROLE   multi | btc | bootloader: which published image
# See docs/vendors/keycard-shell.md.
#
# Published per release (GitHub): the signed firmware images (uploaded by hand, production
# key), and, uploaded by the release's CI run (.github/workflows/build.yml, a build from the
# tag), the bootloader binary and shellos-v<version>-sha256.txt: the firmware hash
# (tools/firmware-hash.py: sha256 of the image padded to 608 KiB, the 64 signature bytes at
# offset 588 left out) of the CI's own build of each firmware, and the bootloader's sha256.
# The release body links that CI run, whose head commit is the source commit.
#
# Build: the README's and the CI's procedure (no container: ubuntu-latest, cmake and ninja,
# the Arm GNU toolchain that tools/download-toolchain.sh fetches, the Python tools through uv),
# run here in a user namespace (bubblewrap) over the host's /usr, at the CI's checkout path.
# The toolchain tarball is pinned by sha256 here (the vendor's script checks none); uv is a
# pinned release.
# shellcheck shell=bash

KC_GH=keycard-tech/keycard-shell
KC_REPO=https://github.com/$KC_GH.git
# Where GitHub Actions checks the repository out (the release's CI build ran there).
KC_PATH=/home/runner/work/keycard-shell/keycard-shell
# stm32/STM32H573VITX_FLASH.ld: firmware at 0x08008000 (FW_SIGNATURE defined), bootloader at
# 0x08000000. CMakeLists.txt: -mcpu=cortex-m33 -mfpu=fpv5-sp-d16 -mfloat-abi=hard.
KC_CPU=cortex-m33
KC_FPU=fpv5-sp-d16
# Arm GNU toolchains the vendor's tools/download-toolchain.sh may fetch (cmake/arm-gcc.cmake
# names the version), with the sha256 Arm publishes (<tarball>.sha256asc).
declare -gA KC_TOOLCHAIN_SHA256=(
    [15.2.rel1]=597893282ac8c6ab1a4073977f2362990184599643b4c5ee34870a8215783a16
)
KC_UV_VERSION=0.14.0
KC_UV_SHA256=faea6f7a44be208b108a0356a889cad02491e558920276c8622cf8c9d2caca08

case $KC_ROLE in
    multi)
        KC_KIND=firmware KC_ELF=shellos.elf KC_BIN=shellos.bin KC_CODE_ADDR=08008000
        KC_ASSET_RE='^shellos-[0-9]{8}-%s\.bin$' KC_HASH_RE='^shellos-[0-9]{8}-%s\.bin$' ;;
    btc)
        # v1.5.2: shellos-experimental-<date>-<v>-btc-only.bin; from v1.5.3 without "experimental-".
        # The sha256 file names it shellos-btc-<date>-<v>.bin.
        KC_KIND=firmware KC_ELF=shellos-btc.elf KC_BIN=shellos-btc.bin KC_CODE_ADDR=08008000
        KC_ASSET_RE='^shellos-(experimental-)?[0-9]{8}-%s-btc-only\.bin$' KC_HASH_RE='^shellos-btc-[0-9]{8}-%s\.bin$' ;;
    bootloader)
        KC_KIND=bootloader KC_ELF=shellos-bootloader.elf KC_BIN=shellos-bootloader.bin KC_CODE_ADDR=08000000
        KC_ASSET_RE='^shellos-bootloader-[0-9]{8}-%s\.bin$' KC_HASH_RE='^shellos-bootloader-[0-9]{8}-%s\.bin$' ;;
    *) die "KC_ROLE must be multi, btc or bootloader" ;;
esac

# Constant-time specs: app/crypto is trezor-crypto lineage.
CT_SPECS=${CT_SPECS:-"trezor-crypto"}

kc_tag() { echo "v$VERSION"; }
kc_src() { echo "$RUN/src/keycard-shell"; }

kc_gh_api() {
    if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
        gh api "$1"
    else
        curl -fsSL -H 'Accept: application/vnd.github+json' "https://api.github.com/$1"
    fi
}

# Releases with the image of this target and the sha256 file the CI attaches (from v1.4.0).
t_releases() {
    local page=1 p
    while :; do
        p=$(kc_gh_api "repos/$KC_GH/releases?per_page=100&page=$page")
        [ "$(jq length <<<"$p")" -gt 0 ] || break
        jq -r --arg re "$KC_ASSET_RE" '.[] | select(.draft | not)
            | (.tag_name | ltrimstr("v")) as $v
            | ($v | gsub("\\."; "\\.")) as $ve
            | select(any(.assets[]; .name | test($re | sub("%s"; $ve))))
            | select(any(.assets[]; .name == "shellos-v\($v)-sha256.txt"))
            | "\($v) \(.tag_name) \(.published_at)"' <<<"$p"
        page=$((page + 1))
    done
}

# The image, the CI's sha256 file, and the CI run the release body links (its head commit).
t_fetch() {
    local dir=$RUN/published tag
    tag=$(kc_tag)
    mkdir -p "$dir"
    kc_gh_api "repos/$KC_GH/releases/tags/$tag" >"$dir/release.json.new" || die "no GitHub release $tag"
    mv "$dir/release.json.new" "$dir/release.json"
    local ve asset hfile url digest run_id
    ve=${VERSION//./\\.}
    # shellcheck disable=SC2059
    asset=$(jq -r --arg re "$(printf "$KC_ASSET_RE" "$ve")" '[.assets[] | select(.name | test($re)) | .name] | first // ""' "$dir/release.json")
    [ -n "$asset" ] || die "release $tag has no asset matching $KC_ASSET_RE"
    hfile=shellos-v$VERSION-sha256.txt
    for f in "$asset" "$hfile"; do
        url=$(jq -r --arg a "$f" '.assets[] | select(.name == $a) | .browser_download_url' "$dir/release.json")
        [ -n "$url" ] || die "release $tag has no $f"
        digest=$(jq -r --arg a "$f" '.assets[] | select(.name == $a) | .digest // ""' "$dir/release.json")
        fetch "$url" "$dir/$f" "${digest#sha256:}"
    done
    ln -sf "$asset" "$dir/image.bin"
    run_id=$(jq -r '.body // "" | capture("actions/runs/(?<id>[0-9]+)").id // ""' "$dir/release.json")
    if [ -n "$run_id" ]; then
        kc_gh_api "repos/$KC_GH/actions/runs/$run_id" >"$dir/ci-run.json.new" || die "cannot read CI run $run_id"
        mv "$dir/ci-run.json.new" "$dir/ci-run.json"
    else
        rm -f "$dir/ci-run.json"
    fi
    # shellcheck disable=SC2059
    python3 -I - "$HWW_ROOT/lib/hww" "$dir" "$asset" "$hfile" "$(printf "$KC_HASH_RE" "$ve")" "$KC_KIND" <<'EOF' ||
import hashlib, json, os, re, sys
lib, d, asset, hfile, hre, kind = sys.argv[1:]
sys.path.insert(0, lib)
import keycard
r = json.load(open(os.path.join(d, "release.json")))
data = open(os.path.join(d, asset), "rb").read()
p = {"url": next(a["browser_download_url"] for a in r["assets"] if a["name"] == asset), "file": asset,
     "sha256": hashlib.sha256(data).hexdigest(),
     "github_digest": next((a.get("digest") for a in r["assets"] if a["name"] == asset), None),
     "release_url": r["html_url"], "published_at": r["published_at"], "release_author": r["author"]["login"],
     "target_commitish": r["target_commitish"], "assets": [a["name"] for a in r["assets"]],
     "hash_file": hfile, "hash_kind": "firmware-hash.py" if kind == "firmware" else "sha256"}
errors = []
lines = {}
for l in open(os.path.join(d, hfile)):
    m = re.match(r"^([0-9a-f]{64})\s+\*?(\S+)\s*$", l)
    if m:
        lines[m.group(2)] = m.group(1)
names = [n for n in lines if re.match(hre, n)]
if len(names) != 1:
    errors.append("%s: %d lines match %s" % (hfile, len(names), hre))
    p["hash_file_name"] = p["published_hash"] = None
else:
    p["hash_file_name"] = names[0]
    p["published_hash"] = lines[names[0]]
got = keycard.fw_hash(data) if kind == "firmware" else p["sha256"]
p["image_hash"] = got
if p["published_hash"] and got != p["published_hash"]:
    errors.append("the image's %s hash is %s, %s gives %s" % (p["hash_kind"], got, hfile, p["published_hash"]))
ci = os.path.join(d, "ci-run.json")
p["source_commit"] = None
if os.path.exists(ci):
    c = json.load(open(ci))
    p["ci_run"] = {k: c.get(k) for k in ("html_url", "path", "event", "head_branch", "head_sha", "conclusion", "created_at")}
    if c.get("path") != ".github/workflows/build.yml" or c.get("conclusion") != "success":
        errors.append("the CI run the release links is not a successful build.yml run: %s %s" % (c.get("path"), c.get("conclusion")))
    elif c.get("head_branch") != r["tag_name"]:
        errors.append("the CI run built %s, not %s" % (c.get("head_branch"), r["tag_name"]))
    else:
        p["source_commit"] = c.get("head_sha")
json.dump(p, open(os.path.join(d, "published.json"), "w"), indent=1)
if errors:
    sys.exit("\n".join(errors))
EOF
        die "the release metadata does not agree with the published image"
    log "published $asset sha256 $(jq -r .sha256 "$dir/published.json"); its $(jq -r .hash_kind "$dir/published.json") hash $(jq -r .image_hash "$dir/published.json") is the one $hfile gives; CI run commit $(jq -r '.source_commit // "none"' "$dir/published.json")"
}

t_source() {
    local tag rev want src
    tag=$(kc_tag)
    src=$(kc_src)
    want=$(jq -r '.source_commit // ""' "$RUN/published/published.json")
    rev=$(git_checkout "$KC_REPO" "$tag" "$src" "$want")
    [ -n "$want" ] || warn "the release links no CI run; the tag is the only link to the source"
    jq -n --arg repo "$KC_REPO" --arg tag "$tag" --arg commit "$rev" \
        --arg tagobj "$(git -C "$src" rev-parse "refs/tags/$tag" 2>/dev/null || true)" \
        '{repo: $repo, tag: $tag, commit: $commit, tag_object: $tagobj, submodules: []}' >"$RUN/source.json"
    log "source $tag at $rev${want:+ (the commit the CI run of the release built)}"
}

# The Arm toolchain the checkout's cmake/arm-gcc.cmake names, extracted once under
# work/tools as tools/download-toolchain.sh would (top directory renamed to
# arm-gnu-toolchain-<version>). Prints its path.
kc_toolchain() {
    local ver want dir tarball name
    ver=$(sed -n 's/^set(ARM_TOOLCHAIN_VERSION \([^)]*\))/\1/p' "$(kc_src)/cmake/arm-gcc.cmake")
    [ -n "$ver" ] || die "no ARM_TOOLCHAIN_VERSION in cmake/arm-gcc.cmake"
    want=${KC_TOOLCHAIN_SHA256[$ver]:-}
    [ -n "$want" ] || die "toolchain $ver: no sha256 pinned in targets/keycard/common.sh"
    name=arm-gnu-toolchain-$ver-x86_64-arm-none-eabi
    tarball=$HWW_WORK/cache/$name.tar.xz
    dir=$HWW_WORK/tools/keycard-$ver/arm-gnu-toolchain-$ver
    mkdir -p "$HWW_WORK/tools"
    (
        flock 9
        if [ ! -x "$dir/bin/arm-none-eabi-gcc" ]; then
            fetch "https://developer.arm.com/-/media/Files/downloads/gnu/$ver/binrel/$name.tar.xz" "$tarball" "$want"
            rm -rf "$HWW_WORK/tools/keycard-$ver"
            mkdir -p "$HWW_WORK/tools/keycard-$ver/x"
            tar -xf "$tarball" -C "$HWW_WORK/tools/keycard-$ver/x"
            mv "$HWW_WORK/tools/keycard-$ver/x/$name" "$dir"
            rmdir "$HWW_WORK/tools/keycard-$ver/x"
        fi
    ) 9>"$HWW_WORK/tools/.keycard-$ver.lock"
    [ -x "$dir/bin/arm-none-eabi-gcc" ] || die "no toolchain in $dir"
    echo "$dir"
}

# The pinned uv (static build). Prints the directory holding it.
kc_uv() {
    local dir=$HWW_WORK/tools/uv-$KC_UV_VERSION tarball=$HWW_WORK/cache/uv-$KC_UV_VERSION-x86_64-unknown-linux-musl.tar.gz
    if [ ! -x "$dir/uv" ]; then
        fetch "https://github.com/astral-sh/uv/releases/download/$KC_UV_VERSION/uv-x86_64-unknown-linux-musl.tar.gz" \
            "$tarball" "$KC_UV_SHA256"
        mkdir -p "$dir.part"
        tar -xzf "$tarball" -C "$dir.part" --strip-components=1
        rm -rf "$dir" && mv "$dir.part" "$dir"
    fi
    echo "$dir"
}

# kc_bwrap [--net] BIND... -- CMD...: run CMD in a user namespace (bubblewrap) that sees the
# host's /usr and /etc read-only, a private /tmp, and the given binds ("SRC:DST" read-write,
# "SRC:DST:ro" read-only). No network unless --net.
kc_bwrap() {
    need bwrap
    local args=(--unshare-all --die-with-parent --new-session --dev /dev --proc /proc --tmpfs /tmp
        --ro-bind /usr /usr --ro-bind /etc /etc --clearenv
        --setenv HOME /tmp --setenv LC_ALL C --setenv TZ UTC
        --setenv UV_CACHE_DIR /uvcache --setenv UV_PYTHON_DOWNLOADS never)
    if [ "${1:-}" = --net ]; then
        args+=(--share-net)
        shift
    fi
    local d
    for d in /bin /sbin /lib /lib64 /lib32; do
        if [ -L "$d" ]; then
            args+=(--symlink "$(readlink "$d")" "$d")
        elif [ -d "$d" ]; then
            args+=(--ro-bind "$d" "$d")
        fi
    done
    mkdir -p "$HWW_WORK/cache/keycard-uv"
    args+=(--bind "$HWW_WORK/cache/keycard-uv" /uvcache --ro-bind "$(kc_uv)" /opt/uv --setenv PATH /opt/uv:/usr/local/bin:/usr/bin:/bin)
    while [ $# -gt 0 ] && [ "$1" != -- ]; do
        local src=${1%%:*} rest=${1#*:} dst mode=rw
        dst=${rest%%:*}
        [ "$rest" != "$dst" ] && mode=${rest#*:}
        if [ "$mode" = ro ]; then args+=(--ro-bind "$src" "$dst"); else args+=(--bind "$src" "$dst"); fi
        shift
    done
    shift
    bwrap "${args[@]}" "$@"
}

# The vendor's build (README "Building the firmware", .github/workflows/build.yml), in the
# checkout at the CI's path: uv venv && uv sync (with network: PyPI), then without network a
# deployment/ directory with a throw-away key pair as the CI makes (openssl rand), cmake
# --preset=release, cmake --build --preset=release. The toolchain is mounted where the
# download script puts it. All three images (and the test app) come out of the one build.
kc_official_build() {
    local src tc
    src=$(kc_src)
    if [ -f "$RUN/official.ok" ]; then
        log "official build already done"
        return
    fi
    tc=$(kc_toolchain)
    rm -rf "${src:?}/build" "$src/deployment" "$src/.venv"
    mkdir -p "$src/toolchain/$(basename "$tc")"
    log "official build: uv sync, cmake --preset=release, cmake --build --preset=release (log: $RUN/official-build.log)"
    {
        kc_bwrap --net "$src:$KC_PATH" "$tc:$KC_PATH/toolchain/$(basename "$tc"):ro" -- \
            --chdir "$KC_PATH" /bin/sh -c 'set -e; uv venv; uv sync'
        kc_bwrap "$src:$KC_PATH" "$tc:$KC_PATH/toolchain/$(basename "$tc"):ro" -- \
            --chdir "$KC_PATH" /bin/sh -c 'set -e
                mkdir -p deployment
                openssl rand -hex 32 >deployment/fw-test-key.txt
                openssl rand -hex 64 >deployment/bootloader-pubkey.txt
                cmake --preset=release
                cmake --build --preset=release'
    } </dev/null >"$RUN/official-build.log" 2>&1 || die "official build failed, see $RUN/official-build.log"
    local b
    for b in shellos.bin shellos-btc.bin shellos-bootloader.bin; do
        [ -s "$src/build/$b" ] || die "the official build left no build/$b"
    done
    # The vendor's check: the firmware hash of the build, as the CI computes it for the sha256 file.
    # The bootloader's 64-byte key at offset 588 is random in every build (the CI's too): its
    # sha256 is compared with that key zeroed on both sides.
    local got want
    if [ "$KC_KIND" = firmware ]; then
        got=$(hwwpy keycard fwhash "$src/build/$KC_BIN")
        want=$(jq -r .published_hash "$RUN/published/published.json")
    else
        got=$(hwwpy keycard keyless "$src/build/$KC_BIN")
        want=$(hwwpy keycard keyless "$RUN/published/image.bin")
    fi
    jq -n --arg got "$got" --arg want "$want" --arg bin "$KC_BIN" --arg tc "$(basename "$tc")" \
        --arg cmake "$(cmake --version | head -1)" --arg uv "$KC_UV_VERSION" \
        '{file: $bin, hash: $got, published_hash: $want, reproduces: ($got == $want), toolchain: $tc, cmake: $cmake, uv: $uv}' \
        >"$RUN/official.json"
    if [ "$got" = "$want" ]; then
        log "official build: build/$KC_BIN has the published image's hash ($got$([ "$KC_KIND" = firmware ] || echo ", key zeroed"))"
    else
        warn "official build: build/$KC_BIN hash $got, the published image's is $want"
    fi
    touch "$RUN/official.ok"
}

# The instrumented rebuild: a copy of the checkout (with the official build's .venv, uv.lock
# and deployment/ keys) at the same path, the same cmake commands, with the toolchain
# directory cmake/arm-gcc.cmake points at holding compiler and archiver wrappers (the real
# toolchain at /opt/arm, first on PATH). The post-build step (tools/firmware-sign.py or
# bootloader-perso.py) rewrites section .header of the linked ELF in place (objcopy
# --update-section): the link is replayed afterwards, so that the ELF given to export_bundle
# is the link's output, and that replaying the post-build objcopy on it gives back the build's
# ELF is checked.
kc_instrumented_build() {
    local src tc b tree
    src=$(kc_src)
    b=$RUN/build
    if [ -f "$b/bundle/manifest.tsv" ]; then
        log "instrumented build already done"
        return
    fi
    tc=$(kc_toolchain)
    rm -rf "$b"
    mkdir -p "$b"
    tree=$b/tree
    cp -a "$src" "$tree"
    rm -rf "$tree/build" "$tree/toolchain"
    mkdir -p "$tree/toolchain/$(basename "$tc")/bin"
    local t
    for t in "$tc"/bin/*; do
        t=$(basename "$t")
        case $t in
            arm-none-eabi-gcc|arm-none-eabi-ar) ln -s /hww-lib/ccwrap.sh "$tree/toolchain/$(basename "$tc")/bin/$t" ;;
            *) ln -s "/opt/arm/bin/$t" "$tree/toolchain/$(basename "$tc")/bin/$t" ;;
        esac
    done
    {
        echo "set -e"
        echo "KC_PATH=$KC_PATH ELF=$KC_ELF KIND=$KC_KIND"
        cat <<'EOF'
mkdir -p /hww/cclog
export HWW_CCLOG=/hww/cclog PATH=/opt/arm/bin:$PATH
cd "$KC_PATH"
cmake --preset=release >/hww/build.log 2>&1
cmake --build --preset=release >>/hww/build.log 2>&1
unset HWW_CCLOG
cp build/shellos.bin build/shellos-btc.bin build/shellos-bootloader.bin /hww/
# The link's own output: replay the logged link, then check that the post-build objcopy of
# section .header gives back the ELF the build left.
mv "build/$ELF" "build/$ELF.postbuild"
python3 -I /hww/.relink.py /hww/cclog "$KC_PATH/build/$ELF"
arm-none-eabi-objcopy -O binary --only-section=.header "build/$ELF.postbuild" /hww/header.bin
cp "build/$ELF" /hww/check.elf
arm-none-eabi-objcopy --update-section .header=/hww/header.bin /hww/check.elf /hww/check.elf
cmp "/hww/check.elf" "build/$ELF.postbuild"
rm /hww/check.elf
python3 -I /hww-lib/export_bundle.py --log /hww/cclog --elf "build/$ELF" --out /hww/bundle
python3 -I /hww/.asmpp.py /hww/bundle
EOF
    } >"$b/.instrumented.sh"
    cat >"$b/.relink.py" <<'EOF'
import os, subprocess, sys
logdir, elf = sys.argv[1:]
link = None
for n in sorted(os.listdir(logdir)):
    p = open(os.path.join(logdir, n), "rb").read().split(b"\0")
    if p and p[-1] == b"":
        p.pop()
    p = [x.decode("utf-8", "surrogateescape") for x in p]
    d, tool, args = p[0], p[1], p[2:]
    if "-c" in args or "-E" in args or "-o" not in args:
        continue
    o = args[args.index("-o") + 1]
    if os.path.normpath(os.path.join(d, o)) == elf:
        link = (d, tool, args)
if link is None:
    sys.exit("no logged link of %s" % elf)
subprocess.run([link[1]] + link[2], cwd=link[0], check=True)
EOF
    # Assembly named .s assembled with -x assembler-with-cpp (CMAKE_ASM_FLAGS) goes through the
    # preprocessor: give cverif the preprocessed text, as export_bundle does for .S.
    cat >"$b/.asmpp.py" <<'EOF'
import json, os, subprocess, sys
out = sys.argv[1]
cc = os.path.join(out, "compile_commands.json")
tus = json.load(open(cc))
skip = ("-o", "-MF", "-MT", "-MQ")
for e in tus:
    a = e["arguments"]
    if not e["file"].endswith(".s") or "assembler-with-cpp" not in a:
        continue
    args, i = [], 1
    while i < len(a):
        if a[i] in skip:
            i += 2
            continue
        if a[i] not in ("-c", "-MD", "-MMD", "-MP"):
            args.append(a[i])
        i += 1
    pp = os.path.join(out, "root", e["file"].lstrip("/") + ".pp.s")
    os.makedirs(os.path.dirname(pp), exist_ok=True)
    subprocess.run([a[0]] + args + ["-E", "-P", "-o", pp], cwd=e["directory"], check=True)
    e["preprocessed"] = e["file"] + ".pp.s"
json.dump(tus, open(cc, "w"), indent=1)
EOF
    log "instrumented rebuild (log: $b/bwrap.log, $b/build.log)"
    kc_bwrap "$tree:$KC_PATH" "$tc:/opt/arm:ro" "$HWW_ROOT/lib/container:/hww-lib:ro" "$b:/hww" -- \
        --chdir "$KC_PATH" /bin/sh /hww/.instrumented.sh </dev/null >"$b/bwrap.log" 2>&1 ||
        die "instrumented rebuild failed, see $b/bwrap.log and $b/build.log"
    local f
    for f in shellos.bin shellos-btc.bin shellos-bootloader.bin; do
        cmp -s "$b/$f" "$src/build/$f" || die "the instrumented rebuild's $f differs from the official build's"
    done
    log "instrumented rebuild is identical to the official build; bundle: $(jq length "$b/bundle/compile_commands.json") units"
}

t_build() {
    kc_official_build
    kc_instrumented_build
}

# The published image with the 64 bytes at offset 588 (signature, or the bootloader's key)
# zeroed, against the official build's, zeroed the same way.
t_extract() {
    local ex=$RUN/extract src official same=false
    src=$(kc_src)
    official=$src/build/$KC_BIN
    rm -rf "$ex"
    hwwpy keycard image "$RUN/published/image.bin" --out "$ex" --kind "$KC_KIND" --code-addr "$KC_CODE_ADDR" \
        --hash "$(jq -r .published_hash "$RUN/published/published.json")" ||
        die "the published image does not check out (hash or vector table)"
    hwwpy keycard image "$official" --out "$ex/official" --kind "$KC_KIND" --code-addr "$KC_CODE_ADDR" ||
        die "the official build's image does not check out"
    local ndiff
    ndiff=$(cmp -l "$ex/unsigned.bin" "$ex/official/unsigned.bin" 2>/dev/null | wc -l)
    cmp -s "$ex/unsigned.bin" "$ex/official/unsigned.bin" && same=true
    jq --argjson same "$same" --arg built "$(sha256 "$ex/official/unsigned.bin")" --arg cpu "$KC_CPU" --arg fpu "$KC_FPU" \
        --argjson blen "$(stat -c %s "$official")" \
        '. + {rebuild_identical: $same, rebuild_sha256: $built, rebuild_len: $blen, cpu: $cpu, fpu: $fpu}' \
        "$ex/image.json" >"$ex/image.json.new" && mv "$ex/image.json.new" "$ex/image.json"
    rm -rf "$ex/official"
    if $same; then
        log "published image (64 bytes at offset 588 zeroed) is byte-identical to the reproducible build"
    else
        warn "published image differs from the reproducible build ($ndiff bytes differ; sizes $(stat -c %s "$ex/unsigned.bin") / $(stat -c %s "$official"))"
    fi
    # The published bytes (signature or key included: data) into the link's ELF.
    hwwpy fwimage transplant "$RUN/build/bundle/firmware.elf" "$ex/code.bin" \
        --code-addr "$KC_CODE_ADDR" --out "$ex/firmware.elf"
    jq --slurpfile t "$ex/firmware.elf.json" '. + {elf: "firmware.elf", transplant: $t[0]}' \
        "$ex/image.json" >"$ex/image.json.new" && mv "$ex/image.json.new" "$ex/image.json"
    local gaps
    gaps=$(jq '[.uncovered[] | select(.all_ff | not)] | length' "$ex/firmware.elf.json")
    [ "$gaps" = 0 ] || die "$gaps range(s) of the published image are in no section of the ELF"
    log "transplanted: $(jq '[.sections[].bytes_changed] | add' "$ex/firmware.elf.json") bytes differ from the rebuild"
    hwwpy linkmap --run "$RUN" >"$ex/composition.txt" || warn "linkmap failed"
}

t_verify() {
    # -fhosted: no unit is built with -ffreestanding or -fno-builtin (GCC takes the C
    # library's functions as its built-ins), but the image has no debug information to
    # record it, so cverif 0.2.9 otherwise checks both ways and leaves ~40 functions
    # proved only for a hosted build "not_sure".
    # shellcheck disable=SC2086
    hwwpy verify --run "$RUN" --cverif "$(cverif_bin)" --jobs "$HWW_JOBS" --extra=-fhosted ${HWW_VERIFY_ARGS:-}
}

t_report() {
    hwwpy report --run "$RUN" --out "$RESULTS" --target "$TARGET" --version "$VERSION"
}
