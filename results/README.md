# Results

`bin/hww stale` lists the results verified with a cverif other than the pinned one (0.1.4).

One directory per target and published version. Mismatches are listed as cverif reports them; each result's `findings.json` holds their triage (docs/findings.md).

| target | version | reproducible | header hashes | proved functions | code bytes proved | mismatches | untriaged | cverif | date |
|---|---|---|---|---|---|---|---|---|---|
| [onekey/pro-bootloader](onekey/pro-bootloader/2.8.4/) | 2.8.4 | yes | yes | 700 / 982 | 67.5% | 36 | 36 | 0.1.4 | 2026-12-05 |
| [trezor/t1b1](trezor/t1b1/1.14.3/) | 1.14.3 | yes | yes | 753 / 1264 | 59.5% | 207 | 0 | 0.1.4 | 2026-12-05 |
| [trezor/t2b1boot](trezor/t2b1boot/2.1.18/) | 2.1.18 | yes | yes | 455 / 577 | 40.3% | 35 | 35 | 0.1.4 | 2026-12-05 |
| [trezor/t2t1boot](trezor/t2t1boot/2.1.16/) | 2.1.16 | yes | yes | 445 / 578 | 33.4% | 42 | 42 | 0.1.4 | 2026-12-05 |
| [trezor/t3b1boot](trezor/t3b1boot/2.1.18/) | 2.1.18 | yes | yes | 507 / 636 | 45.8% | 37 | 37 | 0.1.4 | 2026-12-05 |
| [trezor/t3t1](trezor/t3t1/2.13.1/) | 2.13.1 | yes | yes | 15 / 183 | 4.5% | 124 | 0 | **0.1.1** (pin 0.1.4: rerun) | 2026-12-05 |
| [trezor/t3t1boot](trezor/t3t1boot/2.1.16/) | 2.1.16 | yes | yes | 491 / 638 | 37.9% | 39 | 0 | 0.1.4 | 2026-12-05 |
| [trezor/t3w1boot](trezor/t3w1boot/2.1.16/) | 2.1.16 | yes | n/a | 762 / 983 | 38.8% | 59 | 59 | 0.1.4 | 2026-12-05 |
