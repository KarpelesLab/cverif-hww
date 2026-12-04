# DESC: KeepKey, STM32F205 Cortex-M3, Bitcoin-only firmware (C only; from v7.14.3)
# shellcheck shell=bash
KK_ASSET=firmware.keepkey.bitcoin-only.bin
# The command the release notes give: release.sh's, with this option.
KK_CMAKE_OPTS=(-DKK_BITCOIN_ONLY=ON)

# shellcheck source=common.sh
. "$HWW_ROOT/targets/keepkey/common.sh"
