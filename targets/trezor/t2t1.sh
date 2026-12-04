# DESC: Trezor Model T, STM32F427 Cortex-M4F, core firmware (C parts: kernel and coreapp)
# shellcheck shell=bash
TREZOR_MODEL=T2T1
TREZOR_TAG=core
CVERIF_CPU=cortex-m4
# docs/common/reproducible-build.md; trezorlib _modeldata/T2T1.py hash_params
TREZOR_VHDR_LEN=4608
TREZOR_HASH=blake2s
TREZOR_CHUNK=131072
TREZOR_PARTS=(kernel firmware)
TREZOR_BUILD_OPTS=(--targets firmware)

# shellcheck source=common.sh
. "$HWW_ROOT/targets/trezor/common.sh"

t_instrumented_build() { trezor_core_instrumented_build; }
t_extract() { trezor_core_extract; }
