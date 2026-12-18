# DESC: BitBox02 (and Nova), SAMD51 Cortex-M4F, Bitcoin-only firmware (C platform and libraries; coin logic in Rust)
# shellcheck shell=bash
BB_EDITION=btconly
BB_MAKE_EDITION=btc-only
BB_FW=firmware-btc

# shellcheck source=common.sh
. "$HWW_ROOT/targets/bitbox/common.sh"
