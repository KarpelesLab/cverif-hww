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

# Constant-time specs (ct/*.ct): trezor-crypto and secp256k1-zkp are linked; trezor-storage
# isn't (the PIN and seed live in the secure element); onekey-legacy marks the SE channel.
CT_SPECS=${CT_SPECS:-"trezor-crypto secp256k1-zkp onekey-legacy"}
# 270 units in one run: with cverif 0.2.5 the 3-hour deadline leaves constant-time checks unsettled.
VERIFY_TIMEOUT_FACTOR=2

# shellcheck source=common.sh
. "$HWW_ROOT/targets/onekey/common.sh"
