# Shared shell helpers for cverif-hww. Sourced by bin/hww and by every target script.
# shellcheck shell=bash

HWW_ROOT=${HWW_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}
HWW_WORK=${HWW_WORK:-$HWW_ROOT/work}
HWW_RESULTS=${HWW_RESULTS:-$HWW_ROOT/results}
HWW_JOBS=${HWW_JOBS:-$(nproc 2>/dev/null || echo 4)}
DOCKER=${DOCKER:-docker}
export HWW_ROOT HWW_WORK HWW_RESULTS HWW_JOBS DOCKER

log() { printf '\033[1;34m[hww]\033[0m %s\n' "$*" >&2; }
warn() { printf '\033[1;33m[hww] warning:\033[0m %s\n' "$*" >&2; }
die() { printf '\033[1;31m[hww] error:\033[0m %s\n' "$*" >&2; exit 1; }
need() { for c in "$@"; do command -v "$c" >/dev/null 2>&1 || die "missing required tool: $c"; done; }

# Python helpers run isolated (-I) so nothing in a downloaded tree is ever imported.
hwwpy() { local mod=$1; shift; python3 -I "$HWW_ROOT/lib/hww/$mod.py" "$@"; }

sha256() { sha256sum "$1" | cut -d' ' -f1; }

# fetch URL DEST [SHA256]: download once into DEST (atomically); verify the hash when given.
fetch() {
    local url=$1 dest=$2 want=${3:-}
    if [ ! -s "$dest" ]; then
        mkdir -p "$(dirname "$dest")"
        log "download $url"
        curl -fL --retry 3 --no-progress-meter -o "$dest.part" "$url" || die "download failed: $url"
        mv "$dest.part" "$dest"
    fi
    if [ -n "$want" ]; then
        local got
        got=$(sha256 "$dest")
        [ "$got" = "$want" ] || die "sha256 mismatch for $dest: got $got, expected $want"
    fi
}

# git_checkout URL REF DIR [COMMIT]: shallow clone of REF (a tag or branch) into DIR, with
# submodules. When COMMIT is given, the checkout must resolve to exactly that commit.
git_checkout() {
    local url=$1 ref=$2 dir=$3 want=${4:-}
    if [ ! -d "$dir/.git" ]; then
        mkdir -p "$(dirname "$dir")"
        log "clone $url @ $ref"
        git -c advice.detachedHead=false clone --quiet --depth 1 --branch "$ref" "$url" "$dir"
    fi
    local got
    got=$(git -C "$dir" rev-parse HEAD)
    if [ -n "$want" ] && [ "$got" != "$want" ]; then
        die "$dir is at $got, expected $want for $ref"
    fi
    echo "$got"
}

# Path of the pinned cverif binary, built on first use (static, so that it also runs
# inside vendor build containers).
cverif_bin() {
    # shellcheck disable=SC1091
    . "$HWW_ROOT/tools/cverif.pin"
    local short=${CVERIF_REV:0:12}
    local out=$HWW_WORK/tools/cverif-$short
    if [ -n "${CVERIF:-}" ]; then
        echo "$CVERIF"
        return
    fi
    if [ ! -x "$out/cverif" ]; then
        need git cargo
        local src=$HWW_WORK/tools/cverif-src
        if [ ! -d "$src/.git" ]; then
            git clone --quiet "$CVERIF_REPO" "$src" >&2
        fi
        git -C "$src" fetch --quiet origin >&2 || true
        git -C "$src" -c advice.detachedHead=false checkout --quiet "$CVERIF_REV" >&2
        log "building cverif $short"
        local triple=x86_64-unknown-linux-musl
        (cd "$src" && CARGO_TARGET_DIR="$HWW_WORK/tools/cargo-target" \
            cargo build --release --quiet --target "$triple") >&2 || die "cverif build failed"
        mkdir -p "$out"
        cp "$HWW_WORK/tools/cargo-target/$triple/release/cverif" "$out/cverif"
    fi
    echo "$out/cverif"
}

# Directory holding everything of one run: work/runs/<target>/<version>.
run_dir() { echo "$HWW_WORK/runs/$1/$2"; }
results_dir() { echo "$HWW_RESULTS/$1/$2"; }
