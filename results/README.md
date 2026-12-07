# Results

`bin/hww stale` lists the results verified with a cverif other than the pinned one (0.1.8).

One directory per target and published version. Mismatches are listed as cverif reports them; each result's `findings.json` holds their triage (docs/findings.md).

| target | version | reproducible | header hashes | proved functions | code bytes proved | mismatches | untriaged | cverif | date |
|---|---|---|---|---|---|---|---|---|---|
| [keepkey/keepkey-btconly](keepkey/keepkey-btconly/7.14.3/) | 7.14.3 | yes | n/a | 713 / 941 | 69.9% | 22 | 0 | **0.1.5** (pin 0.1.8: rerun) | 2026-12-06 |
| [keepkey/keepkey](keepkey/keepkey/7.14.2/) | 7.14.2 | yes | n/a | 901 / 1191 | 74.4% | 44 | 0 | **0.1.5** (pin 0.1.8: rerun) | 2026-12-06 |
| [onekey/classic1s](onekey/classic1s/3.21.0/) | 3.21.0 | yes | yes | 1814 / 2462 | 81.4% | 39 | 0 | **0.1.5** (pin 0.1.8: rerun) | 2026-12-06 |
| [onekey/pro-bootloader](onekey/pro-bootloader/2.8.4/) | 2.8.4 | yes | yes | 714 / 982 | 70.3% | 29 | 0 | **0.1.5** (pin 0.1.8: rerun) | 2026-12-06 |
| [onekey/pro](onekey/pro/4.21.0/) | 4.21.0 | yes | yes | 4187 / 5276 | 66.4% | 67 | 0 | **0.1.5** (pin 0.1.8: rerun) | 2026-12-06 |
| [trezor/t1b1](trezor/t1b1/1.14.3/) | 1.14.3 | yes | yes | 946 / 1266 | 65.4% | 16 | 0 | **0.1.5** (pin 0.1.8: rerun) | 2026-12-06 |
| [trezor/t2b1](trezor/t2b1/2.13.1/) | 2.13.1 | yes | yes | 1829 / 2298 | 41.7% | 25 | 0 | **0.1.5** (pin 0.1.8: rerun) | 2026-12-06 |
| [trezor/t2b1boot](trezor/t2b1boot/2.1.18/) | 2.1.18 | yes | yes | 484 / 577 | 52.9% | 11 | 0 | **0.1.5** (pin 0.1.8: rerun) | 2026-12-06 |
| [trezor/t2t1](trezor/t2t1/2.13.1/) | 2.13.1 | yes | yes | 1926 / 2399 | 39.0% | 28 | 0 | **0.1.5** (pin 0.1.8: rerun) | 2026-12-06 |
| [trezor/t2t1boot](trezor/t2t1boot/2.1.16/) | 2.1.16 | yes | yes | 468 / 578 | 40.5% | 18 | 0 | **0.1.5** (pin 0.1.8: rerun) | 2026-12-06 |
| [trezor/t3b1](trezor/t3b1/2.13.1/) | 2.13.1 | yes | yes | 1869 / 2361 | 33.2% | 27 | 0 | **0.1.5** (pin 0.1.8: rerun) | 2026-12-06 |
| [trezor/t3b1boot](trezor/t3b1boot/2.1.18/) | 2.1.18 | yes | yes | 536 / 636 | 53.8% | 11 | 0 | **0.1.5** (pin 0.1.8: rerun) | 2026-12-06 |
| [trezor/t3t1](trezor/t3t1/2.13.1/) | 2.13.1 | yes | yes | 2088 / 2612 | 31.4% | 29 | 0 | **0.1.5** (pin 0.1.8: rerun) | 2026-12-06 |
| [trezor/t3t1boot](trezor/t3t1boot/2.1.16/) | 2.1.16 | yes | yes | 567 / 665 | 45.0% | 1 | 0 | 0.1.8 | 2026-12-08 |
| [trezor/t3w1](trezor/t3w1/2.13.1/) | 2.13.1 | yes | yes | 2792 / 3517 | 25.8% | 67 | 0 | **0.1.5** (pin 0.1.8: rerun) | 2026-12-06 |
| [trezor/t3w1boot](trezor/t3w1boot/2.1.16/) | 2.1.16 | yes | n/a | 790 / 983 | 41.7% | 35 | 0 | **0.1.5** (pin 0.1.8: rerun) | 2026-12-06 |
