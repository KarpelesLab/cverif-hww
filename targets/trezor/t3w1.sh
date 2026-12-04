# DESC: Trezor Safe 7, STM32U5 Cortex-M33, core firmware (C parts: kernel and coreapp)
# shellcheck shell=bash
TREZOR_MODEL=T3W1
TREZOR_TAG=core
CVERIF_CPU=cortex-m33
# docs/common/reproducible-build.md; trezorlib _modeldata/T3W1.py hash_params
TREZOR_VHDR_LEN=1024
TREZOR_HASH=sha256
TREZOR_CHUNK=262144
TREZOR_PARTS=(secmon kernel firmware)
# The firmware only, as for T3T1: the bootloader and the secure monitor (secmon) in the
# image are the signed binaries committed in core/embed/models/T3W1/. The instrumented
# build then builds the secmon from the same tree (make build_secmon), which is compared
# with the embedded one and verified as a third part, linked at the secure alias
# (FIRMWARE_START_S) of the firmware area.
TREZOR_BUILD_OPTS=(--targets firmware)

# shellcheck source=common.sh
. "$HWW_ROOT/targets/trezor/common.sh"

t_instrumented_build() { trezor_core_instrumented_build; }
t_extract() { trezor_core_extract; }
