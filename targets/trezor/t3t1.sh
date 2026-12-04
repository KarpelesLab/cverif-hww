# DESC: Trezor Safe 5, STM32U585 Cortex-M33, core firmware (C parts: kernel and coreapp)
# shellcheck shell=bash
TREZOR_MODEL=T3T1
TREZOR_TAG=core
CVERIF_CPU=cortex-m33
# docs/common/reproducible-build.md; trezorlib _modeldata/T3T1.py hash_params
TREZOR_VHDR_LEN=1024
TREZOR_HASH=sha256
TREZOR_CHUNK=131072
TREZOR_PARTS=(kernel firmware)
# build-docker.sh's default targets include secmon, which T3T1 does not have (its build
# fails): build the firmware only, as the release does (the bootloader in the image is the
# signed binary committed in core/embed/models/T3T1/bootloaders/).
TREZOR_BUILD_OPTS=(--targets firmware)

# shellcheck source=common.sh
. "$HWW_ROOT/targets/trezor/common.sh"

t_instrumented_build() { trezor_core_instrumented_build; }
t_extract() { trezor_core_extract; }
