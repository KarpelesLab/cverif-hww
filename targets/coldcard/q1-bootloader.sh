# DESC: Coldcard Q bootloader, STM32L4S5 Cortex-M4F (C only)
# shellcheck shell=bash
CC_BL_DIR=q1-bootloader
CC_BL_TAG_PREFIX=q-bootloader-
CC_HW=q1

# shellcheck source=common.sh
. "$HWW_ROOT/targets/coldcard/common.sh"

t_releases() { cc_bl_releases; }
t_fetch() { cc_bl_fetch; }
t_source() { cc_bl_source; }
t_build() { cc_bl_build; }
t_extract() { cc_bl_extract; }
