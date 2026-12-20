<!-- SPDX-License-Identifier: MIT-0 -->
# The Galaxy S9's GNSS baseband code (prebuilt, Broadcom's)

NOTICE. The code of the BCM4775 B0's GNSS baseband ("ESW", `esw3_dev:4775_B0@394878`), which the host writes into the
baseband's RAM through its boot ROM before the measurement engine can run. It belongs to Broadcom and is not licensed by
this repository (LICENSE, item 5).

**In this repository** (again since 20 Dec 2026; they were fetched from the community vendor trees from 7 Nov to 20 Dec 2026). The files are tracked beside `SHA256SUMS`, so a clone builds without the network and without any other organisation's repository. `tools/fetch-firmware.sh --check` verifies them against the sums, and the script can still make any of them again from your own copy (`--from DIR`) or from the pinned public vendor trees it names.

| File | Baseband address | Size | In gpsd |
|---|---|---|---|
| `gnss-esw-0-5fdf0.bin` | 0x5fdf0 | 528 | `a4775_B0_ImageSegments[0]`, file offset 0x1abff0 |
| `gnss-esw-1-78000.bin` | 0x78000 | 25844 | `a4775_B0_ImageSegments[1]`, file offset 0x1ac200 |
| `gnss-esw-2-5fff0.bin` | 0x5fff0 | 12 | the word gpsd writes last (the retain/jump variant), file offset 0x1abfe4 |

The names give the load order and the address: `gnss-esw-<N>-<ADDR>.bin`. The sums are the S9+'s (scion-star2lte), whose
`gpsd` is this one: the chip is the same BCM4775 B0 with the same ROM. The kernel repository's `docs/gnss.md` says how the
pieces were found and how they are loaded (PASSTHROUGH, the boot ROM's checked blocks); `docs/ios27/LOCATION.md` says
where location on iOS 27 stands.
