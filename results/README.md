# Results

`bin/hww stale` lists the results verified with a cverif other than the pinned one (0.1.10).

One directory per target and published version. Mismatches are listed as cverif reports them; each result's `findings.json` holds their triage (docs/findings.md).

| target | version | reproducible | header hashes | proved functions | code bytes proved | mismatches | untriaged | cverif | date |
|---|---|---|---|---|---|---|---|---|---|
| [keepkey/keepkey-btconly](keepkey/keepkey-btconly/7.14.3/) | 7.14.3 | yes | n/a | 727 / 941 | 72.8% | 6 | 0 | **0.1.8** (pin 0.1.10: rerun) | 2026-12-08 |
| [keepkey/keepkey](keepkey/keepkey/7.14.2/) | 7.14.2 | yes | n/a | 932 / 1190 | 78.0% | 3 | 0 | **0.1.8** (pin 0.1.10: rerun) | 2026-12-08 |
| [onekey/classic1s](onekey/classic1s/3.21.0/) | 3.21.0 | yes | yes | 1963 / 2471 | 84.8% | 5 | 0 | **0.1.8** (pin 0.1.10: rerun) | 2026-12-08 |
| [onekey/pro-bootloader](onekey/pro-bootloader/2.8.4/) | 2.8.4 | yes | yes | 851 / 1054 | 75.7% | 3 | 0 | **0.1.8** (pin 0.1.10: rerun) | 2026-12-08 |
| [onekey/pro](onekey/pro/4.21.0/) | 4.21.0 | yes | yes | 4549 / 5418 | 71.6% | 25 | 0 | **0.1.8** (pin 0.1.10: rerun) | 2026-12-08 |
| [trezor/t1b1](trezor/t1b1/1.14.3/) | 1.14.3 | yes | yes | 975 / 1270 | 71.0% | 7 | 0 | **0.1.8** (pin 0.1.10: rerun) | 2026-12-08 |
| [trezor/t2b1](trezor/t2b1/2.13.1/) | 2.13.1 | yes | yes | 1912 / 2361 | 46.7% | 9 | 0 | **0.1.8** (pin 0.1.10: rerun) | 2026-12-08 |
| [trezor/t2b1boot](trezor/t2b1boot/2.1.18/) | 2.1.18 | yes | yes | 501 / 581 | 55.6% | 0 | 0 | **0.1.8** (pin 0.1.10: rerun) | 2026-12-08 |
| [trezor/t2t1](trezor/t2t1/2.13.1/) | 2.13.1 | yes | yes | 2003 / 2434 | 43.0% | 6 | 0 | **0.1.8** (pin 0.1.10: rerun) | 2026-12-08 |
| [trezor/t2t1boot](trezor/t2t1boot/2.1.16/) | 2.1.16 | yes | yes | 519 / 608 | 45.1% | 0 | 0 | **0.1.8** (pin 0.1.10: rerun) | 2026-12-08 |
| [trezor/t3b1](trezor/t3b1/2.13.1/) | 2.13.1 | yes | yes | 1957 / 2424 | 71.4% | 8 | 0 | **0.1.8** (pin 0.1.10: rerun) | 2026-12-08 |
| [trezor/t3b1boot](trezor/t3b1boot/2.1.18/) | 2.1.18 | yes | yes | 553 / 640 | 56.4% | 0 | 0 | **0.1.8** (pin 0.1.10: rerun) | 2026-12-08 |
| [trezor/t3t1](trezor/t3t1/2.13.1/) | 2.13.1 | yes | yes | 2178 / 2676 | 65.6% | 8 | 0 | **0.1.8** (pin 0.1.10: rerun) | 2026-12-08 |
| [trezor/t3t1boot](trezor/t3t1boot/2.1.16/) | 2.1.16 | yes | yes | 606 / 689 | 50.2% | 0 | 0 | 0.1.10 | 2026-12-08 |
| [trezor/t3w1](trezor/t3w1/2.13.1/) | 2.13.1 | yes | yes | 2932 / 3587 | 49.0% | 13 | 0 | **0.1.8** (pin 0.1.10: rerun) | 2026-12-08 |
| [trezor/t3w1boot](trezor/t3w1boot/2.1.16/) | 2.1.16 | yes | n/a | 876 / 1024 | 44.6% | 1 | 0 | **0.1.8** (pin 0.1.10: rerun) | 2026-12-08 |
