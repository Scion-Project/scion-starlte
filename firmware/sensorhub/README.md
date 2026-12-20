<!-- SPDX-License-Identifier: MIT-0 -->
# The Galaxy S9's sensor-hub firmware (prebuilt, Broadcom's)

NOTICE. The RAM image of the sensor hub inside the S9's Broadcom BCM4775 B0 GNSS chip, which the chip's ROM takes over
SPI at every power-up and then runs: Samsung's sensor-hub application ("bcm_sensorhub_a1"). It belongs to its owners and is not
licensed by this repository (LICENSE, item 5); its terms are still to verify.

**In this repository** (again since 20 Dec 2026; they were fetched from the community vendor trees from 7 Nov to 20 Dec 2026). The files are tracked beside `SHA256SUMS`, so a clone builds without the network and without any other organisation's repository. `tools/fetch-firmware.sh --check` verifies them against the sums, and the script can still make any of them again from your own copy (`--from DIR`) or from the pinned public vendor trees it names.

`tools/fetch-firmware.sh` makes this file from Samsung's kernel header (Source, below: pinned at that kernel commit, or a copy
of `bbd_patch_file_star.h` given with `--from DIR`, or the finished file there): the hex of the blob, turned back into its bytes.

Source: Samsung's GPL kernel for the S9 (Scion-Project/android_kernel_samsung_exynos9810 at e5906667068e),
`drivers/sensorhub/brcm/bbdpl/q_os/bbd_patch_file_star.h`, which the kernel builds in for CONFIG_SENSORS_SSP_STAR and
serves to Android's daemon lhd as `/dev/bbd_patch` (bbd.c). That file is text: header lines and the image as hex in
`<Blob=...>`. Here it is the hex turned back into its bytes, nothing else; its header said:

| key | value |
|---|---|
| FormatVersion | 0x00010003 |
| Crc | 18 (lhd's own check of the text; the chip does not see it) |
| BlobLength | 413864 |
| AsicVersion | 0x004775B0 (the BCM4775 B0) |
| Name, Type | bcm_sensorhub_a1, Application |
| PatchAddress | 0x00800161 (where the chip is told to start it: a Thumb entry, the image's reset vector) |

The image is records `[type u8][length u16 LE][body]`: here 452 writes (type 0xF1, `[u32 address][data]`), 410700 bytes
of a Cortex-M image contiguous from 0x00800000 to 0x0086444c. `drivers/input/hakios.ssp.c` sends each as RPC 0x05 and
then starts it (SENSORS.md); `tools/bcm_shub_test.c` of the kernel reads it through.

`userland/build.sh` with `DEVICE=starlte` puts it into `fw/` of the root image, where the driver finds it at `shub=4`.

| file | sha256 |
|---|---|
| `bcm_sensorhub_a1.bin` | `b1a3e138ab808f2be247ad195d71d6aef2f2d3ecc7bd3e13e141b1443da408d0` |
