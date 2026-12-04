# cverif issues found on real firmware

Limits of cverif met while verifying vendor firmware. Each one costs coverage (a skipped
file, an unproved function) or produces a false `MISMATCH`. They are reported to cverif;
this list says which results they affect and whether this repository works around them.

| # | Issue | Seen in | Effect | Workaround here |
|---|---|---|---|---|
| 1 | An empty declaration inside a struct (`;;`, e.g. a macro that ends in `;` used as `M(x);`) is a parse error: `type expected, found ';'`. GCC accepts it (a pedantic warning). | Trezor One `legacy/firmware/config.h:57` (`STORAGE_BYTES(private_key, 32);`) | 11 firmware files skipped (`fsm.c`, `config.c`, `signing.c`, `u2f.c`, ...), their code counted as unverified | none (would mean editing vendor source) |
| 2 | The C standard (`__STDC_VERSION__`) is taken from the image's records, once per image, while units are built with different `-std` (libopencm3 `-std=c99`, the rest `-std=gnu11`). With c99 chosen, `max_align_t` is undeclared (GCC's `stddef.h` defines it for C11 only). | Trezor One `vendor/trezor-crypto/zkp_context.c` | file skipped | `verify.py` passes each group's `-std` as `-D__STDC_VERSION__=...` (cverif lets `-D` override the records) |
| 3 | `binary omits the source's 4-byte read of the volatile object` where the binary keeps a pointer loaded from memory (`usbd_dev->driver`) across a store to a volatile MMIO register whose address is computed from memory. The disassembly does every register access the source does on every path; the compiler's reuse of the pointer is allowed by strict aliasing (a `uint32_t` store can't modify a pointer-typed field). Likely a false alarm. | Trezor One, libopencm3 `dwc_ep_stall_set`, `dwc_poll` (`lib/usb/usb_dwc_common.c`) | 2 false `MISMATCH` | none; triaged in the result's `findings.md` |
| 4 | A raw image (no ELF) gives cverif no records: no core, no compiler, and `__STDC_HOSTED__` defaults to 0, so GCC's `stdint.h` takes its freestanding branch, unlike the build. | all targets | wrong reading of the toolchain headers | the published bytes are transplanted into the rebuilt ELF (`fwimage.py transplant`) so cverif reads the build's records; toolchain include directories are copied whole into the bundle |
| 5 | One set of `-I`/`-D` per run: no per-file flags (no compile_commands.json input). | all targets | needs one run per flag group, with the cost of re-reading the image each time and cross-group calls seen as calls to code without source | `verify.py` groups units by flags and merges the results |
