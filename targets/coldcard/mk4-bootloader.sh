# DESC: Coldcard Mk4/Mk5 bootloader, STM32L4S5 Cortex-M4F (C only)
# shellcheck shell=bash
CC_BL_DIR=mk4-bootloader
CC_BL_TAG_PREFIX=mk4-bootloader-
CC_HW="mk mk4"

# shellcheck source=common.sh
. "$HWW_ROOT/targets/coldcard/common.sh"

t_releases() { cc_bl_releases; }
t_fetch() { cc_bl_fetch; }
t_source() { cc_bl_source; }
t_build() { cc_bl_build; }
t_extract() { cc_bl_extract; }
