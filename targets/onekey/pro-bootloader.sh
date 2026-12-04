# DESC: OneKey Pro bootloader, STM32H747 Cortex-M7 (C only)
# shellcheck shell=bash
#
# Released separately from the firmware: GitHub release bootloader-v<version> of
# OneKeyHQ/firmware-pro, asset pro.bootloader.<version>-Stable-<MMDD>-<commit>.signed.bin.
# Built by the same CI workflow (build-pro.yml: make build_boardloader build_bootloader),
# so everything but the image layout is shared with the firmware target (pro.sh).

ONEKEY_PRO_TAG_PREFIX=bootloader-v
ONEKEY_PRO_ASSET_RE='^pro\.bootloader\.%s-Stable-[0-9]{4}-([0-9a-f]{7,})\.signed\.bin$'
ONEKEY_PRO_MAKE_TARGETS="build_boardloader build_bootloader"
ONEKEY_PRO_VERIFIED_TARGET=build_bootloader
ONEKEY_PRO_ELF=core/build/bootloader/bootloader.elf
ONEKEY_PRO_BIN=core/build/bootloader/bootloader.bin
# embed/bootloader/memory.ld: header at 0x08020000, 256 KiB, one piece (header, .flash,
# .data, .padding filled with 0xDEADBEEF).
ONEKEY_PRO_HEADER_ADDR=08020000
ONEKEY_PRO_P1_LEN=40000
ONEKEY_PRO_P2_ADDR=
ONEKEY_PRO_IMAGE_SECTIONS=".header .flash .data .padding"  # SConscript.bootloader objcopy -j

# shellcheck source=pro.sh
. "$HWW_ROOT/targets/onekey/pro.sh"
