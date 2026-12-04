# DESC: Trezor Safe 7 bootloader, STM32U5 Cortex-M33 (C, with Rust UI)
# shellcheck shell=bash
TREZOR_MODEL=T3W1
TREZOR_TAG=core
CVERIF_CPU=cortex-m33
# trezorlib _modeldata/T3W1.py hash_params (the bootloader header has the firmware
# header's layout and hashing)
TREZOR_HASH=sha256
TREZOR_CHUNK=262144
TREZOR_BUILD_OPTS=(--targets bootloader)

# shellcheck source=common.sh
. "$HWW_ROOT/targets/trezor/common.sh"

trezor_tag() { trezor_boot_tag; }
t_releases() { trezor_boot_releases; }
t_fetch() { trezor_boot_fetch; }
t_source() { trezor_boot_source; }
t_instrumented_build() { trezor_boot_instrumented_build; }
t_extract() { trezor_boot_extract; }
