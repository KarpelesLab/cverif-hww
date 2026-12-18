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
#   CC_HW             the firmware lines whose factory DFUs carry it, as the file names give
#                     them ("mk mk4": the Mk4 line was named mk4 up to 5.4.5; "q1")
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
    local name path found='' tried=0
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
    done < <(awk -F'\t' -v lines="$CC_HW" 'BEGIN {n = split(lines, l, " ")}
        {for (i = 1; i <= n; i++) {s = "-" l[i] "-coldcard-factory.dfu"
            if (substr($2, length($2) - length(s) + 1) == s) {print $2; break}}}' "$dir/signed-list.tsv")
    [ -n "$found" ] || die "no factory DFU of the $CC_HW line(s) (of the newest ${CC_BL_MAX_TRIES:-40}) carries bootloader $VERSION"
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

# ---- main firmware ---------------------------------------------------------------------
# A firmware target's script sets
#   CC_HW         the hardware line: mk (Mk4, Mk5) or q1 (Q); files <ts>-v<ver>-<hw>-coldcard.dfu
#   CC_MKFILE     its parent Makefile in stm32/ (MK-Makefile, Q1-Makefile)
#   CC_BOARD      its MicroPython board (COLDCARD_MK4, COLDCARD_Q1)
#   CC_HW_COMPAT  the header's hw_compat (sigheader.h: MK_4_OK|MK_5_OK = 0x28, MK_Q1_OK = 0x10)
# VERSION is the version as the file name gives it (5.6.3, 1.5.3Q, 6.6.2X). The source tag is
# the file name's prefix up to the version (2026-09-30T2026-v5.6.3): no metadata names a commit.
#
# The image: one DfuSe element at 0x08020000: MicroPython's vectors (firmware0.bin, padded with
# 0xff to 0x3f80), the 128-byte signed header at 0x08023f80, the body (firmware1.bin) from
# 0x08024000, padded with 0xff to a multiple of 4096. cverif verifies the C under MicroPython
# (the VM and runtime, libngu, Coldcard's C modules, the ST HAL); the wallet logic is Python,
# frozen into the image as bytecode (data to cverif).

CC_ALPINE_MINIROOTFS=https://dl-cdn.alpinelinux.org/alpine/v3.16/releases/x86_64/alpine-minirootfs-3.16.0-x86_64.tar.gz
CC_ALPINE_SHA256=49cb0d0702a8bde1f7aa1620f53e97cea514ce53540100812c1119b6128a4134
CC_FW_ADDR=08020000

cc_fw_releases() {
    local dir=$HWW_WORK/cache/coldcard-releases
    RUN=$dir cc_signed_list >/dev/null 2>&1 || RUN=$dir cc_signed_list
    sed -n "s/^[0-9a-f]*\t\(.*\)-v\(.*\)-$CC_HW-coldcard\.dfu\$/\2 \1-v\2/p" "$dir/published/signed-list.tsv"
}

cc_fw_name() {
    awk -F'\t' -v s="-v$VERSION-$CC_HW-coldcard.dfu" \
        'substr($2, length($2) - length(s) + 1) == s && $2 ~ /^20[0-9-]+T[0-9]+-v/ {print $2; exit}' \
        "$RUN/published/signed-list.tsv"
}

cc_fw_fetch() {
    local dir=$RUN/published name path
    cc_signed_list
    name=$(cc_fw_name)
    [ -n "$name" ] || die "no *-v$VERSION-$CC_HW-coldcard.dfu in releases/signatures.txt"
    path=$(cc_download "$name")
    cp "$path" "$dir/$name"
    ln -sf "$name" "$dir/image.bin"
    rm -rf "$dir/dfu"
    hwwpy coldcard dfu "$dir/$name" --out "$dir/dfu" || die "$name: bad DFU file"
    [ "$(jq '.elements | length' "$dir/dfu/dfu.json")" = 1 ] && [ -f "$dir/dfu/$CC_FW_ADDR.bin" ] ||
        die "$name: expected one element at 0x$CC_FW_ADDR"
    jq -n --arg url "$CC_DOWNLOADS/$name" --arg file "$name" --arg sha "$(sha256 "$dir/$name")" \
        --arg tag "${name%-"$CC_HW"-coldcard.dfu}" --arg pgp "$CC_PGP_FPR" \
        '{url: $url, file: $file, sha256: $sha, signed_list: "releases/signatures.txt", signed_list_key: $pgp,
          tag: $tag, source_commit: null,
          note: "no release metadata names a commit; the tag is the file name up to the version"}' \
        >"$dir/published.json"
    log "published image $name sha256 $(sha256 "$dir/$name") (as releases/signatures.txt says)"
}

cc_fw_source() {
    local tag src rev
    tag=$(jq -r .tag "$RUN/published/published.json")
    src=$(cc_src)
    rev=$(git_checkout "$CC_REPO" "$tag" "$src")
    local mk
    mk=$(sed -n 's/^VERSION_STRING *= *//p' "$src/stm32/$CC_MKFILE")
    [ "$mk" = "$VERSION" ] || die "stm32/$CC_MKFILE at $tag gives VERSION_STRING $mk, not $VERSION"
    git -C "$src" ls-tree HEAD external/ | awk '$2 == "commit" {print $3, $4}' >"$RUN/submodules.txt"
    jq -n --arg repo "$CC_REPO" --arg tag "$tag" --arg commit "$rev" \
        --arg tagobj "$(git -C "$src" rev-parse "refs/tags/$tag" 2>/dev/null || true)" \
        --rawfile subs "$RUN/submodules.txt" \
        '{repo: $repo, tag: $tag, commit: $commit, tag_object: $tagobj,
          submodules: ($subs | split("\n") | map(select(length > 0)))}' >"$RUN/source.json"
    log "source $tag at $rev"
}

# The build environment of `make repro` (stm32/shared.mk): `docker build` of
# stm32/dockerfile.build, which starts FROM alpine:3.16.0 and installs packages with apk. Made
# here without a container engine: Alpine's 3.16.0 minirootfs (what the alpine:3.16.0 image
# holds), and the Dockerfile's RUN commands run in it, in a user namespace mapped to root
# (bubblewrap), with the network. Kept under work/cache, one per Dockerfile content. The
# toolchain is whatever the repositories serve: the installed packages are recorded in
# env.json. (gcc-arm-none-eabi is no longer in edge/testing, so apk takes it from v3.16's
# community repository: gcc 11.2.0, newlib 4.2.0, binutils 2.38, a frozen set.)
cc_fw_env() {
    local df root
    df=$(cc_src)/stm32/dockerfile.build
    root=$HWW_WORK/cache/coldcard-build-env/$(sha256 "$df" | cut -c1-16)
    if [ -f "$root/env.json" ]; then
        echo "$root"
        return
    fi
    grep -qx 'FROM alpine:3.16.0' "$df" || die "stm32/dockerfile.build is not FROM alpine:3.16.0; update cc_fw_env"
    local tar=$HWW_WORK/cache/alpine-minirootfs-3.16.0-x86_64.tar.gz
    fetch "$CC_ALPINE_MINIROOTFS" "$tar" "$CC_ALPINE_SHA256" >&2
    rm -rf "$root"
    mkdir -p "$root/rootfs"
    tar -xzf "$tar" -C "$root/rootfs" || die "cannot unpack $tar"
    cp -L /etc/resolv.conf "$root/rootfs/etc/resolv.conf"
    mkdir -p "$root/rootfs/work"   # the Dockerfile's WORKDIR
    # The RUN commands, continuation lines joined, in order.
    python3 -I -c 'import re, sys
text = re.sub(r"\\\n", " ", open(sys.argv[1]).read())
for line in text.splitlines():
    if line.startswith("RUN "):
        print(line[4:].strip())' "$df" >"$root/run.txt"
    local cmd
    while IFS= read -r cmd; do
        log "environment: RUN $cmd" >&2
        bwrap --bind "$root/rootfs" / --dev /dev --proc /proc --tmpfs /tmp --unshare-all --share-net \
            --uid 0 --gid 0 --die-with-parent --clearenv \
            --setenv PATH /usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin --setenv HOME /root \
            --chdir /work /bin/sh -c "$cmd" >>"$root/env.log" 2>&1 ||
            die "environment: RUN $cmd failed, see $root/env.log"
    done <"$root/run.txt"
    # The installed packages, name-version, from apk's database.
    awk '/^P:/ {p = substr($0, 3)} /^V:/ {print p "-" substr($0, 3)}' "$root/rootfs/lib/apk/db/installed" |
        sort >"$root/packages.txt"
    jq -n --arg df "$(sha256 "$df")" --arg url "$CC_ALPINE_MINIROOTFS" --arg sha "$CC_ALPINE_SHA256" \
        --rawfile pk "$root/packages.txt" --rawfile run "$root/run.txt" \
        --arg made "$(date -u +%FT%TZ)" \
        '{dockerfile_sha256: $df, base: $url, base_sha256: $sha, made: $made,
          run: ($run | split("\n") | map(select(length > 0))),
          packages: ($pk | split("\n") | map(select(length > 0)))}' >"$root/env.json"
    echo "$root"
}

# The vendor's reproducible build, `make -f <line>-Makefile repro`, as its recipe runs it: in
# the environment above, the checkout read-only at /work/src, the output at /work/built, as
# the invoking user, `sh src/stm32/repro-build.sh <version> <hw> <Makefile>` from /work. The
# script clones the checkout into /tmp/checkout, fetches the submodules and Python packages
# (network), builds (make setup; make DEBUG_BUILD=0 all), signs with the test key 0 and
# compares with the published DFU (check-repro). The compiler and archiver calls are
# recorded on the way (ccwrap: the same calls, the same outputs) and the bundle is exported
# from the same tree before the namespace ends.
cc_fw_build() {
    if [ -f "$RUN/build/bundle/manifest.tsv" ]; then
        log "build already done"
        return
    fi
    local env src out=$RUN/build
    env=$(cc_fw_env)
    src=$(cc_src)
    log "build environment: $env ($(jq -r '.packages[] | select(startswith("gcc-arm-none-eabi"))' "$env/env.json"))"
    # repro-build.sh uses the published DFU from releases/ when it is there.
    cp "$RUN/published/$(jq -r .file "$RUN/published/published.json")" "$src/releases/"
    rm -rf "$out"
    mkdir -p "$out/built"
    cp "$env/env.json" "$out/env.json"
    {
        echo "set -e"
        echo "VERSION='$VERSION' HW='$CC_HW' MKFILE='$CC_MKFILE' BOARD='$CC_BOARD'"
        cat <<'EOF'
mkdir -p /hww/cclog /hww/ccwrap
# arm-none-eabi-as: MicroPython assembles its .s files (resethandler.s, gchelper_m3.s, the
# AES-CTR module's aes_256_ctr.s) with the assembler itself.
for t in arm-none-eabi-gcc arm-none-eabi-ar arm-none-eabi-as; do ln -sf /hww-lib/ccwrap.sh /hww/ccwrap/$t; done
export PATH=/hww/ccwrap:$PATH HWW_CCLOG=/hww/cclog
cd /work
rc=0
sh src/stm32/repro-build.sh "$VERSION" "$HW" "$MKFILE" >/hww/repro-build.log 2>&1 || rc=$?
echo "$rc" >/hww/repro-build.exit
unset HWW_CCLOG
cd /tmp/checkout/firmware/stm32
arm-none-eabi-gcc --version | head -1 >/hww/gcc-version.txt
cp l-port/build-$BOARD/firmware.elf /hww/firmware.elf
# MicroPython links with arm-none-eabi-ld (not logged) from ports/stm32, writing firmware.map:
# the linked units are read from that map.
P=$(cd l-port && pwd -P)
python3 -I /hww-lib/export_bundle.py --log /hww/cclog --elf "$P/build-$BOARD/firmware.elf" \
    --map "$P/build-$BOARD/firmware.map" --link-dir "$P" --out /hww/bundle
EOF
    } >"$out/.build.sh"
    log "official build: make -f $CC_MKFILE repro, i.e. repro-build.sh $VERSION $CC_HW $CC_MKFILE (log: $out/repro-build.log)"
    bwrap --bind "$env/rootfs" / --dev /dev --proc /proc --tmpfs /tmp --unshare-all --share-net \
        --die-with-parent --clearenv \
        --setenv PATH /usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin --setenv HOME / \
        --ro-bind "$src" /work/src --bind "$out/built" /work/built \
        --ro-bind "$HWW_ROOT/lib/container" /hww-lib --bind "$out" /hww \
        --chdir /work /bin/sh /hww/.build.sh >"$out/bwrap.log" 2>&1 ||
        die "build failed, see $out/repro-build.log and $out/bwrap.log"
    [ -s "$out/built/firmware-signed.bin" ] || die "the build left no firmware-signed.bin, see $out/repro-build.log"
    if grep -q "You have built a bit-for-bit identical copy" "$out/repro-build.log"; then
        log "check-repro: \"You have built a bit-for-bit identical copy\" (header masked)"
    else
        warn "check-repro did not report an identical copy, see $out/repro-build.log"
    fi
    log "built with $(cat "$out/gcc-version.txt"); bundle: $(jq length "$out/bundle/compile_commands.json") units"
}

cc_fw_extract() {
    local ex=$RUN/extract src built=$RUN/build/built/firmware-signed.bin same=false
    src=$(cc_src)
    rm -rf "$ex"
    hwwpy coldcard firmware "$RUN/published/dfu/$CC_FW_ADDR.bin" --out "$ex" --addr "$CC_FW_ADDR" \
        --pubkeys "$src/stm32/keys" --hw-compat "$CC_HW_COMPAT" ||
        die "the published image's header does not check out (magic, length, hw_compat, signature)"
    [ "$(jq -r .version "$ex/image.json")" = "$VERSION" ] || die "the header's version is not $VERSION"
    hwwpy coldcard same "$ex/code.bin" "$built" && same=true
    jq --argjson same "$same" --arg built "$(sha256 "$built")" --arg cpu "$CVERIF_CPU" \
        --arg gcc "$(cat "$RUN/build/gcc-version.txt")" \
        '. + {rebuild_identical: $same, rebuild_compared: "header timestamp, pubkey_num and signature zeroed on both sides",
              rebuild_sha256: $built, rebuild_compiler: $gcc, cpu: $cpu}' \
        "$ex/image.json" >"$ex/image.json.new" && mv "$ex/image.json.new" "$ex/image.json"
    log "header: version $(jq -r .version "$ex/image.json"), $(jq -r .timestamp "$ex/image.json"), key $(jq -r .pubkey_num "$ex/image.json"), hw_compat $(jq -r '.hw_compat_names | join("|")' "$ex/image.json"); signature verifies against stm32/keys"
    if $same; then
        log "published image (timestamp, key number and signature zeroed) is byte-identical to the reproducible build"
    else
        warn "published image differs from the reproducible build ($(cmp -l "$ex/unsigned.bin" "$built" 2>/dev/null | wc -l) bytes)"
    fi
    hwwpy fwimage transplant "$RUN/build/bundle/firmware.elf" "$ex/code.bin" --code-addr "$CC_FW_ADDR" \
        --outside-ok --out "$ex/firmware.elf"
    [ "$(jq '[.outside[] | select(.code)] | length' "$ex/firmware.elf.json")" = 0 ] ||
        die "a code section is outside the published image"
    # Not in any section: erased flash, and the signed header (written by signit, not the
    # linker), checked above.
    local hdr=$((0x$CC_FW_ADDR + 0x3f80))
    [ "$(jq --argjson h "$hdr" '[.uncovered[] | select((.all_ff or (.addr <= $h and $h + 128 <= .addr + .size and
            .size <= 128 + 16384)) | not)] | length' "$ex/firmware.elf.json")" = 0 ] ||
        die "a range of the published image is in no section of the ELF"
    jq --slurpfile t "$ex/firmware.elf.json" '. + {elf: "firmware.elf", transplant: $t[0]}' \
        "$ex/image.json" >"$ex/image.json.new" && mv "$ex/image.json.new" "$ex/image.json"
    log "transplanted: $(jq '[.sections[].bytes_changed] | add' "$ex/firmware.elf.json") bytes differ from the build"
    hwwpy linkmap --run "$RUN" >"$ex/composition.txt" || warn "linkmap failed"
}
