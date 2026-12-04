# DESC: Trezor Safe 3 rev. A, STM32F427 Cortex-M4F, core firmware (C parts: kernel and coreapp)
# shellcheck shell=bash
TREZOR_MODEL=T2B1
TREZOR_TAG=core
CVERIF_CPU=cortex-m4
# docs/common/reproducible-build.md; trezorlib _modeldata/T2B1.py hash_params
TREZOR_VHDR_LEN=512
TREZOR_HASH=blake2s
TREZOR_CHUNK=131072
TREZOR_PARTS=(kernel firmware)
TREZOR_BUILD_OPTS=(--targets firmware)

# shellcheck source=common.sh
. "$HWW_ROOT/targets/trezor/common.sh"

t_instrumented_build() { trezor_core_instrumented_build; }
t_extract() { trezor_core_extract; }
