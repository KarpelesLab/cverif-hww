# Trezor: shared steps for every model. Sourced by targets/trezor/<model>.sh, which sets
#   TREZOR_MODEL   internal model name (T1B1, T2T1, T2B1, T3B1, T3T1, T3W1)
#   TREZOR_TAG     tag prefix: legacy (T1B1) or core (the others); the source tag is
#                  $TREZOR_TAG/v$VERSION
# and defines t_instrumented_build, t_extract (core models: the trezor_core_* steps below).
# Optional: TREZOR_BUILD_OPTS (array) extra build-docker.sh options; CONTAINER_NAME in the
# environment, build-docker.sh's (concurrent builds must use different names).
# shellcheck shell=bash

declare -p TREZOR_BUILD_OPTS >/dev/null 2>&1 || TREZOR_BUILD_OPTS=()

TREZOR_REPO=https://github.com/trezor/trezor-firmware.git
# Constant-time marks applied to every Trezor firmware (ct/*.ct; names a model lacks are skipped).
CT_SPECS=${CT_SPECS:-"trezor-crypto secp256k1-zkp trezor-storage trezor-se"}
TREZOR_DATA=https://data.trezor.io

trezor_model_lc() { echo "$TREZOR_MODEL" | tr 'A-Z' 'a-z'; }
trezor_tag() { echo "$TREZOR_TAG/v$VERSION"; }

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
    local rev tag
    tag=$(trezor_tag)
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
    local tag name
    # build-docker.sh says which (its naming changed over time: older versions give
    # <name>__<tag, every non-alphanumeric as _>)
    name=$(sed -n 's/^Docker image retained as //p' "$RUN/official-build.log" 2>/dev/null | tail -1)
    if [ -n "$name" ]; then
        echo "$name"
        return
    fi
    tag=$(trezor_tag)
    echo "$(trezor_container)-${tag//[^a-zA-Z0-9.]/_}-x86_64"
}

# trezor_in_snapshot SCRIPT: run SCRIPT (bash, inside nix-shell) in the snapshot image with
# the run's build directory at /hww and this repository's container helpers at /hww-lib.
trezor_in_snapshot() {
    local script=$1 out=$RUN/build
    mkdir -p "$out"
    cp "$script" "$out/.instrumented.sh"
    $DOCKER run --rm --init --network="${TREZOR_SNAPSHOT_NETWORK:-none}" \
        -v "$out:/hww" -v "$HWW_ROOT/lib/container:/hww-lib:ro" \
        --env BITCOIN_ONLY=0 --env PRODUCTION=1 --env TREZOR_MODEL="$TREZOR_MODEL" \
        --env VENDOR_HEADER= --env XTASK_BUILD_OPTS= \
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

# ---- core models (T2T1, T2B1, T3B1, T3T1, T3W1) ----------------------------------------
# A core model's script sets, besides TREZOR_MODEL and TREZOR_TAG=core:
#   TREZOR_VHDR_LEN   vendor header length (docs/common/reproducible-build.md)
#   TREZOR_HASH       code hash function, TREZOR_CHUNK chunk size (trezorlib _modeldata)
#   TREZOR_PARTS      the ELF files the firmware image is linked from, the firmware's last:
#                     (kernel firmware), the kernel being embedded in the firmware image
#   TREZOR_BUILD_OPTS the targets build-docker.sh builds (its default includes secmon,
#                     which only secmon models have)
# The image is xtask's: build/artifacts/<MODEL>/{firmware,kernel}.{elf,map,cc.json}, the
# kernel built first and embedded (objcopy'd binary) in the firmware's .flash section.

# Rebuild in the vendor's environment exactly as build-docker.sh does (make clean vendor
# build_firmware), with compiler and archiver calls recorded, then one bundle per ELF.
trezor_core_instrumented_build() {
    if [ -f "$RUN/build/bundle/manifest.tsv" ]; then
        log "instrumented build already done"
        return
    fi
    rm -rf "$RUN/build"
    mkdir -p "$RUN/build"
    {
        echo "set -e -o pipefail"
        echo "PARTS='${TREZOR_PARTS[*]}'"
        cat <<'EOF'
trap 'chown -R "$HOST_UID:$HOST_GID" /hww' EXIT
cd /reproducible-build/trezor-firmware/core
git clean -dfx -e .venv
rm -rf /hww/cclog /hww/ccwrap /hww/bundle*
mkdir -p /hww/cclog /hww/ccwrap
for t in arm-none-eabi-gcc arm-none-eabi-ar; do ln -s /hww-lib/ccwrap.sh /hww/ccwrap/$t; done
export HWW_CCLOG=/hww/cclog PATH=/hww/ccwrap:$PATH
uv run make clean vendor build_firmware QUIET_MODE=1 >/hww/build.log 2>&1
unset HWW_CCLOG
A=build/artifacts/$TREZOR_MODEL
cp $A/firmware.bin /hww/firmware.bin
for p in $PARTS; do
    case $p in kernel|firmware) ;; *) continue ;; esac
    out=/hww/bundle-$p
    [ $p = firmware ] && out=/hww/bundle
    uv run python -I /hww-lib/export_bundle.py --log /hww/cclog --compdb $A/$p.cc.json \
        --elf $A/$p.elf --map $A/$p.map --out $out
done
# Parts the firmware embeds as a committed signed binary (T3W1's secmon): built from the
# same tree afterwards (make build_<part>, as build-docker.sh's --targets <part>), with
# their own compiler log, to be compared with the embedded binary and verified.
for p in $PARTS; do
    case $p in kernel|firmware) continue ;; esac
    mkdir -p /hww/cclog-$p
    HWW_CCLOG=/hww/cclog-$p uv run make build_$p QUIET_MODE=1 >/hww/build-$p.log 2>&1
    cp $A/$p.bin /hww/$p.bin
    uv run python -I /hww-lib/export_bundle.py --log /hww/cclog-$p --compdb $A/$p.cc.json \
        --elf $A/$p.elf --map $A/$p.map --out /hww/bundle-$p
done
chown -R "$HOST_UID:$HOST_GID" /hww
EOF
    } >"$RUN/build/.script"
    # The build needs the network, as build-docker.sh's does: cargo -Zbuild-std fetches the
    # crates of Rust's core library, which the environment's init does not.
    TREZOR_SNAPSHOT_NETWORK=${TREZOR_SNAPSHOT_NETWORK:-host} trezor_in_snapshot "$RUN/build/.script"
    cmp -s "$RUN/build/firmware.bin" "$(trezor_core_official_bin)" ||
        die "the instrumented rebuild differs from the official build"
    log "instrumented rebuild is identical to the official build"
}

trezor_core_official_bin() { echo "$RUN/src/trezor-firmware/build/core-$TREZOR_MODEL/firmware/firmware.bin"; }

# A symbol of the model's memory layout (core/embed/models/<MODEL>/memory.ld, or the file
# given as $2), in hex.
trezor_layout() {
    sed -n "s/^$1 = 0x\([0-9a-fA-F]*\);/\1/p" \
        "$RUN/src/trezor-firmware/core/embed/models/$TREZOR_MODEL/${2:-memory.ld}"
}

# The firmware's layout. On models with a secure monitor (T3W1) the firmware (kernel and
# coreapp) runs in the non-secure world and is linked at the non-secure alias of its flash,
# which memory_secmon.ld gives (memory.ld's FIRMWARE_START is the secure alias).
trezor_fw_layout() {
    local f=memory.ld
    [ -f "$RUN/src/trezor-firmware/core/embed/models/$TREZOR_MODEL/memory_secmon.ld" ] && f=memory_secmon.ld
    trezor_layout "$1" "$f"
}

trezor_core_extract() {
    local ex=$RUN/extract start official same=false fp_ok=false
    start=$(trezor_fw_layout FIRMWARE_START)
    [ -n "$start" ] || die "no FIRMWARE_START in the model's memory.ld"
    hwwpy fwimage trezor-core "$RUN/published/image.bin" --out "$ex" --header-addr "$start" \
        --vendor-header-len "$TREZOR_VHDR_LEN" --chunk-size "$TREZOR_CHUNK" --hash "$TREZOR_HASH" ||
        die "the published image's header does not commit to its code"
    official=$(trezor_core_official_bin)
    cmp -s "$ex/unsigned.bin" "$official" && same=true
    [ "$(jq -r .fingerprint "$ex/image.json")" = "$(jq -r .vendor_fingerprint "$RUN/published/published.json")" ] &&
        fp_ok=true
    jq --argjson same "$same" --arg built "$(sha256 "$official")" --argjson fp "$fp_ok" \
        --arg cpu "$CVERIF_CPU" \
        '. + {rebuild_identical: $same, rebuild_sha256: $built, fingerprint_matches_vendor: $fp, cpu: $cpu}' \
        "$ex/image.json" >"$ex/image.json.new" && mv "$ex/image.json.new" "$ex/image.json"
    $fp_ok || die "the header's fingerprint is not the one releases.json gives"
    log "header fingerprint $(jq -r .fingerprint "$ex/image.json") is the one releases.json gives"
    if $same; then
        log "published image (signature zeroed) is byte-identical to the reproducible build"
    else
        warn "published image differs from the reproducible build"
    fi
    # Every part's ELF gets the published bytes; the firmware's ELF covers the whole image
    # (the kernel as an embedded binary), so the gap check is on it.
    # STM32F4 models (T2T1, T2B1): the firmware spans two flash areas. xtask's elf_to_bin
    # pads the first part to the end of FIRMWARE_P1 and appends the second (.flash2), which
    # the device holds at FIRMWARE_P2_START.
    local segs=() p parts='[]' elf bundle p2
    p2=$(trezor_fw_layout FIRMWARE_P2_START)
    if [ -n "$p2" ]; then
        segs=(--segment "0@$start" --segment "$(trezor_fw_layout FIRMWARE_P1_MAXSIZE)@$p2")
        log "image split over two flash areas: ${segs[*]}"
    fi
    local addr secure
    secure=$(trezor_fw_layout FIRMWARE_START_S)
    for p in "${TREZOR_PARTS[@]}"; do
        bundle=bundle-$p
        [ "$p" = firmware ] && bundle=bundle
        elf=$p.elf
        addr=$start
        # The secure monitor sits at the start of the firmware area too, after the vendor
        # and firmware headers, and is linked at the secure alias of that flash.
        if [ "$p" = secmon ]; then
            [ -n "$secure" ] || die "secmon part but no FIRMWARE_START_S in the layout"
            addr=$secure
            hwwpy fwimage trezor-secmon "$RUN/published/image.bin" --out "$ex" \
                --vendor-header-len "$TREZOR_VHDR_LEN" --header-addr "$secure" \
                --committed "$RUN/src/trezor-firmware/core/embed/models/$TREZOR_MODEL/secmon/secmon.bin" \
                --rebuilt "$RUN/build/secmon.bin" ||
                die "the embedded secmon does not check out, see $ex/secmon.json"
            if [ "$(jq -r .rebuild_identical "$ex/secmon.json")" = true ]; then
                log "embedded secmon $(jq -r .version "$ex/secmon.json") is the committed one and byte-identical to its rebuild (signature zeroed)"
            else
                warn "embedded secmon differs from the one built from the tree"
            fi
        fi
        hwwpy fwimage transplant "$RUN/build/$bundle/firmware.elf" "$ex/unsigned.bin" \
            --code-addr "$addr" "${segs[@]}" --outside-ok --out "$ex/$elf"
        # Sections the image doesn't carry (the kernel's framebuffers in RAM) stay as built;
        # none may hold code.
        [ "$(jq '[.outside[] | select(.code)] | length' "$ex/$elf.json")" = 0 ] ||
            die "$p: a code section is outside the published image"
        log "transplanted $p: $(jq '[.sections[].bytes_changed] | add' "$ex/$elf.json") bytes differ from the rebuild"
        parts=$(jq -c --arg n "$p" --arg e "$elf" --arg b "$bundle" --slurpfile t "$ex/$elf.json" \
            --argjson ca "$((0x$addr))" \
            '. + [{name: $n, elf: $e, bundle: $b, code_addr: $ca, sections: $t[0].sections}]' <<<"$parts")
    done
    # Allowed: erased flash (0xff), and on split images the zeros objcopy --pad-to puts
    # between the end of the first part and the end of FIRMWARE_P1.
    local gaps p1end=-1
    [ -n "$p2" ] && p1end=$((0x$start + 0x$(trezor_fw_layout FIRMWARE_P1_MAXSIZE)))
    gaps=$(jq --argjson e "$p1end" \
        '[.uncovered[] | select((.all_ff or (.all_zero and .addr + .size == $e)) | not)] | length' \
        "$ex/firmware.elf.json")
    [ "$gaps" = 0 ] || die "$gaps range(s) of the published image are in no section of the firmware ELF"
    jq --argjson parts "$parts" --slurpfile t "$ex/firmware.elf.json" \
        '. + {elf: "firmware.elf", transplant: $t[0], parts: $parts}' \
        "$ex/image.json" >"$ex/image.json.new" && mv "$ex/image.json.new" "$ex/image.json"
    # What the image is made of, from each part's link map: C, Rust, toolchain, data.
    hwwpy linkmap --run "$RUN" >"$ex/composition.txt"
}

t_verify() {
    # shellcheck disable=SC2086
    hwwpy verify --run "$RUN" --cverif "$(cverif_bin)" --jobs "$HWW_JOBS" ${HWW_VERIFY_ARGS:-}
}

t_report() {
    hwwpy report --run "$RUN" --out "$RESULTS" --target "$TARGET" --version "$VERSION"
}

# ---- core bootloaders ------------------------------------------------------------------
# SatoshiLabs publishes the signed bootloader images of the core models in their data
# repository (github.com/trezor/data, bootloader/<model>/bootloader-<model>-<version>.bin,
# served at data.trezor.io), and tags their source core/bl<version>. The same image is
# committed in trezor-firmware (core/embed/models/<MODEL>/bootloaders/) and embedded in
# the firmware, which installs it. No release metadata names the source commit: the tag is
# the only link. A bootloader target's script sets what a core model's does (TREZOR_HASH,
# TREZOR_CHUNK), TREZOR_BUILD_OPTS=(--targets bootloader), overrides trezor_tag with
# trezor_boot_tag and uses the trezor_boot_* steps; VERSION is the bootloader's version.

trezor_boot_tag() { echo "core/bl$VERSION"; }

trezor_boot_releases() {
    curl -fsSL "https://api.github.com/repos/trezor/data/contents/bootloader/$(trezor_model_lc)" |
        python3 -I -c 'import json,re,sys
for e in json.load(sys.stdin):
    m = re.match(r"bootloader-[a-z0-9]+-(\d+\.\d+\.\d+)\.bin$", e["name"])
    if m:
        print(m.group(1), e["name"])'
}

trezor_boot_fetch() {
    local name url
    name=bootloader-$(trezor_model_lc)-$VERSION.bin
    url=$TREZOR_DATA/bootloader/$(trezor_model_lc)/$name
    fetch "$url" "$RUN/published/$name"
    ln -sf "$name" "$RUN/published/image.bin"
    jq -n --arg url "$url" --arg sha "$(sha256 "$RUN/published/$name")" --arg file "$name" \
        '{url: $url, file: $file, sha256: $sha, source_commit: null,
          note: "no release metadata names the source commit; the source is the tag core/bl<version>"}' \
        >"$RUN/published/published.json"
    log "published image $name sha256 $(sha256 "$RUN/published/$name")"
}

trezor_boot_source() {
    local tag rev
    tag=$(trezor_boot_tag)
    SRC=$RUN/src/trezor-firmware
    rev=$(git_checkout "$TREZOR_REPO" "$tag" "$SRC")
    jq -n --arg repo "$TREZOR_REPO" --arg tag "$tag" --arg commit "$rev" \
        --arg tagobj "$(git -C "$SRC" rev-parse "refs/tags/$tag" 2>/dev/null || true)" \
        '{repo: $repo, tag: $tag, commit: $commit, tag_object: $tagobj}' >"$RUN/source.json"
    log "source $tag at $rev (the vendor names no commit for bootloader releases)"
}

trezor_boot_official_bin() { echo "$RUN/src/trezor-firmware/build/core-$TREZOR_MODEL/bootloader/bootloader.bin"; }

# The bootloader of the SCons build (bootloader tags up to early 2026, e.g. bl2.1.16): gcc
# links it, so the link is replayed with a map as for Trezor One. From bl2.1.18 xtask builds
# it as it does the firmware (build/artifacts/<MODEL>/bootloader.{elf,map,cc.json}).
trezor_boot_instrumented_build() {
    if [ -f "$RUN/build/bundle/manifest.tsv" ]; then
        log "instrumented build already done"
        return
    fi
    rm -rf "$RUN/build"
    mkdir -p "$RUN/build"
    cat >"$RUN/build/.script" <<'EOS'
set -e -o pipefail
trap 'chown -R "$HOST_UID:$HOST_GID" /hww' EXIT
cd /reproducible-build/trezor-firmware/core
git clean -dfx -e .venv
rm -rf /hww/cclog /hww/ccwrap /hww/bundle
mkdir -p /hww/cclog /hww/ccwrap
for t in arm-none-eabi-gcc arm-none-eabi-ar; do ln -s /hww-lib/ccwrap.sh /hww/ccwrap/$t; done
export HWW_CCLOG=/hww/cclog PATH=/hww/ccwrap:$PATH
uv run make clean vendor build_bootloader QUIET_MODE=1 >/hww/build.log 2>&1
unset HWW_CCLOG
if [ -f SConscript.bootloader ]; then
    cp build/bootloader/bootloader.bin /hww/bootloader.bin
    uv run python -I /hww-lib/export_bundle.py --log /hww/cclog --elf build/bootloader/bootloader.elf --out /hww/bundle
else
    A=build/artifacts/$TREZOR_MODEL
    cp $A/bootloader.bin /hww/bootloader.bin
    uv run python -I /hww-lib/export_bundle.py --log /hww/cclog --compdb $A/bootloader.cc.json \
        --elf $A/bootloader.elf --map $A/bootloader.map --out /hww/bundle
fi
EOS
    TREZOR_SNAPSHOT_NETWORK=${TREZOR_SNAPSHOT_NETWORK:-host} trezor_in_snapshot "$RUN/build/.script"
    cmp -s "$RUN/build/bootloader.bin" "$(trezor_boot_official_bin)" ||
        die "the instrumented rebuild differs from the official build"
    log "instrumented rebuild is identical to the official build"
}

trezor_boot_extract() {
    local ex=$RUN/extract start official same=false
    start=$(trezor_layout BOOTLOADER_START)
    [ -n "$start" ] || die "no BOOTLOADER_START in the model's memory.ld"
    hwwpy fwimage trezor-boot "$RUN/published/image.bin" --out "$ex" --header-addr "$start" \
        --chunk-size "$TREZOR_CHUNK" --hash "$TREZOR_HASH" ||
        die "the published image's header does not commit to its code"
    official=$(trezor_boot_official_bin)
    # The build leaves the header's code hashes zero (the signing tool fills them; the
    # fingerprint build-docker.sh prints recomputes them): compare with them zeroed on both
    # sides, the published hashes being checked against the code above.
    # TRZQ (Safe 7): the build signs with development keys; the header and the code are
    # compared with the signatures zeroed on both sides (the published root being computed
    # from them above).
    python3 -I -c 'import json, sys
a = bytearray(open(sys.argv[1], "rb").read()); b = bytearray(open(sys.argv[2], "rb").read())
info = json.load(open(sys.argv[3]))
if info["format"] == "trezor-boot-trzq":
    s, e = info["signatures_range"]
    b[s:e] = bytes(e - s)
else:
    a[0x20:0x220] = bytes(0x200); b[0x20:0x220] = bytes(0x200)
sys.exit(a != b)' "$ex/unsigned.bin" "$official" "$ex/image.json" && same=true
    jq --argjson same "$same" --arg built "$(sha256 "$official")" --arg cpu "$CVERIF_CPU" \
        '. + {rebuild_identical: $same, rebuild_compared: (if .format == "trezor-boot-trzq" then "signatures zeroed" else "signature and code hashes zeroed" end),
              rebuild_sha256: $built, cpu: $cpu}' \
        "$ex/image.json" >"$ex/image.json.new" && mv "$ex/image.json.new" "$ex/image.json"
    if $same; then
        log "published image (signatures, and code hashes of TRZB headers, zeroed) is byte-identical to the reproducible build"
    else
        warn "published image differs from the reproducible build"
    fi
    hwwpy fwimage transplant "$RUN/build/bundle/firmware.elf" "$ex/unsigned.bin" --code-addr "$start" \
        --outside-ok --out "$ex/firmware.elf"
    [ "$(jq '[.outside[] | select(.code)] | length' "$ex/firmware.elf.json")" = 0 ] ||
        die "a code section is outside the published image"
    [ "$(jq '[.uncovered[] | select(.all_ff | not)] | length' "$ex/firmware.elf.json")" = 0 ] ||
        die "a range of the published image is in no section of the ELF"
    jq --slurpfile t "$ex/firmware.elf.json" '. + {elf: "firmware.elf", transplant: $t[0]}' \
        "$ex/image.json" >"$ex/image.json.new" && mv "$ex/image.json.new" "$ex/image.json"
    log "transplanted: $(jq '[.sections[].bytes_changed] | add' "$ex/firmware.elf.json") bytes differ from the rebuild"
    hwwpy linkmap --run "$RUN" >"$ex/composition.txt"
}
