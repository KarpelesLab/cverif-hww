# Results

`bin/hww stale` lists the results verified with a cverif other than the pinned one (0.2.5).

One directory per target and published version. Mismatches are listed as cverif reports them; each result's `findings.json` holds their triage (docs/findings.md).

| target | version | reproducible | header hashes | proved functions | code bytes proved | mismatches | untriaged | cverif | date |
|---|---|---|---|---|---|---|---|---|---|
| [coldcard/mk](coldcard/mk/5.6.3/) | 5.6.3 | yes | n/a | 2516 / 2856 | 84.0% | 3 | 0 | **0.2.4** (pin 0.2.5: rerun) | 2026-12-21 |
| [coldcard/q1](coldcard/q1/1.5.3Q/) | 1.5.3Q | yes | n/a | 2521 / 2872 | 85.1% | 2 | 0 | **0.2.4** (pin 0.2.5: rerun) | 2026-12-21 |
| [cypherock/x1-btc](cypherock/x1-btc/0.6.3345/) | 0.6.3345 | yes | n/a | 744 / 1301 | 37.8% | 18 | 0 | **0.2.4** (pin 0.2.5: rerun) | 2026-12-21 |
| [cypherock/x1](cypherock/x1/0.6.3345/) | 0.6.3345 | yes | n/a | 947 / 1684 | 38.2% | 44 | 0 | **0.2.4** (pin 0.2.5: rerun) | 2026-12-21 |
| [keepkey/keepkey-btconly](keepkey/keepkey-btconly/7.14.3/) | 7.14.3 | yes | n/a | 748 / 976 | 73.5% | 8 | 0 | **0.2.4** (pin 0.2.5: rerun) | 2026-12-21 |
| [keepkey/keepkey](keepkey/keepkey/7.14.2/) | 7.14.2 | yes | n/a | 951 / 1237 | 82.2% | 10 | 0 | **0.2.4** (pin 0.2.5: rerun) | 2026-12-21 |
| [keycard/shell-btc](keycard/shell-btc/1.5.3/) | 1.5.3 | yes | n/a | 845 / 1040 | 61.5% | 8 | 0 | **0.2.4** (pin 0.2.5: rerun) | 2026-12-21 |
| [keycard/shell](keycard/shell/1.5.3/) | 1.5.3 | yes | n/a | 934 / 1153 | 61.4% | 9 | 0 | **0.2.4** (pin 0.2.5: rerun) | 2026-12-21 |
| [onekey/classic1s](onekey/classic1s/3.21.0/) | 3.21.0 | yes | yes | 1870 / 2405 | 85.8% | 1 | 0 | **0.1.10** (pin 0.2.5: rerun) | 2026-12-09 |
| [onekey/pro-bootloader](onekey/pro-bootloader/2.8.4/) | 2.8.4 | yes | yes | 888 / 1059 | 77.9% | 1 | 0 | **0.1.10** (pin 0.2.5: rerun) | 2026-12-09 |
| [onekey/pro](onekey/pro/4.21.0/) | 4.21.0 | yes | yes | 4684 / 5451 | 73.2% | 18 | 0 | **0.1.10** (pin 0.2.5: rerun) | 2026-12-09 |
| [trezor/t1b1](trezor/t1b1/1.14.3/) | 1.14.3 | yes | yes | 985 / 1288 | 71.5% | 1 | 0 | **0.2.4** (pin 0.2.5: rerun) | 2026-12-21 |
| [trezor/t2b1](trezor/t2b1/2.13.1/) | 2.13.1 | yes | yes | 2032 / 2396 | 49.7% | 3 | 0 | **0.2.4** (pin 0.2.5: rerun) | 2026-12-20 |
| [trezor/t2b1boot](trezor/t2b1boot/2.1.18/) | 2.1.18 | yes | yes | 506 / 581 | 54.6% | 0 | 0 | **0.1.10** (pin 0.2.5: rerun) | 2026-12-09 |
| [trezor/t2t1](trezor/t2t1/2.13.1/) | 2.13.1 | yes | yes | 2164 / 2467 | 45.7% | 1 | 0 | 0.2.5 | 2026-12-21 |
| [trezor/t2t1boot](trezor/t2t1boot/2.1.16/) | 2.1.16 | yes | yes | 545 / 621 | 49.3% | 0 | 0 | **0.1.10** (pin 0.2.5: rerun) | 2026-12-09 |
| [trezor/t3b1](trezor/t3b1/2.13.1/) | 2.13.1 | yes | yes | 2018 / 2463 | 72.8% | 2 | 0 | **0.2.4** (pin 0.2.5: rerun) | 2026-12-20 |
| [trezor/t3b1boot](trezor/t3b1boot/2.1.18/) | 2.1.18 | yes | yes | 557 / 640 | 54.6% | 0 | 0 | **0.1.10** (pin 0.2.5: rerun) | 2026-12-09 |
| [trezor/t3t1](trezor/t3t1/2.13.1/) | 2.13.1 | yes | yes | 2251 / 2727 | 66.8% | 2 | 0 | **0.2.4** (pin 0.2.5: rerun) | 2026-12-20 |
| [trezor/t3t1boot](trezor/t3t1boot/2.1.16/) | 2.1.16 | yes | yes | 606 / 689 | 50.2% | 0 | 0 | **0.1.10** (pin 0.2.5: rerun) | 2026-12-08 |
| [trezor/t3w1](trezor/t3w1/2.13.1/) | 2.13.1 | yes | yes | 3104 / 3679 | 50.0% | 3 | 0 | **0.2.4** (pin 0.2.5: rerun) | 2026-12-20 |
| [trezor/t3w1boot](trezor/t3w1boot/2.1.16/) | 2.1.16 | yes | n/a | 933 / 1055 | 49.5% | 1 | 0 | **0.1.10** (pin 0.2.5: rerun) | 2026-12-09 |
