#!/bin/bash
# SPDX-License-Identifier: MIT-0
# fetch-firmware-test.sh : host test of tools/fetch-firmware.sh's GNSS part (the ESW pieces cut out of gpsd), offline.
# A scratch tree gets a copy of the script and a firmware/gnss/SHA256SUMS made for a synthetic "gpsd" (random bytes at
# the real file's size), so nothing of Broadcom's is needed. Checks: the three pieces come out of --from DIR with the
# right bytes; a gpsd whose bytes differ, or that is too short, is not taken and the script fails; --check sees a piece
# changed in place; a second run keeps right files. Then the same faults put into a copy of the script, one at a time,
# each of which the test must catch (FETCH_UNDER_TEST=path runs the checks against another copy).
#   tools/fetch-firmware-test.sh [GPSD]   GPSD: also cut the real pieces from this gpsd and check them against the
#                                         committed firmware/gnss/SHA256SUMS
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
SCRIPT=${FETCH_UNDER_TEST:-$HERE/fetch-firmware.sh}
W=$(mktemp -d "${TMPDIR:-/tmp}/fwtest.XXXXXX") || exit 1
trap 'rm -rf "$W"' EXIT
if command -v sha256sum >/dev/null 2>&1; then sha() { sha256sum "$1" | cut -d' ' -f1; }; else sha() { shasum -a 256 "$1" | cut -d' ' -f1; }; fi
fails=0
check() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; fails=$((fails + 1)); fi; }

# the synthetic gpsd, and the pieces it must give (offset size name)
PIECES="$((0x1abff0)) 528 gnss-esw-0-5fdf0.bin
$((0x1ac200)) 25844 gnss-esw-1-78000.bin
$((0x1abfe4)) 12 gnss-esw-2-5fff0.bin"
python3 -I -c 'import os,sys; open(sys.argv[1],"wb").write(os.urandom(8246208))' "$W/gpsd.fake"
mkdir -p "$W/want"
while read -r off size name; do
	python3 -I -c 'import sys; d=open(sys.argv[1],"rb").read(); o,n=int(sys.argv[2]),int(sys.argv[3]); open(sys.argv[4],"wb").write(d[o:o+n])' \
		"$W/gpsd.fake" "$off" "$size" "$W/want/$name"
done <<< "$PIECES"

tree() { # a scratch device tree: tools/fetch-firmware.sh + firmware/gnss/SHA256SUMS for the fake pieces
	rm -rf "$W/t"; mkdir -p "$W/t/tools" "$W/t/firmware/gnss" "$W/from/vendor/bin/hw"
	cp "$SCRIPT" "$W/t/tools/fetch-firmware.sh"
	for f in "$W"/want/*; do echo "$(sha "$f")  $(basename "$f")"; done > "$W/t/firmware/gnss/SHA256SUMS"
}
run() { bash "$W/t/tools/fetch-firmware.sh" "$@" > "$W/out" 2>&1; }

tree; cp "$W/gpsd.fake" "$W/from/vendor/bin/hw/gpsd"
run --from "$W/from" --offline; rc=$?
check "cut from --from DIR's gpsd: exit 0" "[ $rc = 0 ]"
for f in "$W"/want/*; do
	n=$(basename "$f")
	check "piece $n has the bytes at its offset" "cmp -s '$f' '$W/t/firmware/gnss/$n'"
done
check "the source is named (cut from gpsd)" "grep -q 'cut from gpsd' '$W/out'"
run --check; check "--check: all in place" "[ $? = 0 ]"
run --from "$W/from" --offline; check "a second run keeps them (0 fetched)" "grep -q '3 already right, 0 fetched' '$W/out'"
printf 'X' | dd of="$W/t/firmware/gnss/gnss-esw-1-78000.bin" bs=1 seek=100 conv=notrunc 2>/dev/null
run --check; check "--check: a piece changed in place is caught" "[ $? = 1 ] && grep -q 'gnss-esw-1-78000.bin (wrong sum)' '$W/out'"

tree; python3 -I -c 'import sys; d=bytearray(open(sys.argv[1],"rb").read()); d[0x1ac200+7]^=1; open(sys.argv[2],"wb").write(d)' \
	"$W/gpsd.fake" "$W/from/vendor/bin/hw/gpsd"
run --from "$W/from" --offline; rc=$?
check "another gpsd (one byte differs): refused, exit 1" "[ $rc = 1 ] && [ ! -f '$W/t/firmware/gnss/gnss-esw-1-78000.bin' ]"
check "  ... the pieces it does match are still taken" "cmp -s '$W/want/gnss-esw-0-5fdf0.bin' '$W/t/firmware/gnss/gnss-esw-0-5fdf0.bin'"

tree; head -c $((0x1ac200 + 1000)) "$W/gpsd.fake" > "$W/from/vendor/bin/hw/gpsd"
run --from "$W/from" --offline; rc=$?
check "a gpsd too short for segment 1: exit 1, nothing half-written" "[ $rc = 1 ] && [ ! -e '$W/t/firmware/gnss/gnss-esw-1-78000.bin' ] && [ -z \"\$(ls '$W/t/firmware/gnss' | grep part)\" ]"

tree; rm -f "$W/from/vendor/bin/hw/gpsd"; cp "$W/gpsd.fake" "$W/from/vendor/bin/hw/gpsd.orig"
run --from "$W/from" --offline; check "only a file named gpsd is cut" "[ $? = 1 ]"

if [ $# -ge 1 ]; then   # the real one: the committed sums
	mkdir -p "$W/real/x"; cp "$1" "$W/real/x/gpsd"
	rm -rf "$W/t"; mkdir -p "$W/t/tools" "$W/t/firmware/gnss"; cp "$SCRIPT" "$W/t/tools/"
	cp "$HERE/../firmware/gnss/SHA256SUMS" "$W/t/firmware/gnss/"
	run --from "$W/real" --offline; check "the real gpsd gives the three committed sums" "[ $? = 0 ]"
fi

if [ -z "${FETCH_UNDER_TEST:-}" ]; then   # each fault must be caught
	i=0
	for fault in 's/0x1ac200)) 25844/0x1ac201)) 25844/' 's/0x1abff0)) 528/0x1abff0)) 527/' 's/0x1abfe4)) 12/0x1abfe0)) 12/' \
	             's/-name gpsd /-name "gpsd*" /' 's/if esw_piece "$name" >\/dev\/null; then$/if false; then/' \
	             's/\[ "$(sha "$TMP\/cand")" = "$want" \]; then$/true; then/'; do
		i=$((i + 1)); sed "$fault" "$SCRIPT" > "$W/mut.sh"
		if cmp -s "$W/mut.sh" "$SCRIPT"; then echo "FAIL fault $i did not apply: $fault"; fails=$((fails + 1)); continue; fi
		if FETCH_UNDER_TEST="$W/mut.sh" bash "$0" > "$W/mut.out" 2>&1; then
			echo "FAIL fault $i NOT caught: $fault"; fails=$((fails + 1))
		else
			echo "ok   fault $i caught ($(grep -c '^FAIL' "$W/mut.out") check(s) failed): $fault"
		fi
	done
fi
[ $fails = 0 ] && echo "fetch-firmware-test: all passed" || echo "fetch-firmware-test: $fails FAILED"
[ $fails = 0 ]
