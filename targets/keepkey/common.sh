# KeepKey: shared steps of the firmware targets. Sourced by targets/keepkey/<name>.sh, which sets
#   KK_ASSET        file name of the firmware on the GitHub release
#                   (firmware.keepkey.bin, firmware.keepkey.bitcoin-only.bin)
#   KK_CMAKE_OPTS   extra cmake options of the build (array; -DKK_BITCOIN_ONLY=ON for the
#                   Bitcoin-only image, as its release notes give the command)
# See docs/vendors/keepkey.md.
# shellcheck shell=bash

declare -p KK_CMAKE_OPTS >/dev/null 2>&1 || KK_CMAKE_OPTS=()

KK_GH=keepkey/keepkey-firmware
KK_REPO=https://github.com/$KK_GH.git
# include/keepkey/board/memory.h: FLASH_META_START, the 256-byte header; code follows.
KK_HEADER_ADDR=08060000
KK_CPU=cortex-m3   # cmake/caches/device.cmake: -mcpu=cortex-m3 -msoft-float
# The build environment scripts/build/docker/device/release.sh pins (from v7.14.2 on).
KK_IMAGE_DEFAULT=kktech/firmware@sha256:7438e53933d47d53157ed6d96d864cb208597e62dce26235ace09d1063427fa2

# Constant-time specs: trezor-crypto (KeepKey's fork, deps/crypto/trezor-firmware) is linked.
# KeepKey's storage is its own (lib/firmware/storage.c), not trezor-storage; no secp256k1-zkp.
CT_SPECS=${CT_SPECS:-"trezor-crypto"}

kk_tag() { echo "v$VERSION"; }
kk_src() { echo "$RUN/src/keepkey-firmware"; }

# gh_api PATH: GitHub REST API, through gh when it is set up (higher rate limit), else curl.
kk_gh_api() {
    if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
        gh api "$1"
    else
        curl -fsSL -H 'Accept: application/vnd.github+json' "https://api.github.com/$1"
    fi
}

t_releases() {
    local page=1 p
    while :; do
        p=$(kk_gh_api "repos/$KK_GH/releases?per_page=100&page=$page")
        [ "$(jq length <<<"$p")" -gt 0 ] || break
        jq -r --arg a "$KK_ASSET" '.[] | select(.draft | not) | select(any(.assets[]; .name == $a))
            | "\(.tag_name | ltrimstr("v")) \(.tag_name) \(.published_at)"' <<<"$p"
        page=$((page + 1))
    done
}

# The release of $VERSION: its body states the source commit and the expected payload
# hash (tail -c +257), and from v7.14.1 HASHES.txt repeats them with the full-file hash.
t_fetch() {
    local dir=$RUN/published tag
    tag=$(kk_tag)
    mkdir -p "$dir"
    kk_gh_api "repos/$KK_GH/releases/tags/$tag" >"$dir/release.json.new" || die "no GitHub release $tag"
    mv "$dir/release.json.new" "$dir/release.json"
    local url digest hurl hdigest
    url=$(jq -r --arg a "$KK_ASSET" '.assets[] | select(.name == $a) | .browser_download_url' "$dir/release.json")
    [ -n "$url" ] || die "release $tag has no $KK_ASSET"
    digest=$(jq -r --arg a "$KK_ASSET" '.assets[] | select(.name == $a) | .digest // ""' "$dir/release.json")
    fetch "$url" "$dir/$KK_ASSET" "${digest#sha256:}"
    ln -sf "$KK_ASSET" "$dir/image.bin"
    hurl=$(jq -r '.assets[] | select(.name == "HASHES.txt") | .browser_download_url' "$dir/release.json")
    if [ -n "$hurl" ]; then
        hdigest=$(jq -r '.assets[] | select(.name == "HASHES.txt") | .digest // ""' "$dir/release.json")
        fetch "$hurl" "$dir/HASHES.txt" "${hdigest#sha256:}"
    fi
    # What the release says, and that it agrees with the file and with itself.
    python3 -I - "$dir/release.json" "$dir/$KK_ASSET" "$KK_ASSET" "$dir/HASHES.txt" "$url" "$dir/published.json" <<'EOF' ||
import hashlib, json, os, re, sys
rel, img, asset, hashes, url, out = sys.argv[1:]
r = json.load(open(rel))
data = open(img, "rb").read()
full = hashlib.sha256(data).hexdigest()
payload = hashlib.sha256(data[256:]).hexdigest()
body = r.get("body") or ""
p = {"url": url, "file": asset, "sha256": full, "payload_sha256": payload,
     "github_digest": next((a.get("digest") for a in r["assets"] if a["name"] == asset), None),
     "release_url": r["html_url"], "published_at": r["published_at"],
     "release_author": r["author"]["login"], "target_commitish": r["target_commitish"],
     "assets": [a["name"] for a in r["assets"]]}
errors = []
m = re.search(r"Source commit:\s*`?([0-9a-f]{40})", body)
p["release_source_commit"] = m.group(1) if m else None
m = re.search(r"Expected hash:\s*`?([0-9a-f]{64})", body)
p["release_expected_payload_sha256"] = m.group(1) if m else None
if p["release_expected_payload_sha256"] and p["release_expected_payload_sha256"] != payload:
    errors.append("payload sha256 %s, the release body expects %s" % (payload, p["release_expected_payload_sha256"]))
if os.path.exists(hashes):
    h = open(hashes).read()
    m = re.search(r"Tag commit:\s*([0-9a-f]{40})", h)
    p["hashes_txt_commit"] = m.group(1) if m else None
    sec = h.split(asset, 1)[1] if asset in h else ""
    m = re.search(r"full signed file\)\s*:\s*([0-9a-f]{64})", sec)
    p["hashes_txt_sha256"] = m.group(1) if m else None
    m = re.search(r"payload[^:]*:\s*([0-9a-f]{64})", sec)
    p["hashes_txt_payload_sha256"] = m.group(1) if m else None
    if p["hashes_txt_sha256"] != full:
        errors.append("HASHES.txt gives %s for %s, the file is %s" % (p["hashes_txt_sha256"], asset, full))
    if p["hashes_txt_payload_sha256"] != payload:
        errors.append("HASHES.txt gives payload %s, the file's is %s" % (p["hashes_txt_payload_sha256"], payload))
commits = {c for c in (p["release_source_commit"], p.get("hashes_txt_commit")) if c}
if len(commits) > 1:
    errors.append("the release body and HASHES.txt name different commits: %s" % sorted(commits))
p["source_commit"] = commits.pop() if commits else None
json.dump(p, open(out, "w"), indent=1)
if errors:
    sys.exit("\n".join(errors))
EOF
        die "the release metadata does not agree with the published image"
    log "published image $KK_ASSET sha256 $(jq -r .sha256 "$dir/published.json"), payload $(jq -r .payload_sha256 "$dir/published.json") (as the release body and HASHES.txt say)"
}

t_source() {
    local tag rev want src
    tag=$(kk_tag)
    src=$(kk_src)
    want=$(jq -r '.source_commit // ""' "$RUN/published/published.json")
    rev=$(git_checkout "$KK_REPO" "$tag" "$src" "$want")
    [ -n "$want" ] || warn "the release names no source commit; the tag is the only link"
    # The vendor's procedure: git submodule update --init --recursive.
    git -C "$src" submodule update --init --recursive --quiet
    git -C "$src" submodule status --recursive >"$RUN/submodules.txt"
    jq -n --arg repo "$KK_REPO" --arg tag "$tag" --arg commit "$rev" \
        --arg tagobj "$(git -C "$src" rev-parse "refs/tags/$tag" 2>/dev/null || true)" \
        --rawfile subs "$RUN/submodules.txt" \
        '{repo: $repo, tag: $tag, commit: $commit, tag_object: $tagobj,
          submodules: ($subs | split("\n") | map(select(length > 0) | ltrimstr(" ")))}' >"$RUN/source.json"
    log "source $tag at $rev${want:+ (the commit the release names)}"
}

# The container image release.sh runs (read from the script at the tag).
kk_image() {
    local img
    img=$(sed -n 's/^IMAGETAG=//p' "$(kk_src)/scripts/build/docker/device/release.sh")
    echo "${img:-$KK_IMAGE_DEFAULT}"
}

# The vendor's own reproducible build. Multi-coin: scripts/build/docker/device/release.sh,
# unmodified. With KK_CMAKE_OPTS (Bitcoin-only): the command its release notes give, which
# is release.sh's docker run with the option added. Either way, the outputs land in bin/ of
# the checkout. release.sh's container isn't --rm; the one it leaves is removed here.
kk_official_build() {
    local src
    src=$(kk_src)
    if [ -f "$RUN/official.ok" ]; then
        log "official build already done"
        return
    fi
    rm -rf "${src:?}/bin"
    local img before after
    img=$(kk_image)
    $DOCKER image inspect "$img" >/dev/null 2>&1 || $DOCKER pull "$img" >/dev/null || die "cannot pull $img"
    before=$($DOCKER ps -aq --no-trunc --filter "ancestor=$img" | sort)
    if [ ${#KK_CMAKE_OPTS[@]} -eq 0 ]; then
        log "official build: scripts/build/docker/device/release.sh (log: $RUN/official-build.log)"
        (cd "$src" && bash scripts/build/docker/device/release.sh) </dev/null >"$RUN/official-build.log" 2>&1 ||
            die "official build failed, see $RUN/official-build.log"
    else
        log "official build: release.sh's command with ${KK_CMAKE_OPTS[*]} (log: $RUN/official-build.log)"
        (cd "$src" && $DOCKER run -t -v "$(pwd):/root/keepkey-firmware:z" "$img" /bin/sh -c "\
            mkdir /root/build && cd /root/build && \
            cmake -C /root/keepkey-firmware/cmake/caches/device.cmake /root/keepkey-firmware \
              -DCMAKE_BUILD_TYPE=MinSizeRel ${KK_CMAKE_OPTS[*]} && make && \
            mkdir -p /root/keepkey-firmware/bin && \
            cp bin/*.bin bin/*.elf /root/keepkey-firmware/bin/ && \
            chown -R \`stat -c \"%u:%g\" /root/keepkey-firmware\` /root/keepkey-firmware/bin") \
            </dev/null >"$RUN/official-build.log" 2>&1 || die "official build failed, see $RUN/official-build.log"
    fi
    after=$($DOCKER ps -aq --no-trunc --filter "ancestor=$img" | sort)
    comm -13 <(echo "$before") <(echo "$after") | while read -r c; do
        [ -n "$c" ] && $DOCKER rm "$c" >/dev/null
    done
    [ -s "$src/bin/firmware.keepkey.bin" ] || die "the official build left no bin/firmware.keepkey.bin"
    local got want
    got=$(tail -c +257 "$src/bin/firmware.keepkey.bin" | sha256sum | cut -d' ' -f1)
    want=$(jq -r .payload_sha256 "$RUN/published/published.json")
    jq -n --arg got "$got" --arg want "$want" --arg img "$img" \
        '{image: $img, payload_sha256: $got, published_payload_sha256: $want, reproduces: ($got == $want)}' \
        >"$RUN/official.json"
    if [ "$got" = "$want" ]; then
        log "official build reproduces the published payload ($got)"
    else
        warn "official build payload $got differs from the published $want"
    fi
    touch "$RUN/official.ok"
}

# The instrumented rebuild: the same container, the same paths (/root/keepkey-firmware,
# /root/build) and the same cmake and make, with compiler and archiver wrappers first on
# PATH before cmake runs (cmake records the compiler's path at configure time). libopencm3
# is prebuilt in the image (/root/libopencm3, its Dockerfile's `make`): it is rebuilt here
# the same way with the wrappers on, so that its units come with their sources; the firmware
# links the rebuilt archive, and the rebuild must still be identical to the official build.
kk_instrumented_build() {
    local src
    src=$(kk_src)
    if [ -f "$RUN/build/bundle/manifest.tsv" ]; then
        log "instrumented build already done"
        return
    fi
    rm -rf "$RUN/build"
    mkdir -p "$RUN/build"
    {
        echo "set -e"
        echo "CMAKE_OPTS='${KK_CMAKE_OPTS[*]}'"
        echo "JOBS=$HWW_JOBS"
        cat <<'EOF'
trap 'chown -R "$HOST_UID:$HOST_GID" /hww' EXIT
mkdir -p /hww/cclog /hww/ccwrap
for t in arm-none-eabi-gcc arm-none-eabi-g++ arm-none-eabi-cc arm-none-eabi-c++ arm-none-eabi-ar; do
    ln -s /hww-lib/ccwrap.sh /hww/ccwrap/$t
done
export HWW_CCLOG=/hww/cclog PATH=/hww/ccwrap:$PATH
# libopencm3 as the image's Dockerfile built it (`make` in /root/libopencm3), with the
# wrappers; its archives before and after are kept to compare.
git -C /root/libopencm3 rev-parse HEAD >/hww/libopencm3.commit 2>/dev/null || echo unknown >/hww/libopencm3.commit
git -C /root/libopencm3 status --porcelain --ignored >/hww/libopencm3.status 2>/dev/null || true
mkdir -p /hww/libopencm3-image && cp /root/libopencm3/lib/*.a /hww/libopencm3-image/
(cd /root/libopencm3 && make clean && make -j"$JOBS") >/hww/libopencm3-build.log 2>&1
mkdir -p /hww/libopencm3-rebuilt && cp /root/libopencm3/lib/*.a /hww/libopencm3-rebuilt/
mkdir /root/build && cd /root/build
cmake -C /root/keepkey-firmware/cmake/caches/device.cmake /root/keepkey-firmware \
    -DCMAKE_BUILD_TYPE=MinSizeRel -DCMAKE_COLOR_MAKEFILE=ON $CMAKE_OPTS >/hww/build.log 2>&1
make -j"$JOBS" >>/hww/build.log 2>&1
unset HWW_CCLOG
cp bin/firmware.keepkey.bin bin/firmware.keepkey.elf /hww/
python3 -I /hww-lib/export_bundle.py --log /hww/cclog --elf bin/firmware.keepkey.elf --out /hww/bundle
# Assembly files named .s but assembled with -x assembler-with-cpp (cmake's ASM flags) go
# through the preprocessor: give cverif the preprocessed text, as export_bundle does for .S.
python3 -I /hww/.asmpp.py /hww/bundle
EOF
    } >"$RUN/build/.instrumented.sh"
    cat >"$RUN/build/.asmpp.py" <<'EOF'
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
    log "instrumented rebuild in $(kk_image) (log: $RUN/build/docker.log)"
    $DOCKER run --rm --init --network=none \
        -v "$src:/root/keepkey-firmware:ro" -v "$RUN/build:/hww" -v "$HWW_ROOT/lib/container:/hww-lib:ro" \
        --env HOST_UID="$(id -u)" --env HOST_GID="$(id -g)" \
        "$(kk_image)" /bin/sh -c "sh /hww/.instrumented.sh" \
        >"$RUN/build/docker.log" 2>&1 || die "instrumented rebuild failed, see $RUN/build/docker.log"
    # libopencm3: the rebuilt archive's members against the image's prebuilt ones.
    python3 -I - "$RUN/build/libopencm3-image" "$RUN/build/libopencm3.json" <<'EOF'
import hashlib, json, os, sys
def members(path):
    b = open(path, "rb").read()
    assert b[:8] == b"!<arch>\n", path
    out, i, names = {}, 8, b""
    while i + 60 <= len(b):
        h = b[i:i + 60]
        name = h[:16].decode().strip()
        size = int(h[48:58])
        body = b[i + 60:i + 60 + size]
        i += 60 + size + (size & 1)
        if name == "//":
            names = body
            continue
        if name.startswith("/") and name[1:].isdigit():
            o = int(name[1:])
            name = names[o:names.index(b"\n", o)].decode()
        if name in ("/", "/SYM64/"):
            continue
        out.setdefault(name.rstrip("/"), []).append(hashlib.sha256(body).hexdigest())
    return out
imgdir, outf = sys.argv[1:]
rep = {}
for n in sorted(os.listdir(imgdir)):
    rebuilt = os.path.join(os.path.dirname(imgdir), "libopencm3-rebuilt", n)
    if not os.path.exists(rebuilt):
        continue
    a, b = members(os.path.join(imgdir, n)), members(rebuilt)
    rep[n] = {"members": len(a), "identical_file": open(os.path.join(imgdir, n), "rb").read() == open(rebuilt, "rb").read(),
              "members_identical": a == b, "differing_members": sorted(k for k in set(a) | set(b) if a.get(k) != b.get(k))}
json.dump(rep, open(outf, "w"), indent=1)
EOF
    cmp -s "$RUN/build/firmware.keepkey.bin" "$src/bin/firmware.keepkey.bin" ||
        die "the instrumented rebuild differs from the official build"
    log "instrumented rebuild is identical to the official build; bundle: $(jq length "$RUN/build/bundle/compile_commands.json") units"
}

t_build() {
    kk_official_build
    kk_instrumented_build
}

t_extract() {
    local ex=$RUN/extract src official same=false
    src=$(kk_src)
    official=$src/bin/firmware.keepkey.bin
    hwwpy fwimage keepkey "$RUN/published/image.bin" --out "$ex" --header-addr "$KK_HEADER_ADDR" \
        --pubkeys "$src/include/keepkey/board/pubkeys.h" ||
        die "the published image's header does not check out (signatures or length)"
    [ "$(jq -r .sigindex_ok "$ex/image.json")" = true ] || die "bad signature key indices in the header"
    cmp -s "$ex/unsigned.bin" "$official" && same=true
    jq --argjson same "$same" --arg built "$(sha256 "$official")" --arg cpu "$KK_CPU" \
        --argjson blen "$(stat -c %s "$official")" \
        '. + {rebuild_identical: $same, rebuild_sha256: $built, rebuild_len: $blen, cpu: $cpu}' \
        "$ex/image.json" >"$ex/image.json.new" && mv "$ex/image.json.new" "$ex/image.json"
    log "header: KPKY, codelen $(jq .code_len "$ex/image.json"), keys $(jq -c .sigindex "$ex/image.json"), 3 signatures verify against pubkeys.h"
    if $same; then
        log "published image (key indices and signatures zeroed) is byte-identical to the reproducible build"
    else
        warn "published image differs from the reproducible build ($(cmp -l "$ex/unsigned.bin" "$official" 2>/dev/null | wc -l) bytes differ; sizes $(stat -c %s "$ex/unsigned.bin") / $(stat -c %s "$official"))"
    fi
    # The header is part of the ELF (section .header), so the image is loaded from its start.
    hwwpy fwimage transplant "$RUN/build/bundle/firmware.elf" "$ex/unsigned.bin" \
        --code-addr "$KK_HEADER_ADDR" --out "$ex/firmware.elf"
    jq --slurpfile t "$ex/firmware.elf.json" '. + {elf: "firmware.elf", transplant: $t[0]}' \
        "$ex/image.json" >"$ex/image.json.new" && mv "$ex/image.json.new" "$ex/image.json"
    local gaps
    gaps=$(jq '[.uncovered[] | select(.all_ff | not)] | length' "$ex/firmware.elf.json")
    [ "$gaps" = 0 ] || die "$gaps range(s) of the published image are in no section of the ELF"
    log "transplanted: $(jq '[.sections[].bytes_changed] | add' "$ex/firmware.elf.json") bytes differ from the rebuild"
    hwwpy linkmap --run "$RUN" >"$ex/composition.txt" || warn "linkmap failed"
}

t_verify() {
    # -D'__has_extension(x)=0': what newlib's sys/cdefs.h falls back to under GCC 10, which has no
    # __has_feature; cverif 0.2.4 answers __has_extension(cxx_static_assert) as not_sure and the
    # other branch (`static_assert`, not C99) leaves fsm.c and 160 functions unread
    # (KarpelesLab/cverif#214).
    # shellcheck disable=SC2086
    hwwpy verify --run "$RUN" --cverif "$(cverif_bin)" --jobs "$HWW_JOBS" '--extra=-D__has_extension(x)=0' ${HWW_VERIFY_ARGS:-}
}

t_report() {
    hwwpy report --run "$RUN" --out "$RESULTS" --target "$TARGET" --version "$VERSION"
}
