# DESC: OneKey Pro, STM32H747 Cortex-M7, firmware (Trezor core fork: C + MicroPython + Rust; C verified)
# shellcheck shell=bash
#
# OneKey publishes Pro releases as GitHub releases of OneKeyHQ/firmware-pro: tag v<version>
# (and v<version>-btc for the Bitcoin-only build, bootloader-v<version> for the bootloader).
# The asset is named pro.<version>-Stable-<MMDD>-<short commit>.signed.bin. Everything
# OneKey-Pro specific is prefixed onekey_pro_ (other OneKey targets live next to this one).

# Constant-time specs (ct/*.ct, docs/constant-time.md). trezor-storage is not linked: the
# PIN and the keys are in the THD89 secure element (ct/onekey-core.ct marks the MCU side).
CT_SPECS=${CT_SPECS:-"trezor-crypto secp256k1-zkp onekey-core"}

ONEKEY_PRO_REPO=https://github.com/OneKeyHQ/firmware-pro.git
ONEKEY_PRO_API=https://api.github.com/repos/OneKeyHQ/firmware-pro
# What is verified: tag prefix and asset pattern (the bootloader target overrides these).
ONEKEY_PRO_TAG_PREFIX=${ONEKEY_PRO_TAG_PREFIX:-v}
ONEKEY_PRO_ASSET_RE=${ONEKEY_PRO_ASSET_RE:-'^pro\.%s-Stable-[0-9]{4}-([0-9a-f]{7,})\.signed\.bin$'}

t_releases() {
    curl -fsSL "$ONEKEY_PRO_API/releases?per_page=100" | python3 -I -c 'import json,re,sys
pre = sys.argv[1]
for r in json.load(sys.stdin):
    t = r["tag_name"]
    if not t.startswith(pre) or not re.match(r"^\d", t[len(pre):]) or t.endswith("-btc"):
        continue
    print(t[len(pre):], r["published_at"], " ".join(a["name"] for a in r["assets"]))' "$ONEKEY_PRO_TAG_PREFIX"
}

# onekey_pro_release: the GitHub release of $VERSION, saved in the run directory, and the
# one asset that is the image (name, URL, GitHub's sha256 digest, the commit in its name).
onekey_pro_release() {
    local dir=$RUN/published tag=$ONEKEY_PRO_TAG_PREFIX$VERSION
    mkdir -p "$dir"
    curl -fsSL "$ONEKEY_PRO_API/releases/tags/$tag" -o "$dir/release.json.new" ||
        die "no GitHub release $tag"
    mv "$dir/release.json.new" "$dir/release.json"
    python3 -I -c 'import json,re,sys
rel = json.load(open(sys.argv[1]))
pat = sys.argv[3] % re.escape(sys.argv[2])
hits = [a for a in rel["assets"] if re.match(pat, a["name"])]
if len(hits) != 1:
    sys.exit("expected one asset matching %s in %s, found %s" % (pat, rel["tag_name"], [a["name"] for a in hits]))
a = hits[0]
json.dump({"tag": rel["tag_name"], "published_at": rel["published_at"], "name": a["name"],
           "url": a["browser_download_url"], "digest": a.get("digest"),
           "short_commit": re.match(pat, a["name"]).group(1),
           "other_assets": [x["name"] for x in rel["assets"] if x is not a]},
          open(sys.argv[4], "w"), indent=1)' "$dir/release.json" "$VERSION" "$ONEKEY_PRO_ASSET_RE" "$dir/asset.json"
}

t_fetch() {
    onekey_pro_release
    local a=$RUN/published/asset.json name digest sha
    name=$(jq -r .name "$a")
    digest=$(jq -r '.digest // ""' "$a")
    fetch "$(jq -r .url "$a")" "$RUN/published/$name" "${digest#sha256:}"
    ln -sf "$name" "$RUN/published/image.bin"
    sha=$(sha256 "$RUN/published/$name")
    # The vendor names the commit only by the short hash in the asset name; t_source
    # resolves the tag and checks that it starts with it.
    jq --arg sha "$sha" '{url: .url, file: .name, sha256: $sha, github_digest: .digest,
        tag: .tag, published_at: .published_at, source_commit_short: .short_commit,
        other_assets: .other_assets}' "$a" >"$RUN/published/published.json"
    log "published image $name sha256 $sha (matches GitHub's asset digest)"
    onekey_pro_app_channel
}

# What the OneKey app installs: https://data.onekey.so/config.json, key "pro". For the
# firmware it serves the image with the secure element (THD89) images appended; for the
# bootloader, the same file as GitHub. Recorded in published.json: whether the app's file
# starts with (or is) the GitHub image.
ONEKEY_PRO_APP_CONFIG=https://data.onekey.so/config.json
ONEKEY_PRO_APP_FIELD=${ONEKEY_PRO_APP_FIELD:-firmware}  # or bootloader
onekey_pro_app_channel() {
    local dir=$RUN/published/app-channel entry url img=$RUN/published/image.bin
    mkdir -p "$dir"
    curl -fsSL "$ONEKEY_PRO_APP_CONFIG" -o "$dir/config.json" || { warn "app channel unreachable"; return 0; }
    entry=$(python3 -I -c 'import json,sys
c = json.load(open(sys.argv[1]))["pro"]
v = [int(x) for x in sys.argv[2].split(".")]
for key in sorted(k for k in c if k.startswith("firmware-v")):
    for e in c[key]:
        if sys.argv[3] == "firmware" and e.get("version") == v:
            print(json.dumps({"channel": key, "url": e["url"], "size": e.get("expectedSize"),
                              "fingerprint": e.get("fingerprint")})); sys.exit()
        if sys.argv[3] == "bootloader" and e.get("displayBootloaderVersion") == v:
            print(json.dumps({"channel": key, "url": e["bootloaderResource"], "size": e.get("bootloaderExpectedSize"),
                              "version_field": e.get("bootloaderVersion")})); sys.exit()' \
        "$dir/config.json" "$VERSION" "$ONEKEY_PRO_APP_FIELD")
    if [ -z "$entry" ]; then
        warn "the app channel does not list $VERSION (no longer current?)"
        jq '. + {app_channel: null}' "$RUN/published/published.json" >"$RUN/published/p.new" &&
            mv "$RUN/published/p.new" "$RUN/published/published.json"
        return 0
    fi
    url=$(jq -r .url <<<"$entry")
    fetch "$url" "$dir/$(basename "$url")"
    local f=$dir/$(basename "$url") n prefix=false
    n=$(stat -L -c %s "$img")
    head -c "$n" "$f" | cmp -s - "$img" && prefix=true
    jq --argjson e "$entry" --arg sha "$(sha256 "$f")" --argjson prefix "$prefix" \
        --argjson extra "$(( $(stat -c %s "$f") - n ))" \
        '. + {app_channel: ($e + {sha256: $sha, starts_with_github_image: $prefix, bytes_after_image: $extra})}' \
        "$RUN/published/published.json" >"$RUN/published/p.new" && mv "$RUN/published/p.new" "$RUN/published/published.json"
    $prefix || die "the app channel's file does not start with the GitHub image"
    log "app channel ($url): starts with the GitHub image, then $(( $(stat -c %s "$f") - n )) more bytes"
}

t_source() {
    local tag=$ONEKEY_PRO_TAG_PREFIX$VERSION short got
    short=$(jq -r .source_commit_short "$RUN/published/published.json")
    SRC=$RUN/src/firmware-pro
    got=$(git_checkout "$ONEKEY_PRO_REPO" "$tag" "$SRC")
    case $got in "$short"*) ;; *) die "tag $tag is at $got, the asset name says $short" ;; esac
    if [ ! -f "$RUN/src/.submodules.ok" ]; then
        log "submodules"
        git -C "$SRC" submodule update --init --recursive --depth 1 --quiet ||
            git -C "$SRC" submodule update --init --recursive --quiet || die "submodule update failed"
        touch "$RUN/src/.submodules.ok"
    fi
    jq -n --arg repo "$ONEKEY_PRO_REPO" --arg tag "$tag" --arg commit "$got" \
        '{repo: $repo, tag: $tag, commit: $commit}' >"$RUN/source.json"
    # published.json gets the full commit, so that the report links source and release.
    jq --arg c "$got" '. + {source_commit: $c}' "$RUN/published/published.json" >"$RUN/published/published.json.new" &&
        mv "$RUN/published/published.json.new" "$RUN/published/published.json"
    log "source $tag at $got (the commit the asset name gives, $short)"
}

# ---- build -------------------------------------------------------------------------
#
# OneKey's build-docker.sh does not build the Pro: it knows only the touch/mini/classic
# families, clones another repository (OneKeyHQ/onekey-firmware) and pulls the Docker Hub
# image lyxyx/onekey-build by its mutable :latest tag (see docs/vendors/onekey-core.md).
# The Pro release images come from the GitHub Actions workflow .github/workflows/build-pro.yml:
# Nix 2.23.3 on ubuntu-latest, `nix-shell` with the repository's shell.nix (nixpkgs and the
# Rust nightly pinned by hash), `poetry run make -C core build_firmware` with PRODUCTION=1,
# then core/tools/headertool.py to fill in the code hashes and sign. That is what is
# reproduced here, in a container of our own: nixos/nix:2.23.3 pinned by digest, the
# environment of ci/shell.nix realised into it, the checkout at the path CI uses.

ONEKEY_PRO_NIX_IMAGE=nixos/nix@sha256:5a2a7ee72e88528ff9422f16a8a0be580d8c173928369a20e8a6ba77a55cd95d  # nixos/nix:2.23.3
ONEKEY_PRO_CI_DIR=/home/runner/work/firmware-pro/firmware-pro
ONEKEY_PRO_MAKE_TARGETS=${ONEKEY_PRO_MAKE_TARGETS:-build_boardloader build_bootloader build_firmware}
ONEKEY_PRO_ELF=${ONEKEY_PRO_ELF:-core/build/firmware/firmware.elf}
ONEKEY_PRO_BIN=${ONEKEY_PRO_BIN:-core/build/firmware/firmware.bin}
# The make target whose compiler calls make up the ELF verified (others are built as CI does).
ONEKEY_PRO_VERIFIED_TARGET=${ONEKEY_PRO_VERIFIED_TARGET:-build_firmware}

# The build image: ci/shell.nix (and the pyright package it refers to) realised on top of
# the pinned Nix image. Named after the hash of what goes in, prefixed onekey-pro-.
onekey_pro_env_image() {
    local ci=$RUN/src/firmware-pro/ci ctx=$RUN/build-env h img
    rm -rf "$ctx"
    mkdir -p "$ctx"
    cp "$ci/shell.nix" "$ctx/shell.nix"
    cp -r "$ci/pyright" "$ctx/pyright"
    # tools/version.sh (the boardloader and bootloader version in their BUILD_ID and file
    # names) runs /usr/bin/cpp: the CI runner's, outside the Nix environment. Here: the C
    # preprocessor of shell.nix's gcc11 (GCC's, as on Ubuntu; not clang's, first on PATH).
    printf '%s\n' "FROM $ONEKEY_PRO_NIX_IMAGE" "COPY . /env" "RUN nix-shell /env/shell.nix --run true" \
        "RUN mkdir -p /usr/bin && ln -s \"\$(nix-shell /env/shell.nix --run 'echo \$(dirname \$(type -P gcc))/cpp')\" /usr/bin/cpp && /usr/bin/cpp --version" \
        >"$ctx/Dockerfile"
    h=$(cd "$ctx" && find . -type f -print0 | sort -z | xargs -0 sha256sum | sha256sum | cut -c1-12)
    img=onekey-pro-env:$h
    if ! $DOCKER image inspect "$img" >/dev/null 2>&1; then
        log "building $img (Nix environment of ci/shell.nix; log: $RUN/build-env.log)"
        $DOCKER build -t "$img" "$ctx" >"$RUN/build-env.log" 2>&1 || die "build image failed, see $RUN/build-env.log"
    fi
    echo "$img"
}

# onekey_pro_in_env SCRIPT [docker args...]: run SCRIPT (bash) in the build image with the
# checkout at CI's path, HOME=/home/runner as on the CI runner (Cargo's registry goes
# there, kept in the run directory), the run's build directory at /hww and this
# repository's container helpers at /hww-lib.
onekey_pro_in_env() {
    local script=$1 img
    shift
    img=$(onekey_pro_env_image)
    mkdir -p "$RUN/build" "$RUN/home"
    cp "$script" "$RUN/build/.script.sh"
    $DOCKER run --rm --init "$@" \
        -v "$RUN/src/firmware-pro:$ONEKEY_PRO_CI_DIR" -v "$RUN/home:/home/runner" \
        -v "$RUN/build:/hww" -v "$HWW_ROOT/lib/container:/hww-lib:ro" \
        -w "$ONEKEY_PRO_CI_DIR" \
        --env HOME=/home/runner --env PRODUCTION=1 --env BITCOIN_ONLY=0 \
        --env GIT_CONFIG_COUNT=1 --env GIT_CONFIG_KEY_0=safe.directory --env GIT_CONFIG_VALUE_0='*' \
        --env HOST_UID="$(id -u)" --env HOST_GID="$(id -g)" \
        --env MAKE_TARGETS="$ONEKEY_PRO_MAKE_TARGETS" --env VERIFIED_TARGET="$ONEKEY_PRO_VERIFIED_TARGET" \
        --env ELF="$ONEKEY_PRO_ELF" --env BIN="$ONEKEY_PRO_BIN" --env JOBS="$HWW_JOBS" \
        "$img" bash /hww/.script.sh
}

# The vendor's build, as CI runs it (the signing step aside: it needs OneKey's keys).
onekey_pro_official_build() {
    if [ -f "$RUN/official.ok" ]; then
        log "official build already done"
        return
    fi
    mkdir -p "$RUN/build"
    cp "$HWW_ROOT/targets/onekey/pro.d/official.sh" "$RUN/build/.official"
    log "official build: make -C core $ONEKEY_PRO_MAKE_TARGETS (log: $RUN/official-build.log)"
    onekey_pro_in_env "$RUN/build/.official" >"$RUN/official-build.log" 2>&1 ||
        die "official build failed, see $RUN/official-build.log"
    touch "$RUN/official.ok"
}

# The same build again with every compiler and archiver call of the verified make target
# recorded, then the bundle. Offline: the official build fetched everything.
onekey_pro_instrumented_build() {
    if [ -f "$RUN/build/bundle/manifest.tsv" ]; then
        log "instrumented build already done"
        return
    fi
    rm -rf "$RUN/build/bundle" "$RUN/build/cclog" "$RUN/build/ccwrap"
    log "instrumented rebuild (log: $RUN/build/instrumented.log)"
    onekey_pro_in_env "$HWW_ROOT/targets/onekey/pro.d/instrumented.sh" --network=none \
        >"$RUN/build/instrumented.log" 2>&1 || die "instrumented build failed, see $RUN/build/instrumented.log"
    cmp -s "$RUN/build/instrumented.bin" "$RUN/build/official.bin" ||
        die "the instrumented rebuild differs from the official build"
    log "instrumented rebuild is identical to the official build"
}

t_build() {
    onekey_pro_official_build
    onekey_pro_instrumented_build
}

# ---- extract -----------------------------------------------------------------------
#
# Flash layout (core/Makefile, embed/firmware/memory_H.ld, SConscript.firmware): the file
# is the internal-flash part (vendor header, firmware header, .flash, .data) from
# 0x08060000, padded to 0x081E0000, followed by .flash2, which is loaded at 0x90000000
# (QSPI flash) and copied to SDRAM at 0xD1C00000 at boot. .flash2 holds data only (the
# frozen MicroPython bytecode and secp256k1-zkp's precomputed tables).
ONEKEY_PRO_HEADER_ADDR=${ONEKEY_PRO_HEADER_ADDR:-08060000}
ONEKEY_PRO_P1_LEN=${ONEKEY_PRO_P1_LEN:-180000}
ONEKEY_PRO_P2_ADDR=${ONEKEY_PRO_P2_ADDR-90000000}  # empty: one piece
ONEKEY_PRO_FORMAT=${ONEKEY_PRO_FORMAT:-onekey-core}
CVERIF_CPU=cortex-m7
CVERIF_FPU=fpv5-d16

# onekey_pro_diff A B: where two files of equal length differ, as JSON ranges (offsets).
onekey_pro_diff() {
    python3 -I -c 'import json,sys
a = open(sys.argv[1], "rb").read(); b = open(sys.argv[2], "rb").read()
out = []; nbytes = 0
for i in range(min(len(a), len(b))):
    if a[i] != b[i]:
        nbytes += 1
        if out and i - out[-1][1] <= 16:
            out[-1][1] = i + 1
        else:
            out.append([i, i + 1])
print(json.dumps({"len_a": len(a), "len_b": len(b), "bytes": nbytes, "ranges_total": len(out),
                  "ranges": [{"offset": s, "size": e - s} for s, e in out[:200]]}))' "$1" "$2"
}

# The offset of the firmware (or bootloader) header: after the vendor header, if any.
onekey_pro_hdr_off() {
    python3 -I -c 'import struct,sys
b = open(sys.argv[1], "rb").read(8)
print(struct.unpack_from("<I", b, 4)[0] if b[:4] == b"OKTV" else 0)' "$1"
}
onekey_pro_hdrlen() {
    python3 -I -c 'import struct,sys
o = int(sys.argv[2]); b = open(sys.argv[1], "rb").read(o + 8)
print(struct.unpack_from("<I", b, o + 4)[0])' "$1" "$(onekey_pro_hdr_off "$1")"
}
# onekey_pro_normalise IN OUT: IN with hdrlen, hash_block, hashes, sigmask, signature zeroed.
onekey_pro_normalise() {
    python3 -I -c 'import sys
b = bytearray(open(sys.argv[1], "rb").read()); o = int(sys.argv[3])
b[o + 4:o + 8] = bytes(4)
b[o + 0x1C:o + 0x220] = bytes(0x220 - 0x1C)
b[o + 0x3BF:o + 0x400] = bytes(65)
open(sys.argv[2], "wb").write(b)' "$1" "$2" "$(onekey_pro_hdr_off "$1")"
}

t_extract() {
    local ex=$RUN/extract official=$RUN/build/official.bin same=false
    rm -rf "$ex"
    mkdir -p "$ex"
    hwwpy fwimage "$ONEKEY_PRO_FORMAT" "$RUN/published/image.bin" --out "$ex" --header-addr "$ONEKEY_PRO_HEADER_ADDR" \
        --p1-len "$ONEKEY_PRO_P1_LEN" ${ONEKEY_PRO_P2_ADDR:+--p2-addr "$ONEKEY_PRO_P2_ADDR"} || die "image check failed"
    log "header: $(jq '[.chunk_hashes[] | select(.ok)] | length' "$ex/image.json") of $(jq '.chunk_hashes | length' "$ex/image.json") code hashes match"
    # CI's last step before signing, headertool.py -h, writes into the header the code
    # hashes, hash_block and (trezorlib rebuilds it from the header's structure) hdrlen; the
    # signing writes sigmask and signature. Those fields are zeroed on both sides before
    # comparing; their values in the build and in the image are recorded.
    onekey_pro_normalise "$ex/unhashed.bin" "$ex/published.cmp"
    onekey_pro_normalise "$official" "$ex/build.cmp"
    cmp -s "$ex/published.cmp" "$ex/build.cmp" && same=true
    onekey_pro_diff "$ex/published.cmp" "$ex/build.cmp" >"$ex/rebuild-diff.json"
    jq --argjson same "$same" --arg built "$(sha256 "$official")" --arg cpu "$CVERIF_CPU" --arg fpu "$CVERIF_FPU" \
        --slurpfile d "$ex/rebuild-diff.json" --argjson bh "$(onekey_pro_hdrlen "$official")" \
        --argjson ph "$(onekey_pro_hdrlen "$RUN/published/image.bin")" \
        '. + {rebuild_identical: $same, rebuild_sha256: $built, rebuild_diff: $d[0], cpu: $cpu, fpu: $fpu,
              rebuild_compared: "signature, sigmask, code hashes, hash_block and hdrlen zeroed on both sides (CI headertool -h and signing)",
              hdrlen_build: $bh, hdrlen_published: $ph}' \
        "$ex/image.json" >"$ex/image.json.new" && mv "$ex/image.json.new" "$ex/image.json"
    if [ "$(onekey_pro_hdrlen "$official")" != "$(onekey_pro_hdrlen "$RUN/published/image.bin")" ]; then
        log "hdrlen: the build writes $(onekey_pro_hdrlen "$official"), the image has $(onekey_pro_hdrlen "$RUN/published/image.bin") (headertool rewrites it)"
    fi
    if $same; then
        log "published image (fields of the signing step zeroed) is byte-identical to the reproducible build"
    else
        warn "published image differs from the reproducible build: $(jq .bytes "$ex/rebuild-diff.json") bytes in $(jq .ranges_total "$ex/rebuild-diff.json") ranges"
    fi
    onekey_pro_transplant
    hwwpy linkmap --run "$RUN"
}

# The rebuilt ELF with the published bytes in every loadable section: the internal-flash
# part of the image (headers included) at the header address, and the QSPI part.
onekey_pro_transplant() {
    local ex=$RUN/extract segs=(--segment "0@$ONEKEY_PRO_HEADER_ADDR")
    if [ -f "$ex/code2.bin" ]; then segs+=(--segment "$ONEKEY_PRO_P1_LEN@$ONEKEY_PRO_P2_ADDR"); fi
    # RAM sections with contents that objcopy -j leaves out of the image (.sram1, .sram3,
    # .exram: buffers the source initialises) are listed under "outside" and kept as built.
    hwwpy fwimage transplant "$RUN/build/bundle/firmware.elf" "$ex/unsigned.bin" --code-addr "$ONEKEY_PRO_HEADER_ADDR" \
        "${segs[@]}" --outside-ok --out "$ex/firmware.elf"
    log "not in the image, kept as built: $(jq -r '[.outside[] | .name + (if .code then " (CODE)" else "" end)] | join(" ")' "$ex/firmware.elf.json")"
    [ "$(jq '[.outside[] | select(.code)] | length' "$ex/firmware.elf.json")" = 0 ] ||
        die "a section with code is not in the published image"
    jq --slurpfile t "$ex/firmware.elf.json" '. + {elf: "firmware.elf", transplant: $t[0]}' \
        "$ex/image.json" >"$ex/image.json.new" && mv "$ex/image.json.new" "$ex/image.json"
    # objcopy --pad-to and the 512-byte alignment of .flash2 fill with zeros: only zero
    # (or erased) bytes may be outside every section.
    local gaps
    gaps=$(jq '[.uncovered[] | select((.all_ff or .all_zero) | not)] | length' "$ex/firmware.elf.json")
    [ "$gaps" = 0 ] || die "$gaps range(s) of the published image are in no section of the ELF and not fill"
    log "transplanted: $(jq '[.sections[].bytes_changed] | add' "$ex/firmware.elf.json") bytes differ from the rebuild;" \
        "$(jq '[.uncovered[].size] | add // 0' "$ex/firmware.elf.json") bytes of fill outside the sections"
}

t_verify() {
    # -DLV_CONF_INCLUDE_SIMPLE: what GCC's `#ifdef __has_include` / `__has_include("lv_conf.h")`
    # in LVGL's lv_conf_internal.h sets; cverif >= 0.2.2 reads `#ifdef __has_include` both ways
    # and its false branch's `#include "../../lv_conf.h"` does not exist, leaving every LVGL unit
    # unread (KarpelesLab/cverif#207). With the macro both ways include the same lv_conf.h.
    # 529 units in one run: cverif 0.2.4 needs more than the default 3 hours (at 3 h, 98 functions
    # were cut off and the constant-time checks left unsettled), so twice the deadline.
    HWW_TIMEOUT=$(( ${HWW_TIMEOUT:-10800} * 2 )) \
    hwwpy verify --run "$RUN" --cverif "$(cverif_bin)" --jobs "$HWW_JOBS" --extra=-DLV_CONF_INCLUDE_SIMPLE
}

t_report() {
    hwwpy report --run "$RUN" --out "$RESULTS" --target "$TARGET" --version "$VERSION"
}
