# Coldcard (Coinkite): shared steps. Sourced by targets/coldcard/<name>.sh.
# See docs/vendors/coldcard.md.
#
# Release metadata: releases/signatures.txt in the repository, a PGP clear-signed list of the
# sha256 of every published DFU file, signed by Coinkite's release key (CC_PGP_FPR). The files
# themselves are served at coldcard.com/downloads/<name>.
# shellcheck shell=bash

CC_GH=Coldcard/firmware
CC_REPO=https://github.com/$CC_GH.git
CC_RAW=https://raw.githubusercontent.com/$CC_GH
CC_DOWNLOADS=https://coldcard.com/downloads
# The key that signs releases/signatures.txt (stm32/shared.mk sign-release: gpg -u
# A3A31BAD5A2A5B10; "Peter D. Gray <peter@coinkite.com>"). Fetched from keys.openpgp.org; only
# a good signature by this exact primary key fingerprint is accepted.
CC_PGP_FPR=4589779ADFC14F3327534EA8A3A31BAD5A2A5B10
CC_PGP_URL=https://keys.openpgp.org/vks/v1/by-fingerprint/$CC_PGP_FPR
# STM32L4S5 (Mk4, Mk5, Q): Cortex-M4F; the builds use -mfpu=fpv4-sp-d16 -mfloat-abi=hard.
CVERIF_CPU=cortex-m4

cc_src() { echo "$RUN/src/firmware"; }

# releases/signatures.txt as of now (master), its PGP signature checked; writes
# $RUN/published/signatures.txt and signed-list.tsv (sha256 TAB name, newest first).
cc_signed_list() {
    local dir=$RUN/published key=$HWW_WORK/cache/coldcard-pgp-$CC_PGP_FPR.asc
    mkdir -p "$dir"
    need gpg curl
    fetch "$CC_PGP_URL" "$key"
    curl -fsSL "$CC_RAW/master/releases/signatures.txt" -o "$dir/signatures.txt.new" ||
        die "cannot download releases/signatures.txt"
    mv "$dir/signatures.txt.new" "$dir/signatures.txt"
    local gh status
    gh=$(mktemp -d)
    status=$(GNUPGHOME=$gh gpg --batch --quiet --import "$key" 2>/dev/null &&
        GNUPGHOME=$gh gpg --batch --status-fd 1 --verify "$dir/signatures.txt" 2>/dev/null) || true
    rm -rf "$gh"
    grep -q "^\[GNUPG:\] VALIDSIG .* $CC_PGP_FPR\$" <<<"$status" ||
        grep -q "^\[GNUPG:\] VALIDSIG $CC_PGP_FPR " <<<"$status" ||
        die "releases/signatures.txt: no good signature by $CC_PGP_FPR"
    grep '^\[GNUPG:\] VALIDSIG' <<<"$status" | head -1 >"$dir/signatures.status"
    hwwpy coldcard signed-list "$dir/signatures.txt" --out "$dir/signed-list.tsv"
    log "releases/signatures.txt: good signature by $CC_PGP_FPR ($(wc -l <"$dir/signed-list.tsv") hashes)"
}

# cc_download NAME: a file named in the signed list, downloaded from coldcard.com and checked
# against it. Prints the path.
cc_download() {
    local name=$1 want
    want=$(awk -F'\t' -v n="$name" '$2 == n {print $1; exit}' "$RUN/published/signed-list.tsv")
    [ -n "$want" ] || die "$name is not in releases/signatures.txt"
    fetch "$CC_DOWNLOADS/$name" "$HWW_WORK/cache/coldcard-downloads/$name" "$want"
    echo "$HWW_WORK/cache/coldcard-downloads/$name"
}

t_verify() {
    # shellcheck disable=SC2086
    hwwpy verify --run "$RUN" --cverif "$(cverif_bin)" --jobs "$HWW_JOBS" ${HWW_VERIFY_ARGS:-}
}

t_report() {
    hwwpy report --run "$RUN" --out "$RESULTS" --target "$TARGET" --version "$VERSION"
}

# cc_bwrap DIR... -- CMD: run CMD without network in a user namespace (bubblewrap) that sees
# the host's /usr and /etc read-only, and the given binds ("SRC:DST" read-write, "SRC:DST:ro"
# read-only). Builds then see the same paths on any host.
cc_bwrap() {
    need bwrap
    local args=(--unshare-all --die-with-parent --dev /dev --proc /proc --tmpfs /tmp
        --ro-bind /usr /usr --ro-bind /etc /etc --setenv HOME /tmp --setenv LC_ALL C --setenv TZ UTC)
    local d
    for d in /bin /sbin /lib /lib64 /lib32; do
        if [ -L "$d" ]; then
            args+=(--symlink "$(readlink "$d")" "$d")
        elif [ -d "$d" ]; then
            args+=(--ro-bind "$d" "$d")
        fi
    done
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

# ---- bootloaders -----------------------------------------------------------------------
# A bootloader target's script sets
#   CC_BL_DIR         stm32/<dir> of its source and committed releases (mk4-bootloader,
#                     q1-bootloader)
#   CC_BL_TAG_PREFIX  the vendor's tag of a release, <prefix><version> (Makefile `capture`)
#   CC_HW             the firmware line whose factory DFU carries it (mk, q1)
# and sources this file. VERSION is the bootloader's version.
#
# What is published: stm32/<dir>/releases/<version>/bootloader.{bin,dfu,lss} in the
# repository, with releases/<version>.txt giving their sha256 and the version string built in
# ("3.3.0 time=20260305.091240 git=master@e35f60ed": the build time and the branch and short
# commit it was built from); and the same bootloader.bin as the 0x08000000 element of every
# <date>-v<fw>-<hw>-coldcard-factory.dfu whose firmware release ships it, which signatures.txt
# lists. No reproducible build is documented: the build here is the bootloader's Makefile (its
# `release` flags) with the compiler the published ELF's .comment and -Werror point to
# (CC_BL_TOOLCHAIN below), and the result must be byte-identical.

# Arm GNU Toolchain the bootloader builds with (docs/vendors/coldcard.md, section 4: gcc 10, as
# -Werror with gcc 11's -Warray-parameter fails on ae.c; this one reproduces the published
# bytes).
CC_BL_TOOLCHAIN=gcc-arm-none-eabi-10.3-2021.10
CC_BL_TOOLCHAIN_URL=https://developer.arm.com/-/media/Files/downloads/gnu-rm/10.3-2021.10/gcc-arm-none-eabi-10.3-2021.10-x86_64-linux.tar.bz2
CC_BL_TOOLCHAIN_SHA256=97dbb4f019ad1650b732faffcc881689cedc14e2b7ee863d390e0a41ef16c9a3

cc_bl_releases() {
    git ls-remote --tags "$CC_REPO" "refs/tags/$CC_BL_TAG_PREFIX*" |
        sed -n "s|.*refs/tags/$CC_BL_TAG_PREFIX\([0-9.]*\)\$|\1|p" | sort -V
}

cc_bl_fetch() {
    local dir=$RUN/published
    mkdir -p "$dir/committed"
    cc_signed_list
    # The committed release record and binary (master: releases are committed after the tag).
    local f
    for f in "$VERSION.txt" "$VERSION/bootloader.bin" "$VERSION/bootloader.lss"; do
        curl -fsSL "$CC_RAW/master/stm32/$CC_BL_DIR/releases/$f" -o "$dir/committed/${f##*/}.new" ||
            die "no stm32/$CC_BL_DIR/releases/$f in the repository"
        mv "$dir/committed/${f##*/}.new" "$dir/committed/${f##*/}"
    done
    local txt=$dir/committed/$VERSION.txt want_bin want_lss
    want_bin=$(awk '$2 == "bootloader.bin" {print $1}' "$txt")
    want_lss=$(awk '$2 == "bootloader.lss" {print $1}' "$txt")
    [ "$(sha256 "$dir/committed/bootloader.bin")" = "$want_bin" ] ||
        die "releases/$VERSION/bootloader.bin is not the one releases/$VERSION.txt gives"
    [ "$(sha256 "$dir/committed/bootloader.lss")" = "$want_lss" ] ||
        die "releases/$VERSION/bootloader.lss is not the one releases/$VERSION.txt gives"
    # The factory DFUs of the line, newest first: the first one whose bootloader element is
    # the committed binary is the published image.
    local name path found= tried=0
    while read -r name; do
        tried=$((tried + 1))
        [ $tried -le "${CC_BL_MAX_TRIES:-40}" ] || break
        path=$(cc_download "$name")
        rm -rf "$dir/dfu"
        hwwpy coldcard dfu "$path" --out "$dir/dfu" || die "$name: bad DFU file"
        if [ -f "$dir/dfu/08000000.bin" ] && cmp -s "$dir/dfu/08000000.bin" "$dir/committed/bootloader.bin"; then
            found=$name
            break
        fi
    done < <(awk -F'\t' -v hw="-$CC_HW-coldcard-factory.dfu" 'substr($2, length($2) - length(hw) + 1) == hw {print $2}' \
        "$dir/signed-list.tsv")
    [ -n "$found" ] || die "no factory DFU of the $CC_HW line (of the newest ${CC_BL_MAX_TRIES:-40}) carries bootloader $VERSION"
    cp "$dir/dfu/08000000.bin" "$dir/bootloader-$VERSION.bin"
    ln -sf "bootloader-$VERSION.bin" "$dir/image.bin"
    local vline
    vline=$(sed -n "s/^\($VERSION time=.*\)\$/\1/p" "$txt" | tail -1)
    [ -n "$vline" ] || die "releases/$VERSION.txt has no version line"
    jq -n --arg url "$CC_DOWNLOADS/$found" --arg file "$found" \
        --arg dsha "$(sha256 "$HWW_WORK/cache/coldcard-downloads/$found")" \
        --arg esha "$(sha256 "$dir/image.bin")" --arg vline "$vline" --arg v "$VERSION" \
        --arg short "${vline##*@}" --arg branch "$(sed 's/.* git=\([^@]*\)@.*/\1/' <<<"$vline")" \
        --arg btime "$(sed 's/.* time=\([^ ]*\) .*/\1/' <<<"$vline")" \
        --arg txtsha "$(sha256 "$txt")" --arg lss "$want_lss" --arg pgp "$CC_PGP_FPR" \
        '{url: $url, file: $file, sha256: $dsha, element: "0x08000000", element_sha256: $esha,
          signed_list: "releases/signatures.txt", signed_list_key: $pgp,
          release_record: ("stm32/'"$CC_BL_DIR"'/releases/" + $v + ".txt"),
          release_record_sha256: $txtsha, version_string: $vline, build_time: $btime,
          branch: $branch, source_commit_short: $short, source_commit: null, lss_sha256: $lss}' \
        >"$dir/published.json"
    log "bootloader $VERSION: element 0x08000000 of $found (sha256 in the signed list), identical to releases/$VERSION/bootloader.bin ($(sha256 "$dir/image.bin"))"
}

cc_bl_source() {
    local tag=$CC_BL_TAG_PREFIX$VERSION src rev short
    src=$(cc_src)
    short=$(jq -r .source_commit_short "$RUN/published/published.json")
    rev=$(git_checkout "$CC_REPO" "$tag" "$src")
    [[ $rev == "$short"* ]] || die "tag $tag is at $rev, but the release record says $short"
    # The bootloader reads the STM32 headers of MicroPython's lib/stm32lib and lib/cmsis.
    git -C "$src" submodule update --init --quiet --depth 1 external/micropython 2>/dev/null ||
        git -C "$src" submodule update --init --quiet external/micropython
    git -C "$src/external/micropython" submodule update --init --quiet --depth 1 lib/stm32lib 2>/dev/null ||
        git -C "$src/external/micropython" submodule update --init --quiet lib/stm32lib
    git -C "$src" submodule status --recursive 2>/dev/null | grep -v '^-' >"$RUN/submodules.txt" || true
    jq --arg c "$rev" '.source_commit = $c' "$RUN/published/published.json" >"$RUN/published/published.json.new" &&
        mv "$RUN/published/published.json.new" "$RUN/published/published.json"
    jq -n --arg repo "$CC_REPO" --arg tag "$tag" --arg commit "$rev" \
        --arg tagobj "$(git -C "$src" rev-parse "refs/tags/$tag" 2>/dev/null || true)" \
        --rawfile subs "$RUN/submodules.txt" \
        '{repo: $repo, tag: $tag, commit: $commit, tag_object: $tagobj,
          submodules: ($subs | split("\n") | map(select(length > 0) | ltrimstr(" ")))}' >"$RUN/source.json"
    log "source $tag at $rev (the release record names $short)"
}

# The pinned toolchain, unpacked once under work/tools.
cc_bl_toolchain() {
    local root=$HWW_WORK/tools/$CC_BL_TOOLCHAIN tar=$HWW_WORK/cache/$CC_BL_TOOLCHAIN.tar.bz2
    if [ ! -x "$root/bin/arm-none-eabi-gcc" ]; then
        fetch "$CC_BL_TOOLCHAIN_URL" "$tar" "$CC_BL_TOOLCHAIN_SHA256"
        rm -rf "$root.part"
        mkdir -p "$root.part"
        tar -xjf "$tar" -C "$root.part" --strip-components=1 || die "cannot unpack $tar"
        mv "$root.part" "$root"
    fi
    echo "$root"
}

# The build: the bootloader's Makefile at the tag, with the compiler and archiver calls
# recorded, as its `release` target builds (CFLAGS += -DRELEASE=1 -Werror, then `all`)
# without its bookkeeping (code-committed, the commercial-font check, capture: writing
# releases/ and tagging). The version string's build time, branch and commit are the release
# record's (the Makefile takes them from `date` and git). The committed generated sources
# (assets/*screens.c, made from a commercially licensed font, and ae_config.h) are used as
# committed (make -o). In a user namespace (bubblewrap): the checkout at /build/firmware, the
# toolchain at /opt/arm, no network.
cc_bl_build() {
    if [ -f "$RUN/build/bundle/manifest.tsv" ]; then
        log "build already done"
        return
    fi
    local tc src out=$RUN/build pub=$RUN/published/published.json
    tc=$(cc_bl_toolchain)
    src=$(cc_src)
    rm -rf "$out"
    mkdir -p "$out"
    cat >"$out/release.mk" <<'EOF'
# The bootloader Makefile's `release` flags, without its bookkeeping prerequisites.
hwwrelease: CFLAGS += -DRELEASE=1 -Werror
hwwrelease: all
EOF
    {
        echo "set -e"
        echo "DIR=$CC_BL_DIR"
        echo "BUILD_TIME=$(jq -r .build_time "$pub")"
        echo "BRANCH=$(jq -r .branch "$pub")"
        echo "SHA_VERSION=$(jq -r .source_commit_short "$pub")"
        cat <<'EOF'
mkdir -p /hww/cclog /hww/ccwrap
for t in arm-none-eabi-gcc arm-none-eabi-ar; do ln -sf /hww-lib/ccwrap.sh /hww/ccwrap/$t; done
export PATH=/hww/ccwrap:/opt/arm/bin:/usr/bin:/bin
cd /build/firmware/stm32/$DIR
arm-none-eabi-gcc --version | head -1 >/hww/gcc-version.txt
make -f Makefile -f /hww/release.mk clean >/hww/build.log 2>&1
export HWW_CCLOG=/hww/cclog
make -o assets/screens.c -o assets/q1_screens.c -o ae_config.h -f Makefile -f /hww/release.mk \
    BUILD_TIME="$BUILD_TIME" BRANCH="$BRANCH" SHA_VERSION="$SHA_VERSION" hwwrelease >>/hww/build.log 2>&1
unset HWW_CCLOG
cp bootloader.bin bootloader.elf bootloader.lss bootloader.map /hww/
python3 -I /hww-lib/export_bundle.py --log /hww/cclog --elf bootloader.elf --out /hww/bundle
EOF
    } >"$out/.build.sh"
    log "build: stm32/$CC_BL_DIR, make (release flags) with $CC_BL_TOOLCHAIN (log: $out/build.log)"
    cc_bwrap "$src:/build/firmware" "$tc:/opt/arm:ro" "$HWW_ROOT/lib/container:/hww-lib:ro" "$out:/hww" -- \
        --chdir /build/firmware sh /hww/.build.sh >"$out/bwrap.log" 2>&1 ||
        die "build failed, see $out/build.log and $out/bwrap.log"
    log "built with $(cat "$out/gcc-version.txt"); bundle: $(jq length "$out/bundle/compile_commands.json") units"
}

cc_bl_extract() {
    local ex=$RUN/extract img=$RUN/published/image.bin built=$RUN/build/bootloader.bin same=false
    rm -rf "$ex"
    mkdir -p "$ex"
    cp "$img" "$ex/code.bin"
    cp "$img" "$ex/unsigned.bin"
    cmp -s "$img" "$built" && same=true
    # The version string built in (version.c), as the release record gives it.
    local vline found=false
    vline=$(jq -r .version_string "$RUN/published/published.json")
    grep -qaF "$vline" "$img" && found=true
    jq -n --argjson len "$(stat -L -c %s "$img")" --arg sha "$(sha256 "$img")" --argjson same "$same" \
        --arg built "$(sha256 "$built")" --arg cpu "$CVERIF_CPU" --arg v "$VERSION" --arg vline "$vline" \
        --argjson vfound "$found" --arg gcc "$(cat "$RUN/build/gcc-version.txt")" \
        '{format: "coldcard-bootloader", version: $v, code_addr: 134217728, code_len: $len,
          signed: false, image_sha256: $sha, unsigned_sha256: $sha, code_sha256: $sha,
          version_string: $vline, version_string_in_image: $vfound,
          rebuild_identical: $same, rebuild_sha256: $built, rebuild_compiler: $gcc, cpu: $cpu}' >"$ex/image.json"
    $found || die "the image does not hold the version string \"$vline\""
    if $same; then
        log "published bootloader is byte-identical to the build"
    else
        warn "published bootloader differs from the build ($(cmp -l "$img" "$built" 2>/dev/null | wc -l) bytes)"
    fi
    hwwpy fwimage transplant "$RUN/build/bundle/firmware.elf" "$ex/code.bin" --code-addr 08000000 \
        --outside-ok --out "$ex/firmware.elf"
    [ "$(jq '[.outside[] | select(.code)] | length' "$ex/firmware.elf.json")" = 0 ] ||
        die "a code section is outside the published image"
    [ "$(jq '[.uncovered[] | select(.all_ff | not)] | length' "$ex/firmware.elf.json")" = 0 ] ||
        die "a range of the published image is in no section of the ELF"
    jq --slurpfile t "$ex/firmware.elf.json" '. + {elf: "firmware.elf", transplant: $t[0]}' \
        "$ex/image.json" >"$ex/image.json.new" && mv "$ex/image.json.new" "$ex/image.json"
    log "transplanted: $(jq '[.sections[].bytes_changed] | add' "$ex/firmware.elf.json") bytes differ from the build"
    hwwpy linkmap --run "$RUN" >"$ex/composition.txt" || warn "linkmap failed"
}
