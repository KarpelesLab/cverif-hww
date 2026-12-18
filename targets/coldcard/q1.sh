# DESC: Coldcard Q, STM32L4S5 Cortex-M4F, main firmware (C under MicroPython)
# shellcheck shell=bash
CC_HW=q1
CC_MKFILE=Q1-Makefile
CC_BOARD=COLDCARD_Q1
CC_HW_COMPAT=0x10

# shellcheck source=common.sh
. "$HWW_ROOT/targets/coldcard/common.sh"

t_releases() { cc_fw_releases; }
t_fetch() { cc_fw_fetch; }
t_source() { cc_fw_source; }
t_build() { cc_fw_build; }
t_extract() { cc_fw_extract; }
