# Results

`bin/hww stale` lists the results verified with a cverif other than the pinned one (0.1.4).

One directory per target and published version. Mismatches are listed as cverif reports them; each result's `findings.json` holds their triage (docs/findings.md).

| target | version | reproducible | header hashes | proved functions | code bytes proved | mismatches | untriaged | cverif | date |
|---|---|---|---|---|---|---|---|---|---|
| [onekey/pro-bootloader](onekey/pro-bootloader/2.8.4/) | 2.8.4 | yes | yes | 169 / 266 | 32.6% | 28 | 0 | **0.1.1** (pin 0.1.4: rerun) | 2026-12-04 |
| [trezor/t1b1](trezor/t1b1/1.14.3/) | 1.14.3 | yes | yes | 679 / 1260 | 56.7% | 119 | 11 | **0.1.3** (pin 0.1.4: rerun) | 2026-12-05 |
| [trezor/t3t1](trezor/t3t1/2.13.1/) | 2.13.1 | yes | yes | 15 / 183 | 4.5% | 124 | 0 | **0.1.1** (pin 0.1.4: rerun) | 2026-12-05 |
| [trezor/t3t1boot](trezor/t3t1boot/2.1.16/) | 2.1.16 | yes | yes | 491 / 638 | 37.9% | 39 | 0 | 0.1.4 | 2026-12-05 |
