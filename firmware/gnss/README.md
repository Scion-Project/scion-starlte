<!-- SPDX-License-Identifier: MIT-0 -->
# The Galaxy S9's GNSS baseband code (prebuilt, Broadcom's)

NOTICE. The code of the BCM4775 B0's GNSS baseband ("ESW", `esw3_dev:4775_B0@394878`), which the host writes into the
baseband's RAM through its boot ROM before the measurement engine can run. It belongs to Broadcom and is not licensed by
this repository (LICENSE, item 5).

**Not in this repository.** Only this README and `SHA256SUMS` are tracked. `tools/fetch-firmware.sh` cuts the three
pieces out of Broadcom's `gpsd` (Samsung's Android vendor partition, `vendor/bin/hw/gpsd`, "LHD2 ver. 108.20.545200"):
from your own copy with `--from DIR` (any file named `gpsd` under DIR is tried), else from the pinned public vendor tree
(exynos9810-common, the same `gpsd` the S9, S9+ and Note 9 carry). Each piece is checked against `SHA256SUMS`; nothing
else of `gpsd` is kept.

| File | Baseband address | Size | In gpsd |
|---|---|---|---|
| `gnss-esw-0-5fdf0.bin` | 0x5fdf0 | 528 | `a4775_B0_ImageSegments[0]`, file offset 0x1abff0 |
| `gnss-esw-1-78000.bin` | 0x78000 | 25844 | `a4775_B0_ImageSegments[1]`, file offset 0x1ac200 |
| `gnss-esw-2-5fff0.bin` | 0x5fff0 | 12 | the word gpsd writes last (the retain/jump variant), file offset 0x1abfe4 |

The names give the load order and the address: `gnss-esw-<N>-<ADDR>.bin`. The sums are the S9+'s (scion-star2lte), whose
`gpsd` is this one: the chip is the same BCM4775 B0 with the same ROM. The kernel repository's `docs/gnss.md` says how the
pieces were found and how they are loaded (PASSTHROUGH, the boot ROM's checked blocks); `docs/ios27/LOCATION.md` says
where location on iOS 27 stands.
