# Cypherock X1: shared steps of the application firmware targets. Sourced by
# targets/cypherock/<name>.sh, which sets
#   CY_ASSET     file name of the image on the GitHub release (Cypherock-Main.bin,
#                Cypherock-Main-BTC.bin)
#   CY_VARIANT   the release workflow's coin_support_variant (MULTI_COIN, BTC_ONLY)
# See docs/vendors/cypherock.md.
#
# The published file is the raw `objcopy -O binary` output of the build, loaded at
# 0x08023000 (no header: the bootloader's signed package is not published). The release body
# gives its sha256; the image itself embeds the 7-digit commit and the tag it was built from
# (version.c, written by CMakeLists.txt).
#
# Build environment: .github/workflows/containerized-build.yml runs cmake + ninja in the
# container cypherock/x1-firmware-builder:<tag> with the checkout at
# /__w/x1_wallet_firmware/x1_wallet_firmware/x1_wallet_firmware (GitHub's container job
# layout). Here the same commands run at the same path, in that container pulled from Docker
# Hub by lib/hww/oci.py and run with bwrap in a user namespace as uid 0 (as the CI job's root),
# without network.
# shellcheck shell=bash

CY_GH=Cypherock/x1_wallet_firmware
CY_REPO=https://github.com/$CY_GH.git
CY_CODE_ADDR=08023000 # STM32L486RGTX_FLASH.ld: FLASH ORIGIN = 0x8023000
CY_CPU=cortex-m4      # utilities/cmake/firmware/firmware.cmake: -mcpu=cortex-m4 -mfpu=fpv4-sp-d16 -mfloat-abi=hard
CY_FPU=fpv4-sp-d16
CY_VENDOR=Cypherock
CY_CI_DIR=/__w/x1_wallet_firmware/x1_wallet_firmware/x1_wallet_firmware
CY_BUILD_DIR=build_${CY_VENDOR}_$CY_VARIANT # the workflow's BUILD_DIR
CY_PROJECT=$CY_VENDOR-Main # CMakeLists.txt project name (-BTC appended for BTC_ONLY)
[ "$CY_VARIANT" != BTC_ONLY ] || CY_PROJECT=$CY_PROJECT-BTC

# Constant-time specs: the crypto library is trezor-crypto-derived (common/libraries/crypto).
CT_SPECS=${CT_SPECS:-"trezor-crypto"}

cy_tag() { echo "v$VERSION"; }
cy_src() { echo "$RUN/src/x1_wallet_firmware"; }

cy_gh_api() {
    if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
        gh api "$1"
    else
        curl -fsSL -H 'Accept: application/vnd.github+json' "https://api.github.com/$1"
    fi
}

# Releases with the asset, numbered vMAJOR.MINOR.N. Builds before 0.4.773 were not made in
# the container (VERIFY.md), and the asset layout of those has not been checked: left out.
t_releases() {
    local page=1 p
    while :; do
        p=$(cy_gh_api "repos/$CY_GH/releases?per_page=100&page=$page")
        [ "$(jq length <<<"$p")" -gt 0 ] || break
        jq -r --arg a "$CY_ASSET" '.[] | select(.draft | not) | select(any(.assets[]; .name == $a))
            | select(.tag_name | test("^v[0-9]+\\.[0-9]+\\.[0-9]+$"))
            | (.tag_name | ltrimstr("v") | split(".") | map(tonumber)) as $v
            | select($v[0] > 0 or $v[1] > 4 or ($v[1] == 4 and $v[2] >= 773))
            | "\(.tag_name | ltrimstr("v")) \(.tag_name) \(.published_at)"' <<<"$p"
        page=$((page + 1))
    done
}

# The release body states the sha256 of each binary; GitHub's asset digest is checked by the
# download; version.txt gives the version the image carries (major:minor:patch:build, the
# release number being major.minor.(patch*256+build)). The image embeds the tag and the
# 7-digit commit it was built from (version.c: GIT_BRANCH, GIT_TAG, GIT_REV).
t_fetch() {
    local dir=$RUN/published tag
    tag=$(cy_tag)
    mkdir -p "$dir"
    cy_gh_api "repos/$CY_GH/releases/tags/$tag" >"$dir/release.json.new" || die "no GitHub release $tag"
    mv "$dir/release.json.new" "$dir/release.json"
    local url digest vurl vdigest
    url=$(jq -r --arg a "$CY_ASSET" '.assets[] | select(.name == $a) | .browser_download_url' "$dir/release.json")
    [ -n "$url" ] || die "release $tag has no $CY_ASSET"
    digest=$(jq -r --arg a "$CY_ASSET" '.assets[] | select(.name == $a) | .digest // ""' "$dir/release.json")
    fetch "$url" "$dir/$CY_ASSET" "${digest#sha256:}"
    ln -sf "$CY_ASSET" "$dir/image.bin"
    vurl=$(jq -r '.assets[] | select(.name == "version.txt") | .browser_download_url' "$dir/release.json")
    if [ -n "$vurl" ]; then
        vdigest=$(jq -r '.assets[] | select(.name == "version.txt") | .digest // ""' "$dir/release.json")
        fetch "$vurl" "$dir/version.txt" "${vdigest#sha256:}"
    fi
    python3 -I - "$dir/release.json" "$dir/$CY_ASSET" "$CY_ASSET" "$dir/version.txt" "$url" "$VERSION" \
        "$dir/published.json" <<'EOF' ||
import hashlib, json, os, re, sys
rel, img, asset, vtxt, url, version, out = sys.argv[1:]
r = json.load(open(rel))
data = open(img, "rb").read()
full = hashlib.sha256(data).hexdigest()
body = r.get("body") or ""
p = {"url": url, "file": asset, "sha256": full, "size": len(data),
     "github_digest": next((a.get("digest") for a in r["assets"] if a["name"] == asset), None),
     "release_url": r["html_url"], "published_at": r["published_at"],
     "release_author": r["author"]["login"], "target_commitish": r["target_commitish"],
     "assets": [a["name"] for a in r["assets"]], "source_commit": None}
errors = []
m = re.search(r"\*\*" + re.escape(asset) + r"\*\*\s*:\s*([0-9a-f]{64})", body)
p["release_body_sha256"] = m.group(1) if m else None
if not m:
    errors.append("the release body gives no sha256 for %s" % asset)
elif m.group(1) != full:
    errors.append("%s sha256 %s, the release body says %s" % (asset, full, m.group(1)))
m = re.search(r"Application version:\s*([0-9.]+)", body)
p["release_body_version"] = m.group(1) if m else None
if m and m.group(1) != version:
    errors.append("the release body says application version %s" % m.group(1))
if os.path.exists(vtxt):
    t = open(vtxt).read()
    p["version_txt"] = t
    m = re.search(r"firmware version=(\d+):(\d+):(\d+):(\d+)", t)
    if not m:
        errors.append("version.txt has no firmware version")
    else:
        a, b, c, d = map(int, m.groups())
        p["version_txt_version"] = "%d.%d.%d" % (a, b, c * 256 + d)
        if p["version_txt_version"] != version:
            errors.append("version.txt is %s (%s), not %s" % (m.group(0), p["version_txt_version"], version))
# version.c in the image: "HEAD\0..." GIT_BRANCH, then GIT_TAG and GIT_REV, NUL-padded.
m = re.search(rb"(?<=\0)(v" + re.escape(version.encode()) + rb")\0+([0-9a-f]{7,40})(\+?)\0", data)
if not m:
    errors.append("the image does not carry the tag v%s and a commit (version.c)" % version)
else:
    p["image_git_tag"] = m.group(1).decode()
    p["image_git_rev"] = m.group(2).decode()
    p["image_git_dirty"] = m.group(3) == b"+"
    if p["image_git_dirty"]:
        errors.append("the image was built from a modified tree (GIT_REV %s+)" % p["image_git_rev"])
json.dump(p, open(out, "w"), indent=1)
if errors:
    sys.exit("\n".join(errors))
EOF
        die "the release metadata does not agree with the published image"
    log "published image $CY_ASSET sha256 $(jq -r .sha256 "$dir/published.json") (as the release body says), built from $(jq -r .image_git_tag "$dir/published.json") at $(jq -r .image_git_rev "$dir/published.json") (version.c in the image)"
}

t_source() {
    local tag rev src short
    tag=$(cy_tag)
    src=$(cy_src)
    rev=$(git_checkout "$CY_REPO" "$tag" "$src")
    short=$(jq -r '.image_git_rev // ""' "$RUN/published/published.json")
    [ -n "$short" ] && [[ $rev == "$short"* ]] ||
        die "the tag $tag is at $rev, the image says it was built from $short"
    # The workflow's checkout: submodules: recursive.
    git -C "$src" submodule update --init --recursive --quiet
    git -C "$src" submodule status --recursive >"$RUN/submodules.txt"
    if [ -f "$RUN/published/version.txt" ] && ! cmp -s "$RUN/published/version.txt" "$src/version.txt"; then
        warn "version.txt of the release differs from the one at $tag"
    fi
    jq -n --arg repo "$CY_REPO" --arg tag "$tag" --arg commit "$rev" --arg short "$short" \
        --rawfile subs "$RUN/submodules.txt" \
        '{repo: $repo, tag: $tag, commit: $commit, image_git_rev: $short,
          submodules: ($subs | split("\n") | map(select(length > 0) | ltrimstr(" ")))}' >"$RUN/source.json"
    log "source $tag at $rev (the image names $short; the tag is lightweight, the release names no commit)"
}

# The container the release workflow runs (read from it at the tag).
cy_image() {
    local img
    img=$(sed -n 's/^ *image: *//p' "$(cy_src)/.github/workflows/containerized-build.yml" | head -1)
    [ -n "$img" ] || die "no container image in .github/workflows/containerized-build.yml"
    echo "$img"
}

# The build environment as a root filesystem under work/env (shared by runs of the same image).
cy_env() {
    local ref dir
    ref=$(cy_image)
    dir=$HWW_WORK/env/$(echo "$ref" | tr '/:@' '---')
    mkdir -p "$HWW_WORK/env"
    (
        flock 9
        if [ ! -f "$dir/image.json" ]; then
            log "pull the build container $ref into $dir"
            rm -rf "$dir"
            hwwpy oci pull "$ref" --out "$dir" >&2 || die "cannot pull $ref"
        fi
    ) 9>"$dir.lock"
    [ -f "$dir/image.json" ] || die "no build container in $dir"
    echo "$dir"
}

# cy_in_env OUT SCRIPT: run SCRIPT (bash) in the build container as root, the checkout at the
# CI job's path, OUT at /hww and lib/container at /hww-lib (read-only). The container's file
# system is a throw-away overlay; no network.
cy_in_env() {
    local out=$1 script=$2 env
    need bwrap
    env=$(cy_env)
    local args=(--unshare-user --uid 0 --gid 0 --unshare-net --unshare-pid --unshare-ipc --unshare-uts
        --hostname x1-build --die-with-parent --new-session
        --overlay-src "$env/rootfs" --tmp-overlay / --proc /proc --dev /dev
        --bind "$(cy_src)" "$CY_CI_DIR" --bind "$out" /hww --ro-bind "$HWW_ROOT/lib/container" /hww-lib
        --clearenv --setenv HOME /root --setenv HOSTNAME x1-build)
    local e
    while IFS= read -r e; do
        args+=(--setenv "${e%%=*}" "${e#*=}")
    done < <(jq -r '.env[]' "$env/image.json")
    bwrap "${args[@]}" /bin/bash "$script"
}

# The build script, for the official build (INSTRUMENT=0) and the instrumented one (1): the
# workflow's commands from a clean build directory and generated/, the outputs copied to /hww.
cy_build_script() {
    local instrument=$1
    {
        echo "set -e"
        echo "INSTRUMENT=$instrument BUILD_DIR=$CY_BUILD_DIR PROJECT=$CY_PROJECT CI_DIR=$CY_CI_DIR"
        if [ "$CY_VARIANT" = BTC_ONLY ]; then echo "BTC_ONLY_FLAG=ON"; else echo "BTC_ONLY_FLAG=OFF"; fi
        echo "VENDOR=$CY_VENDOR"
        cat <<'EOF'
cd "$CI_DIR"
rm -rf "$BUILD_DIR" generated
mkdir -p "$BUILD_DIR"
if [ "$INSTRUMENT" = 1 ]; then
    mkdir -p /hww/cclog /hww/ccwrap
    for t in arm-none-eabi-gcc arm-none-eabi-cc arm-none-eabi-g++ arm-none-eabi-ar; do
        ln -s /hww-lib/ccwrap.sh /hww/ccwrap/$t
    done
    export HWW_CCLOG=/hww/cclog PATH=/hww/ccwrap:$PATH
fi
{
    arm-none-eabi-gcc --version | head -1
    cmake --version | head -1
    echo "ninja $(ninja --version)"
    python3 --version
} >/hww/tools.txt
cmake -B "${BUILD_DIR}" \
      -DDEV_SWITCH=OFF \
      -DUNIT_TESTS_SWITCH:BOOL=OFF \
      -DBTC_ONLY:BOOL="${BTC_ONLY_FLAG}" \
      -DSIGN_BINARY=OFF \
      -DCMAKE_BUILD_TYPE:STRING="Release" \
      -DFIRMWARE_TYPE="Main" \
      -DCMAKE_EXPORT_COMPILE_COMMANDS:BOOL=OFF \
      -DCMAKE_BUILD_PLATFORM:STRING="Device" \
      -DVENDOR="${VENDOR}" \
      -G "Ninja" . >/hww/build.log 2>&1
ninja -C "${BUILD_DIR}" -j"${HWW_JOBS:-16}" >>/hww/build.log 2>&1
cp "$BUILD_DIR/$PROJECT.elf" "$BUILD_DIR/$PROJECT.bin" "$BUILD_DIR/$PROJECT.map" "$BUILD_DIR/version.c" /hww/
if [ "$INSTRUMENT" = 1 ]; then
    unset HWW_CCLOG
    python3 -I /hww-lib/export_bundle.py --log /hww/cclog --elf "$BUILD_DIR/$PROJECT.elf" --out /hww/bundle
fi
EOF
    }
}

# The vendor's build: the release workflow's command in its container, unmodified.
cy_official_build() {
    local out=$RUN/official
    if [ -f "$RUN/official.ok" ]; then
        log "official build already done"
        return
    fi
    rm -rf "$out"
    mkdir -p "$out"
    cy_build_script 0 >"$out/.build.sh"
    log "official build: the release workflow's cmake + ninja in $(cy_image) (log: $out/build.log)"
    HWW_JOBS=$HWW_JOBS cy_in_env "$out" /hww/.build.sh >"$out/bwrap.log" 2>&1 ||
        die "official build failed, see $out/build.log and $out/bwrap.log"
    [ -s "$out/$CY_PROJECT.bin" ] || die "the official build left no $CY_PROJECT.bin"
    local got want env
    env=$(cy_env)
    got=$(sha256 "$out/$CY_PROJECT.bin")
    want=$(jq -r .sha256 "$RUN/published/published.json")
    jq -n --arg got "$got" --arg want "$want" --arg img "$(cy_image)" --rawfile tools "$out/tools.txt" \
        --slurpfile env "$env/image.json" \
        '{image: $img, image_manifest_digest: $env[0].manifest_digest, image_config_digest: $env[0].config_digest,
          tools: ($tools | split("\n") | map(select(length > 0))),
          sha256: $got, published_sha256: $want, reproduces: ($got == $want)}' >"$RUN/official.json"
    if [ "$got" = "$want" ]; then
        log "official build reproduces the published image ($got)"
    else
        warn "official build $got differs from the published $want"
    fi
    touch "$RUN/official.ok"
}

# The instrumented rebuild: the same container, path and commands, with compiler and
# archiver wrappers first on PATH before cmake runs (the toolchain file takes the compiler's
# directory from `which arm-none-eabi-gcc`; the post-build objcopy is called by name).
cy_instrumented_build() {
    local out=$RUN/build
    if [ -f "$out/bundle/manifest.tsv" ]; then
        log "instrumented build already done"
        return
    fi
    rm -rf "$out"
    mkdir -p "$out"
    cy_build_script 1 >"$out/.build.sh"
    log "instrumented rebuild in $(cy_image) (log: $out/build.log)"
    HWW_JOBS=$HWW_JOBS cy_in_env "$out" /hww/.build.sh >"$out/bwrap.log" 2>&1 ||
        die "instrumented rebuild failed, see $out/build.log and $out/bwrap.log"
    cmp -s "$out/$CY_PROJECT.bin" "$RUN/official/$CY_PROJECT.bin" ||
        die "the instrumented rebuild differs from the official build"
    log "instrumented rebuild is identical to the official build; bundle: $(jq length "$out/bundle/compile_commands.json") units"
}

t_build() {
    cy_official_build
    cy_instrumented_build
}

# The published file is the image: code.bin = unsigned.bin = the file. Checked: the vector
# table (initial stack pointer in RAM, reset handler in the image, Thumb).
t_extract() {
    local ex=$RUN/extract official=$RUN/official/$CY_PROJECT.bin
    rm -rf "$ex"
    mkdir -p "$ex"
    cp "$RUN/published/image.bin" "$ex/code.bin"
    cp "$RUN/published/image.bin" "$ex/unsigned.bin"
    python3 -I - "$ex/code.bin" "$CY_CODE_ADDR" "$official" "$CY_CPU" "$CY_FPU" "$ex/image.json" <<'EOF' ||
import hashlib, json, struct, sys
code, addr, official, cpu, fpu, out = sys.argv[1:]
d = open(code, "rb").read()
o = open(official, "rb").read()
addr = int(addr, 16)
sp, reset = struct.unpack_from("<II", d, 0)
h = hashlib.sha256(d).hexdigest()
img = {"format": "raw", "code_addr": addr, "code_len": len(d), "signed": False,
       "image_sha256": h, "unsigned_sha256": h, "code_sha256": h,
       "initial_sp": "%#x" % sp, "reset_handler": "%#x" % reset,
       "vectors_ok": 0x20000000 <= sp <= 0x20018000 and reset & 1 == 1 and addr <= reset - 1 < addr + len(d),
       "rebuild_identical": d == o, "rebuild_sha256": hashlib.sha256(o).hexdigest(), "rebuild_len": len(o),
       "cpu": cpu, "fpu": fpu}
json.dump(img, open(out, "w"), indent=1)
if not img["vectors_ok"]:
    sys.exit("the vector table does not look like this image's (SP %#x, reset %#x)" % (sp, reset))
EOF
        die "the published image is not a raw image at 0x$CY_CODE_ADDR"
    log "raw image at 0x$CY_CODE_ADDR, $(jq .code_len "$ex/image.json") bytes, SP $(jq -r .initial_sp "$ex/image.json"), reset $(jq -r .reset_handler "$ex/image.json")"
    if [ "$(jq -r .rebuild_identical "$ex/image.json")" = true ]; then
        log "published image is byte-identical to the reproducible build"
    else
        warn "published image differs from the reproducible build ($(cmp -l "$ex/code.bin" "$official" 2>/dev/null | wc -l) bytes differ; sizes $(stat -c %s "$ex/code.bin") / $(stat -c %s "$official"))"
    fi
    hwwpy fwimage transplant "$RUN/build/bundle/firmware.elf" "$ex/code.bin" \
        --code-addr "$CY_CODE_ADDR" --out "$ex/firmware.elf"
    jq --slurpfile t "$ex/firmware.elf.json" '. + {elf: "firmware.elf", transplant: $t[0]}' \
        "$ex/image.json" >"$ex/image.json.new" && mv "$ex/image.json.new" "$ex/image.json"
    # Uncovered bytes: objcopy -O binary fills the alignment gaps between sections with zeros
    # (.isr_vector to the 64-aligned .text, .text to the 16-aligned .rodata). Accepted when
    # zero and shorter than 64 bytes; anything else must be erased flash.
    local gaps
    gaps=$(jq '[.uncovered[] | select((.all_ff or (.all_zero and .size < 64)) | not)] | length' "$ex/firmware.elf.json")
    [ "$gaps" = 0 ] || die "$gaps range(s) of the published image are in no section of the ELF"
    log "transplanted: $(jq '[.sections[].bytes_changed] | add' "$ex/firmware.elf.json") bytes differ from the rebuild"
    hwwpy linkmap --run "$RUN" >"$ex/composition.txt" || warn "linkmap failed"
}

t_verify() {
    # shellcheck disable=SC2086
    hwwpy verify --run "$RUN" --cverif "$(cverif_bin)" --jobs "$HWW_JOBS" ${HWW_VERIFY_ARGS:-}
}

t_report() {
    hwwpy report --run "$RUN" --out "$RESULTS" --target "$TARGET" --version "$VERSION"
}
