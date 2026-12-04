# DESC: OneKey Classic 1S, GD32F470 Cortex-M4, fork of Trezor's legacy firmware (C only)
# shellcheck shell=bash
ONEKEY_GH=OneKeyHQ/firmware-classic1s
ONEKEY_ASSET='^classic1s\.([0-9.]+)-Stable-([0-9a-f]{7,})\.signed\.bin$'
ONEKEY_TAG=v%s
ONEKEY_APP_KEY=classic1s
# Docker image tag of build-docker.sh (its CONTAINER_NAME), apart from other Trezor-derived builds.
ONEKEY_CONTAINER=onekey-classic1s-env.nix
# legacy/memory.h: the firmware header is at FLASH_FWHEADER_START, code follows it.
ONEKEY_HEADER_ADDR=08010000
ONEKEY_CPU=cortex-m4   # legacy/Makefile.include: -mcpu=cortex-m4 -msoft-float

# shellcheck source=common.sh
. "$HWW_ROOT/targets/onekey/common.sh"
