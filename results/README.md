# Results

`bin/hww stale` lists the results verified with a cverif other than the pinned one (0.2.10).

One directory per target and published version. Mismatches are listed as cverif reports them; each result's `findings.json` holds their triage (docs/findings.md).

| target | version | reproducible | header hashes | proved functions | code bytes proved | mismatches | untriaged | cverif | date |
|---|---|---|---|---|---|---|---|---|---|
| [bitbox/bitbox02-btconly](bitbox/bitbox02-btconly/9.30.0/) | 9.30.0 | yes | n/a | 718 / 1001 | 21.6% | 23 | 0 | 0.2.10 | 2027-01-01 |
| [bitbox/bitbox02-multi](bitbox/bitbox02-multi/9.30.0/) | 9.30.0 | yes | n/a | 766 / 1094 | 17.7% | 23 | 0 | 0.2.10 | 2026-12-31 |
| [coldcard/mk](coldcard/mk/5.6.3/) | 5.6.3 | yes | n/a | 2625 / 2838 | 86.7% | 0 | 0 | 0.2.10 | 2026-12-31 |
| [coldcard/mk4-bootloader](coldcard/mk4-bootloader/3.3.0/) | 3.3.0 | yes | n/a | 421 / 469 | 88.5% | 1 | 0 | 0.2.10 | 2026-12-31 |
| [coldcard/q1-bootloader](coldcard/q1-bootloader/1.1.0/) | 1.1.0 | yes | n/a | 428 / 470 | 93.1% | 1 | 0 | 0.2.10 | 2026-12-31 |
| [coldcard/q1](coldcard/q1/1.5.3Q/) | 1.5.3Q | yes | n/a | 2639 / 2854 | 87.4% | 0 | 0 | 0.2.10 | 2026-12-31 |
| [cypherock/x1-btc](cypherock/x1-btc/0.6.3345/) | 0.6.3345 | yes | n/a | 744 / 1301 | 37.8% | 18 | 0 | **0.2.4** (pin 0.2.5: rerun) | 2026-12-21 |
| [cypherock/x1](cypherock/x1/0.6.3345/) | 0.6.3345 | yes | n/a | 947 / 1684 | 38.2% | 44 | 0 | **0.2.4** (pin 0.2.5: rerun) | 2026-12-21 |
| [keepkey/keepkey-btconly](keepkey/keepkey-btconly/7.14.3/) | 7.14.3 | yes | n/a | 749 / 975 | 75.5% | 1 | 0 | 0.2.10 | 2026-12-31 |
| [keepkey/keepkey](keepkey/keepkey/7.14.2/) | 7.14.2 | yes | n/a | 931 / 1235 | 84.0% | 3 | 0 | 0.2.10 | 2026-12-31 |
| [keycard/shell-bootloader](keycard/shell-bootloader/1.5.3/) | 1.5.3 | yes | n/a | 72 / 82 | 56.0% | 0 | 0 | 0.2.10 | 2026-12-31 |
| [keycard/shell-btc](keycard/shell-btc/1.5.3/) | 1.5.3 | yes | n/a | 834 / 1035 | 68.0% | 5 | 0 | 0.2.10 | 2026-12-31 |
| [keycard/shell](keycard/shell/1.5.3/) | 1.5.3 | yes | n/a | 924 / 1144 | 68.3% | 6 | 0 | 0.2.10 | 2026-12-31 |
| [onekey/classic1s](onekey/classic1s/3.21.0/) | 3.21.0 | yes | yes | 2014 / 2482 | 90.1% | 3 | 0 | 0.2.10 | 2026-12-31 |
| [onekey/pro-bootloader](onekey/pro-bootloader/2.8.4/) | 2.8.4 | yes | yes | 934 / 1066 | 84.5% | 1 | 0 | 0.2.10 | 2026-12-31 |
| [onekey/pro](onekey/pro/4.21.0/) | 4.21.0 | yes | yes | 4684 / 5451 | 73.2% | 18 | 0 | **0.1.10** (pin 0.2.5: rerun) | 2026-12-09 |
| [trezor/t1b1](trezor/t1b1/1.14.3/) | 1.14.3 | yes | yes | 985 / 1285 | 73.3% | 2 | 0 | 0.2.10 | 2026-12-31 |
| [trezor/t2b1](trezor/t2b1/2.13.1/) | 2.13.1 | yes | yes | 2037 / 2391 | 51.5% | 2 | 0 | 0.2.10 | 2026-12-31 |
| [trezor/t2b1boot](trezor/t2b1boot/2.1.18/) | 2.1.18 | yes | yes | 554 / 587 | 59.8% | 0 | 0 | 0.2.10 | 2026-12-31 |
| [trezor/t2t1](trezor/t2t1/2.13.1/) | 2.13.1 | yes | yes | 2143 / 2464 | 47.9% | 2 | 0 | 0.2.10 | 2026-12-31 |
| [trezor/t2t1boot](trezor/t2t1boot/2.1.16/) | 2.1.16 | yes | yes | 588 / 629 | 52.6% | 0 | 0 | 0.2.10 | 2026-12-31 |
| [trezor/t3b1](trezor/t3b1/2.13.1/) | 2.13.1 | yes | yes | 2015 / 2457 | 73.9% | 2 | 0 | 0.2.10 | 2026-12-31 |
| [trezor/t3b1boot](trezor/t3b1boot/2.1.18/) | 2.1.18 | yes | yes | 610 / 646 | 62.0% | 0 | 0 | 0.2.10 | 2026-12-31 |
| [trezor/t3t1](trezor/t3t1/2.13.1/) | 2.13.1 | yes | yes | 2248 / 2718 | 68.1% | 2 | 0 | 0.2.10 | 2026-12-31 |
| [trezor/t3t1boot](trezor/t3t1boot/2.1.16/) | 2.1.16 | yes | yes | 654 / 696 | 55.6% | 0 | 0 | 0.2.10 | 2026-12-31 |
| [trezor/t3w1](trezor/t3w1/2.13.1/) | 2.13.1 | yes | yes | 2972 / 3679 | 50.8% | 3 | 0 | 0.2.10 | 2026-12-31 |
| [trezor/t3w1boot](trezor/t3w1boot/2.1.16/) | 2.1.16 | yes | n/a | 994 / 1065 | 55.6% | 0 | 0 | 0.2.10 | 2026-12-31 |
