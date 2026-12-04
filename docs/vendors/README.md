# Vendor documents

One document per vendor: devices and MCUs, which images are published and where, the
image format and what to strip before comparing with a local build, the vendor's build and
whether it reproduces, how much of the firmware is C (what cverif can verify), and a plan
for a target in this repository.

| document | devices | feasibility, in one line |
|---|---|---|
| [trezor.md](trezor.md) | Model One, Model T, Safe 3/5/7 | **High** for the Model One (C only, reproduces) and the core bootloaders (published, tagged); **medium** for core firmware: reproduces, commit and fingerprint in releases.json, but about a third C (the rest Rust and MicroPython bytecode), and cverif does not yet read CMSIS headers or model the stack protector. |
| [onekey-legacy.md](onekey-legacy.md) | OneKey devices on the Trezor One (legacy) code base | see the document |
| [onekey-core.md](onekey-core.md) | OneKey devices on the Trezor core code base | see the document |
| [keepkey.md](keepkey.md) | KeepKey | **Target written** (`keepkey/keepkey`, `keepkey/keepkey-btconly`): C only, Cortex-M3, Trezor One-derived; 7.14.2 and 7.14.3 reproduce, signatures checked, libopencm3 (prebuilt in the image) rebuilt into the bundle. Verify to run. |
| [bitbox.md](bitbox.md) | BitBox02, BitBox02 Nova | **Medium-high.** Clean format (588-byte prefix), signed reproducibility assertions; but most logic is Rust, so cverif covers the C platform, drivers, secure-chip code and secp256k1-zkp. |
| [coldcard.md](coldcard.md) | Mk4, Mk5, Q | **Medium.** Bootloader (C only, published with its listing) is a good small target; the main firmware reproduces but its wallet logic is MicroPython bytecode, so only the VM and C libraries are in scope. |
| [keystone.md](keystone.md) | Keystone 3 Pro | **Low.** Application extractable (QuickLZ-compressed update file, checked against the vendor's hash), but closed bootloader inside the release, mostly Rust, loosely pinned and heavy build. |

Suggested order among these four: KeepKey, BitBox02, Coldcard bootloader, Coldcard main
firmware, Keystone.
