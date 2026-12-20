#!/usr/bin/env bash
# Installs the original BOOX firmware on a BOOX Go 10.3 (Go103) and erases the tablet.
#
#   1. Turn on USB debugging, connect the tablet, and charge it above 50%.
#   2. adb reboot fastboot      (opens the "fastbootd" screen)
#   3. ./flash-all.sh
#
# Needs fastboot from Android Platform Tools. With several devices connected, set ANDROID_SERIAL.
set -euo pipefail
cd "$(dirname "$0")"

die() { echo "error: $*" >&2; exit 1; }
getvar() { fastboot getvar "$1" 2>&1 | tr -d '\r' | sed -n "s/^$1: *//p" | head -1; }

command -v fastboot >/dev/null || die "fastboot not found; install Android Platform Tools"
[[ -f images/system.img ]] || die "images/ is missing; run this from the unpacked release download"

echo "Checking the images..."
if command -v sha256sum >/dev/null; then sha256sum -c SHA256SUMS; else shasum -a 256 -c SHA256SUMS; fi ||
  die "an image is damaged; download the release again"

[[ -n "$(fastboot devices)" ]] || die "no tablet in fastboot mode; run: adb reboot fastboot"
[[ "$(getvar is-userspace)" == yes ]] || die "the tablet is in the bootloader; run: fastboot reboot fastboot"
product="$(getvar product)"
[[ "$product" == Go103 ]] || die "this firmware is only for the Go103, but the device is '$product'"
[[ "$(getvar unlocked)" == yes ]] || die "the bootloader is locked"
snapshot="$(getvar snapshot-update-status)"
[[ -z "$snapshot" || "$snapshot" == none ]] || die "a system update is pending ($snapshot); start the tablet normally, let it finish, then retry"
slot="$(getvar current-slot)"
case "$slot" in a) other=b ;; b) other=a ;; *) die "cannot read the active slot" ;; esac

echo
echo "This ERASES ALL DATA on the tablet and installs the original BOOX firmware."
read -r -p "Type 'erase' to continue: " answer
[[ "$answer" == erase ]] || die "cancelled; nothing was changed"
trap 'echo "Flashing stopped early. Do not reboot: keep the tablet connected, fix the problem, and run this again." >&2' ERR

# The system partitions only have room for one slot.
for name in system system_ext product vendor; do
  for partition in "${name}_$other" "${name}_$other-cow" "${name}_$slot-cow"; do
    if [[ "$(getvar "is-logical:$partition")" == yes ]]; then fastboot delete-logical-partition "$partition"; fi
  done
done

# vbmeta and recovery go last, so an interrupted run can be repeated.
for name in system system_ext product vendor dtbo boot vbmeta_system vbmeta recovery; do
  fastboot flash "${name}_$slot" "images/$name.img"
done

fastboot erase userdata
fastboot erase metadata
trap - ERR
fastboot reboot
echo "Done. The first start takes several minutes."
