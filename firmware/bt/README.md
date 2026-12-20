<!-- SPDX-License-Identifier: MIT-0 -->
# The Galaxy S9's Bluetooth patch (prebuilt, Broadcom's)

NOTICE. Broadcom's RAM patches for the Bluetooth half of the Galaxy S9's BCM4361 module, one per module maker, as
Samsung ships them. They belong to their owners and are not licensed by this repository (LICENSE, item 5); their terms
are still to verify.

**In this repository** (again since 20 Dec 2026; they were fetched from the community vendor trees from 7 Nov to 20 Dec 2026). The files are tracked beside `SHA256SUMS`, so a clone builds without the network and without any other organisation's repository. `tools/fetch-firmware.sh --check` verifies them against the sums, and the script can still make any of them again from your own copy (`--from DIR`) or from the pinned public vendor trees it names.

Source: the LineageOS 24 vendor image for starlte, `/vendor/firmware/` (the same files, by SHA-1, as
`proprietary-files.txt` of LineageOS's `device_samsung_exynos9810-common` lists, and as the user's own phone's VENDOR
partition has).

`userland/build.sh` (`DEVICE=starlte`, the default for a kernel configured for the S9) puts them into `fw/` of the 16.5
image, where `drivers/bluetooth/hakios.bcm4361_bt.c` finds them at `bt=6`; only without them there does it read the same
file from the phone's own VENDOR partition at run time (`ufs=2`). The iOS 27 root build puts both on the root,
`/private/var/hakios/bt/` (step `92-audio-bt`, by default); that kernel reads nothing of VENDOR. Which of the two is the phone's: `bt_module=`, else what Wi-Fi read from the
chip's OTP in the same run (BLUETOOTH.md).

| file | what it is | sha256 |
|---|---|---|
| `bcm4361B2_murata.hcd` | Murata's module: "BCM4361B2 Crown 1QW ANT1 [Version: 0110.0230]" | `5cb874624c8697e16e21b097ffbdf0c8e34ef3a57a5b220d617622e9b4c7eb96` |
| `bcm4361B2_semco.hcd` | SEMCO's module: "BCM4361B2 Crown E32A ANT1 [Version: 0110.0232]" | `11f8161603ad77228b3f6f7c85427d09bc0f0c19518687181e8717590bf426ea` |
