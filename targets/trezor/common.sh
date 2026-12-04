# Trezor: shared steps for every model. Sourced by targets/trezor/<model>.sh, which sets
#   TREZOR_MODEL   internal model name (T1B1, T2T1, T2B1, T3B1, T3T1, T3W1)
#   TREZOR_TAG     tag prefix: legacy (T1B1) or core (the others)
# and defines t_instrumented_build, t_extract.
# shellcheck shell=bash

TREZOR_REPO=https://github.com/trezor/trezor-firmware.git
TREZOR_DATA=https://data.trezor.io

trezor_model_lc() { echo "$TREZOR_MODEL" | tr 'A-Z' 'a-z'; }

t_releases() {
    curl -fsSL "$TREZOR_DATA/firmware/$(trezor_model_lc)/releases.json" |
        python3 -I -c 'import json,sys
for r in json.load(sys.stdin):
    print(".".join(map(str, r["version"])), r.get("firmware_revision", "?"), r.get("url", ""))'
}

# The release entry of $VERSION from the vendor's releases.json, saved in the run directory.
trezor_release() {
    local dir=$RUN/published
    mkdir -p "$dir"
    curl -fsSL "$TREZOR_DATA/firmware/$(trezor_model_lc)/releases.json" -o "$dir/releases.json.new"
    mv "$dir/releases.json.new" "$dir/releases.json"
    python3 -I -c 'import json,sys
v = sys.argv[2]
for r in json.load(open(sys.argv[1])):
    if ".".join(map(str, r["version"])) == v:
        json.dump(r, open(sys.argv[3], "w"), indent=1)
        break
else:
    sys.exit("version %s is not in releases.json" % v)' "$dir/releases.json" "$VERSION" "$dir/release.json"
}

t_fetch() {
    trezor_release
    local rel=$RUN/published/release.json url name
    url=$(jq -r .url "$rel")
    name=$(basename "$url")
    # releases.json gives the path relative to the data repository root ("data/firmware/...").
    fetch "$TREZOR_DATA/${url#data/}" "$RUN/published/$name"
    ln -sf "$name" "$RUN/published/image.bin"
    jq -n --arg url "$TREZOR_DATA/${url#data/}" --arg sha "$(sha256 "$RUN/published/$name")" \
        --arg fp "$(jq -r .fingerprint "$rel")" --arg rev "$(jq -r .firmware_revision "$rel")" \
        --arg file "$name" \
        '{url: $url, file: $file, sha256: $sha, vendor_fingerprint: $fp, source_commit: $rev}' \
        >"$RUN/published/published.json"
    log "published image $name sha256 $(sha256 "$RUN/published/$name")"
}

t_source() {
    local rev tag=$TREZOR_TAG/v$VERSION
    rev=$(jq -r .source_commit "$RUN/published/published.json")
    SRC=$RUN/src/trezor-firmware
    git_checkout "$TREZOR_REPO" "$tag" "$SRC" "$rev" >/dev/null
    jq -n --arg repo "$TREZOR_REPO" --arg tag "$tag" --arg commit "$rev" \
        --arg tagobj "$(git -C "$SRC" rev-parse "refs/tags/$tag" 2>/dev/null || true)" \
        '{repo: $repo, tag: $tag, commit: $commit, tag_object: $tagobj}' >"$RUN/source.json"
    log "source $tag at $rev (matches the commit releases.json names)"
}

# The vendor's own reproducible build: build-docker.sh at the tag, unmodified.
# Extra options of build-docker.sh come from TREZOR_BUILD_OPTS (an array, e.g. the core
# targets to build). An environment build-docker.sh already left behind for this tag is
# reused (--no-init): it is the image its own init produced.
trezor_official_build() {
    SRC=$RUN/src/trezor-firmware
    local tag
    tag=$(trezor_tag)
    if [ -f "$RUN/official.ok" ]; then
        log "official build already done"
        return
    fi
    local opts=(--models "$TREZOR_MODEL" --skip-bitcoinonly "${TREZOR_BUILD_OPTS[@]}")
    if $DOCKER image inspect "$(trezor_snapshot)" >/dev/null 2>&1; then
        opts+=(--no-init)
    fi
    log "official build: build-docker.sh ${opts[*]} $tag (log: $RUN/official-build.log)"
    (cd "$SRC" && CONTAINER_NAME=$(trezor_container) bash build-docker.sh "${opts[@]}" "$tag") \
        >"$RUN/official-build.log" 2>&1 || die "official build failed, see $RUN/official-build.log"
    touch "$RUN/official.ok"
}

# build-docker.sh's CONTAINER_NAME: its default unless set in the environment (concurrent
# builds must not share it, the base image is rebuilt under that name).
trezor_container() { echo "${CONTAINER_NAME:-trezor-firmware-env.nix}"; }

# The docker image build-docker.sh leaves behind, with the checkout and toolchain inside.
trezor_snapshot() {
    local tag=$TREZOR_TAG/v$VERSION
    echo "$(trezor_container)-${tag//[^a-zA-Z0-9.]/_}-x86_64"
}

# trezor_in_snapshot SCRIPT: run SCRIPT (bash, inside nix-shell) in the snapshot image with
# the run's build directory at /hww and this repository's container helpers at /hww-lib.
trezor_in_snapshot() {
    local script=$1 out=$RUN/build
    mkdir -p "$out"
    cp "$script" "$out/.instrumented.sh"
    $DOCKER run --rm --init --network=none \
        -v "$out:/hww" -v "$HWW_ROOT/lib/container:/hww-lib:ro" \
        --env BITCOIN_ONLY=0 --env PRODUCTION=1 --env TREZOR_MODEL="$TREZOR_MODEL" \
        --env HOST_UID="$(id -u)" --env HOST_GID="$(id -g)" \
        "$(trezor_snapshot)" \
        /nix/var/nix/profiles/default/bin/nix-shell --run "bash /hww/.instrumented.sh"
}

# trezor_transplant IMAGE ADDR: the rebuilt ELF with the published bytes (IMAGE, loaded at
# ADDR) in every loadable section: what cverif reads. Fails if a published byte is left out.
trezor_transplant() {
    local ex=$RUN/extract
    hwwpy fwimage transplant "$RUN/build/bundle/firmware.elf" "$1" --code-addr "$2" --out "$ex/firmware.elf"
    jq --slurpfile t "$ex/firmware.elf.json" '. + {elf: "firmware.elf", transplant: $t[0]}' \
        "$ex/image.json" >"$ex/image.json.new" && mv "$ex/image.json.new" "$ex/image.json"
    local gaps
    gaps=$(jq '[.uncovered[] | select(.all_ff | not)] | length' "$ex/firmware.elf.json")
    [ "$gaps" = 0 ] || die "$gaps range(s) of the published image are in no section of the ELF"
    log "transplanted: $(jq '[.sections[].bytes_changed] | add' "$ex/firmware.elf.json") bytes differ from the rebuild"
}

t_build() {
    trezor_official_build
    t_instrumented_build
}

t_verify() {
    hwwpy verify --run "$RUN" --cverif "$(cverif_bin)" --jobs "$HWW_JOBS"
}

t_report() {
    hwwpy report --run "$RUN" --out "$RESULTS" --target "$TARGET" --version "$VERSION"
}
