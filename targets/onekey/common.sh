# OneKey: shared steps for the devices whose firmware is a fork of Trezor's legacy (T1)
# firmware and is released on GitHub. Sourced by targets/onekey/<model>.sh, which sets
#   ONEKEY_GH        owner/repo on GitHub (releases and source)
#   ONEKEY_ASSET     regex (Python) of the firmware asset's name; group 1 is the version,
#                    group 2 the short source commit, e.g. ^classic1s\.(.+)-Stable-([0-9a-f]+)\.signed\.bin$
#   ONEKEY_TAG       tag of a version, with %s for the version (e.g. v%s)
#   ONEKEY_APP_KEY   key of the device in https://data.onekey.so/config.json (the app's
#                    update channel), or empty
#   ONEKEY_CONTAINER Docker image tag for build-docker.sh (its CONTAINER_NAME)
#   ONEKEY_HEADER_ADDR  flash address of the firmware header (hex)
#   ONEKEY_CPU       cverif --cpu
# shellcheck shell=bash

ONEKEY_APP_CONFIG=https://data.onekey.so/config.json

# gh_api PATH: GitHub REST API, through gh when it is set up (higher rate limit), else curl.
gh_api() {
    if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
        gh api "$1"
    else
        curl -fsSL -H 'Accept: application/vnd.github+json' "https://api.github.com/$1"
    fi
}

# Every release, one JSON array (the API pages by 100).
onekey_releases_json() {
    local page=1 out
    out=$(mktemp)
    echo '[]' >"$out"
    while :; do
        local p
        p=$(gh_api "repos/$ONEKEY_GH/releases?per_page=100&page=$page")
        [ "$(jq length <<<"$p")" -gt 0 ] || break
        jq -s '.[0] + .[1]' "$out" <(echo "$p") >"$out.n" && mv "$out.n" "$out"
        page=$((page + 1))
    done
    cat "$out"
    rm -f "$out"
}

t_releases() {
    onekey_releases_json | python3 -I -c 'import json,re,sys
pat = re.compile(sys.argv[1])
for r in json.load(sys.stdin):
    if r.get("draft"):
        continue
    for a in r["assets"]:
        m = pat.match(a["name"])
        if m:
            print(m.group(1), r["tag_name"], m.group(2), a["browser_download_url"])' "$ONEKEY_ASSET"
}

# The GitHub release of $VERSION and its firmware asset, saved in the run directory.
onekey_release() {
    local dir=$RUN/published tag
    # shellcheck disable=SC2059
    tag=$(printf "$ONEKEY_TAG" "$VERSION")
    mkdir -p "$dir"
    gh_api "repos/$ONEKEY_GH/releases/tags/$tag" >"$dir/release.json.new" ||
        die "no GitHub release $tag in $ONEKEY_GH"
    mv "$dir/release.json.new" "$dir/release.json"
    python3 -I -c 'import json,re,sys
r = json.load(open(sys.argv[1]))
pat = re.compile(sys.argv[2])
hits = [a for a in r["assets"] if pat.match(a["name"]) and pat.match(a["name"]).group(1) == sys.argv[3]]
if len(hits) != 1:
    sys.exit("release %s: %d firmware assets match %s for version %s"
             % (r["tag_name"], len(hits), sys.argv[2], sys.argv[3]))
a = hits[0]
json.dump({"tag": r["tag_name"], "release_name": r["name"], "release_url": r["html_url"],
           "published_at": r["published_at"], "release_author": r["author"]["login"],
           "target_commitish": r["target_commitish"], "prerelease": r["prerelease"],
           "asset": a["name"], "url": a["browser_download_url"], "size": a["size"],
           "github_digest": a.get("digest"), "asset_uploader": (a.get("uploader") or {}).get("login"),
           "asset_updated_at": a.get("updated_at"),
           "source_commit_short": pat.match(a["name"]).group(2),
           "other_assets": [x["name"] for x in r["assets"] if x is not a]},
          open(sys.argv[4], "w"), indent=1)' "$dir/release.json" "$ONEKEY_ASSET" "$VERSION" "$dir/asset.json"
}

# What the OneKey app's update channel offers for this device: saved for the record. The
# app installs a combined image (the MCU firmware followed by the secure element's
# encrypted firmware); when it offers $VERSION, that file is downloaded and checked to
# start with exactly the GitHub image, and its tail is identified.
onekey_app_channel() {
    local dir=$RUN/published
    [ -n "${ONEKEY_APP_KEY:-}" ] || return 0
    curl -fsSL "$ONEKEY_APP_CONFIG" -o "$dir/app-config.json.new" || { warn "cannot read $ONEKEY_APP_CONFIG"; return 0; }
    mv "$dir/app-config.json.new" "$dir/app-config.json"
    python3 -I -c 'import json,sys
d = json.load(open(sys.argv[1])).get(sys.argv[2], {})
v = [int(x) for x in sys.argv[3].split(".")]
out = []
for key, entries in d.items():
    if not isinstance(entries, list):
        continue
    for e in entries:
        if e.get("version") == v and e.get("url"):
            out.append({"channel": key, "url": e["url"], "fingerprint": e.get("fingerprint", "")})
json.dump(out, open(sys.argv[4], "w"), indent=1)' "$dir/app-config.json" "$ONEKEY_APP_KEY" "$VERSION" "$dir/app-channel.json"
    local stem n url f i
    stem=$(jq -r '.asset' "$dir/asset.json")
    stem=${stem%.signed.bin}
    n=$(jq length "$dir/app-channel.json")
    for ((i = 0; i < n; i++)); do
        url=$(jq -r ".[$i].url" "$dir/app-channel.json")
        f=$(basename "$url")
        case $f in "$stem"_*) ;; *) continue ;; esac
        fetch "$url" "$dir/app/$f"
        python3 -I -c 'import hashlib,json,sys
chan, i, img, comb, rel = sys.argv[1], int(sys.argv[2]), sys.argv[3], sys.argv[4], sys.argv[5]
a = open(img, "rb").read()
c = open(comb, "rb").read()
r = json.load(open(rel))
digests = {x.get("digest"): x["name"] for x in r["assets"]}
tail = c[len(a):]
th = hashlib.sha256(tail).hexdigest()
ch = hashlib.sha256(c).hexdigest()
e = json.load(open(chan))
e[i].update({"sha256": ch, "starts_with_github_image": c[:len(a)] == a,
             "github_asset_same_file": digests.get("sha256:" + ch),
             "tail_len": len(tail), "tail_sha256": th, "tail_magic": tail[:4].decode("latin-1"),
             "tail_github_asset": digests.get("sha256:" + th)})
json.dump(e, open(chan, "w"), indent=1)
if not e[i]["starts_with_github_image"]:
    sys.exit("the app channel image %s does not start with the GitHub image" % comb)' \
            "$dir/app-channel.json" "$i" "$dir/image.bin" "$dir/app/$f" "$dir/release.json" ||
            die "app channel image differs"
        log "app channel image $f = the GitHub image + $(jq -r ".[$i].tail_github_asset" "$dir/app-channel.json")"
    done
}

t_fetch() {
    onekey_release
    local a=$RUN/published/asset.json url name digest sha
    url=$(jq -r .url "$a")
    name=$(jq -r .asset "$a")
    digest=$(jq -r '.github_digest // ""' "$a")
    fetch "$url" "$RUN/published/$name" "${digest#sha256:}"
    ln -sf "$name" "$RUN/published/image.bin"
    sha=$(sha256 "$RUN/published/$name")
    onekey_app_channel
    [ -f "$RUN/published/app-channel.json" ] || echo '[]' >"$RUN/published/app-channel.json"
    jq -n --slurpfile a "$a" --arg sha "$sha" --arg file "$name" \
        --slurpfile app "$RUN/published/app-channel.json" \
        '{url: $a[0].url, file: $file, sha256: $sha, github_digest: $a[0].github_digest,
          source_commit_short: $a[0].source_commit_short, release: $a[0], app_channel: $app[0]}' \
        >"$RUN/published/published.json"
    log "published image $name sha256 $sha (GitHub's asset digest agrees)"
}

t_source() {
    local tag short rev commitish
    # shellcheck disable=SC2059
    tag=$(printf "$ONEKEY_TAG" "$VERSION")
    short=$(jq -r .source_commit_short "$RUN/published/published.json")
    commitish=$(jq -r .release.target_commitish "$RUN/published/published.json")
    SRC=$RUN/src/$(basename "$ONEKEY_GH")
    rev=$(git_checkout "https://github.com/$ONEKEY_GH.git" "$tag" "$SRC")
    case $rev in "$short"*) ;; *) die "tag $tag is at $rev, the image's file name says $short" ;; esac
    # The release's target_commitish is a commit when the release was made from one.
    if [[ $commitish =~ ^[0-9a-f]{40}$ ]] && [ "$commitish" != "$rev" ]; then
        die "tag $tag is at $rev, the GitHub release names $commitish"
    fi
    jq --arg rev "$rev" '.source_commit = $rev' "$RUN/published/published.json" \
        >"$RUN/published/published.json.new" && mv "$RUN/published/published.json.new" "$RUN/published/published.json"
    jq -n --arg repo "https://github.com/$ONEKEY_GH.git" --arg tag "$tag" --arg commit "$rev" \
        '{repo: $repo, tag: $tag, commit: $commit}' >"$RUN/source.json"
    log "source $tag at $rev (matches the commit in the image's file name, $short)"
}

# The vendor's own reproducible build. build-docker.sh (Trezor's older script) can't be run
# as is for the legacy firmware: the script it generates for the container ends with
#   cp bootloader/*.bin build/bootloader/bootloader.bin
#   cp intermediate_fw/*.bin build/intermediate_fw/inter.bin
# and both globs match two files (cp: target '...' No such file or directory), so it fails
# after the firmware is built, and the container (--rm, built in /tmp) takes the firmware
# with it. Under `docker run -it` (it insists on a terminal) `poetry install` also died
# without a message in our runs. So:
#   1. build-docker.sh --skip-core --skip-legacy, unmodified: builds the Docker image
#      (CONTAINER_NAME keeps it apart from other Trezor-derived builds on the machine);
#   2. the script build-docker.sh generates for the legacy firmware (BITCOIN_ONLY=0),
#      line for line, run in that image with the same options, except: no -it, and the two
#      cp lines above dropped (they copy the bootloader and intermediate firmware, which
#      are not verified here).
onekey_official_build() {
    local tag
    # shellcheck disable=SC2059
    tag=$(printf "$ONEKEY_TAG" "$VERSION")
    SRC=$RUN/src/$(basename "$ONEKEY_GH")
    if [ -f "$RUN/official.ok" ]; then
        log "official build already done"
        return
    fi
    log "official build, image: CONTAINER_NAME=$ONEKEY_CONTAINER build-docker.sh --skip-core --skip-legacy $tag (log: $RUN/official-build.log)"
    (cd "$SRC" && CONTAINER_NAME=$ONEKEY_CONTAINER DOCKER=$DOCKER \
        bash build-docker.sh --skip-core --skip-legacy "$tag") \
        </dev/null >"$RUN/official-build.log" 2>&1 || die "build-docker.sh failed, see $RUN/official-build.log"
    rm -rf "$SRC/build/legacy"
    mkdir -p "$SRC/build/legacy"
    cat >"$SRC/build/.hww_build_legacy_0.sh" <<EOF
    # build-docker.sh's legacy script (variant BITCOIN_ONLY=0), less its two failing cp lines
    set -e -o pipefail
    cd /tmp
    git clone "/local" trezor-firmware
    cd trezor-firmware/legacy
    ln -s /build build
    git checkout "$tag"
    git submodule update --init --recursive
    poetry install
    poetry run script/cibuild
    mkdir -p build/bootloader build/firmware build/intermediate_fw
    cp firmware/*.bin build/firmware/firmware.bin
    cp firmware/*.elf build/firmware/firmware.elf
    poetry run ../python/tools/firmware-fingerprint.py \
               -o build/firmware/firmware.bin.fingerprint \
               build/firmware/firmware.bin
    chown -R $(id -u):$(id -g) /build
EOF
    log "official build, legacy firmware (log: $RUN/official-build-legacy.log)"
    $DOCKER run --network=host --rm \
        -v "$SRC:/local" -v "$SRC/build/legacy:/build:z" \
        --env BITCOIN_ONLY=0 --env PRODUCTION=1 --init \
        "$ONEKEY_CONTAINER" \
        /nix/var/nix/profiles/default/bin/nix-shell --run "bash /local/build/.hww_build_legacy_0.sh" \
        </dev/null >"$RUN/official-build-legacy.log" 2>&1 || die "official build failed, see $RUN/official-build-legacy.log"
    [ -s "$SRC/build/legacy/firmware/firmware.bin" ] || die "the official build left no build/legacy/firmware/firmware.bin"
    touch "$RUN/official.ok"
}

# Rebuild in the vendor's environment exactly as build-docker.sh does (the script it
# generates, build/.build_legacy_0.sh), with every compiler and archiver call recorded,
# then export the source bundle. build-docker.sh leaves no snapshot of the built tree
# (its container is --rm and builds in /tmp), so the rebuild starts again from a clone of
# the checkout; like the official build it needs the network (submodules, poetry).
onekey_instrumented_build() {
    local tag
    # shellcheck disable=SC2059
    tag=$(printf "$ONEKEY_TAG" "$VERSION")
    SRC=$RUN/src/$(basename "$ONEKEY_GH")
    if [ -f "$RUN/build/bundle/manifest.tsv" ]; then
        log "instrumented build already done"
        return
    fi
    rm -rf "$RUN/build"
    mkdir -p "$RUN/build"
    cat >"$RUN/build/.instrumented.sh" <<EOF
set -e -o pipefail
cd /tmp
git clone -q /local trezor-firmware
cd trezor-firmware/legacy
git -c advice.detachedHead=false checkout -q "$tag"
git submodule update --init --recursive
poetry install
rm -rf /hww/cclog /hww/ccwrap /hww/bundle
mkdir -p /hww/cclog /hww/ccwrap
for t in arm-none-eabi-gcc arm-none-eabi-ar; do ln -s /hww-lib/ccwrap.sh /hww/ccwrap/\$t; done
export HWW_CCLOG=/hww/cclog PATH=/hww/ccwrap:\$PATH
poetry run script/cibuild >/hww/build.log 2>&1
unset HWW_CCLOG
cp firmware/*.bin /hww/firmware.bin
poetry run python -I /hww-lib/export_bundle.py --log /hww/cclog --elf firmware/*.elf --out /hww/bundle
chown -R "\$HOST_UID:\$HOST_GID" /hww
EOF
    log "instrumented rebuild (log: $RUN/build/build.log)"
    $DOCKER run --rm --init --network=host \
        -v "$SRC:/local:ro" -v "$RUN/build:/hww" -v "$HWW_ROOT/lib/container:/hww-lib:ro" \
        --env BITCOIN_ONLY=0 --env PRODUCTION=1 \
        --env HOST_UID="$(id -u)" --env HOST_GID="$(id -g)" \
        "$ONEKEY_CONTAINER" \
        /nix/var/nix/profiles/default/bin/nix-shell --run "bash /hww/.instrumented.sh" \
        >"$RUN/build/docker.log" 2>&1 || die "instrumented rebuild failed, see $RUN/build/docker.log"
    cmp -s "$RUN/build/firmware.bin" "$SRC/build/legacy/firmware/firmware.bin" ||
        die "the instrumented rebuild differs from the official build"
    log "instrumented rebuild is identical to the official build"
}

t_build() {
    onekey_official_build
    onekey_instrumented_build
}

t_extract() {
    local ex=$RUN/extract
    SRC=$RUN/src/$(basename "$ONEKEY_GH")
    hwwpy fwimage onekey-legacy "$RUN/published/image.bin" --out "$ex" --header-addr "$ONEKEY_HEADER_ADDR"
    local official=$SRC/build/legacy/firmware/firmware.bin
    local same=false
    cmp -s "$ex/unsigned.bin" "$official" && same=true
    jq --argjson same "$same" --arg built "$(sha256 "$official")" --arg cpu "$ONEKEY_CPU" \
        --argjson blen "$(stat -c %s "$official")" \
        '. + {rebuild_identical: $same, rebuild_sha256: $built, rebuild_len: $blen, cpu: $cpu}' \
        "$ex/image.json" >"$ex/image.json.new" && mv "$ex/image.json.new" "$ex/image.json"
    if $same; then
        log "published image (signatures zeroed) is byte-identical to the reproducible build"
    else
        warn "published image differs from the reproducible build ($(cmp -l "$ex/unsigned.bin" "$official" 2>/dev/null | wc -l) bytes differ; sizes $(stat -c %s "$ex/unsigned.bin") / $(stat -c %s "$official"))"
    fi
    # The rebuilt ELF with the published bytes in every loadable section.
    hwwpy fwimage transplant "$RUN/build/bundle/firmware.elf" "$ex/unsigned.bin" \
        --code-addr "$ONEKEY_HEADER_ADDR" --out "$ex/firmware.elf"
    jq --slurpfile t "$ex/firmware.elf.json" '. + {elf: "firmware.elf", transplant: $t[0]}' \
        "$ex/image.json" >"$ex/image.json.new" && mv "$ex/image.json.new" "$ex/image.json"
    local gaps
    gaps=$(jq '[.uncovered[] | select(.all_ff | not)] | length' "$ex/firmware.elf.json")
    [ "$gaps" = 0 ] || die "$gaps range(s) of the published image are in no section of the ELF"
    log "transplanted: $(jq '[.sections[].bytes_changed] | add' "$ex/firmware.elf.json") bytes differ from the rebuild"
}

t_verify() {
    # VERIFY_TIMEOUT_FACTOR (a target's): its deadline is that many times HWW_TIMEOUT.
    # shellcheck disable=SC2086
    HWW_TIMEOUT=$(( ${HWW_TIMEOUT:-10800} * ${VERIFY_TIMEOUT_FACTOR:-1} )) \
    hwwpy verify --run "$RUN" --cverif "$(cverif_bin)" --jobs "$HWW_JOBS" ${HWW_VERIFY_ARGS:-}
}

t_report() {
    hwwpy report --run "$RUN" --out "$RESULTS" --target "$TARGET" --version "$VERSION"
}
