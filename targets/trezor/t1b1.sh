# DESC: Trezor One (Model One), STM32F205 Cortex-M3, legacy firmware (C only)
# shellcheck shell=bash
TREZOR_MODEL=T1B1
TREZOR_TAG=legacy
# Flash layout (legacy/memory.h): the v2 header sits at FLASH_FWHEADER_START, code follows.
T1_HEADER_ADDR=08010000
CVERIF_CPU=cortex-m3

# shellcheck source=common.sh
. "$HWW_ROOT/targets/trezor/common.sh"

# Rebuild in the vendor's environment exactly as build-docker.sh does (script/cibuild),
# with every compiler and archiver call recorded, then export the source bundle.
t_instrumented_build() {
    if [ -f "$RUN/build/bundle/manifest.tsv" ]; then
        log "instrumented build already done"
        return
    fi
    rm -rf "$RUN/build"
    mkdir -p "$RUN/build"
    cat >"$RUN/build/.script" <<'EOF'
set -e -o pipefail
cd /reproducible-build/trezor-firmware/legacy
git clean -dfx -e .venv
rm -rf /hww/cclog /hww/ccwrap /hww/bundle
mkdir -p /hww/cclog /hww/ccwrap
for t in arm-none-eabi-gcc arm-none-eabi-ar; do ln -s /hww-lib/ccwrap.sh /hww/ccwrap/$t; done
export HWW_CCLOG=/hww/cclog PATH=/hww/ccwrap:$PATH
uv run script/cibuild >/hww/build.log 2>&1
cp firmware/trezor.bin /hww/firmware.bin
unset HWW_CCLOG
uv run python -I /hww-lib/export_bundle.py --log /hww/cclog --elf firmware/trezor.elf --out /hww/bundle
chown -R "$HOST_UID:$HOST_GID" /hww
EOF
    trezor_in_snapshot "$RUN/build/.script"
    cmp -s "$RUN/build/firmware.bin" "$RUN/src/trezor-firmware/build/legacy-T1B1/firmware/firmware.bin" ||
        die "the instrumented rebuild differs from the official build"
    log "instrumented rebuild is identical to the official build"
}

t_extract() {
    local ex=$RUN/extract
    hwwpy fwimage trezor-legacy "$RUN/published/image.bin" --out "$ex" --header-addr "$T1_HEADER_ADDR"
    local official=$RUN/src/trezor-firmware/build/legacy-T1B1/firmware/firmware.bin
    local same=false
    cmp -s "$ex/unsigned.bin" "$official" && same=true
    jq --argjson same "$same" --arg built "$(sha256 "$official")" \
        --arg cpu "$CVERIF_CPU" \
        '. + {rebuild_identical: $same, rebuild_sha256: $built, cpu: $cpu}' \
        "$ex/image.json" >"$ex/image.json.new" && mv "$ex/image.json.new" "$ex/image.json"
    if $same; then
        log "published image (signatures zeroed) is byte-identical to the reproducible build"
    else
        warn "published image differs from the reproducible build"
    fi
    trezor_transplant "$ex/unsigned.bin" "$T1_HEADER_ADDR"
}
