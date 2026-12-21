#!/sbin/sh
# Clear samsung_bootmode_setting.inf (4 bytes) in the PARAM partition of a
# Samsung Galaxy Tab 3 Lite 7.0 (SM-T110), from TWRP.
#
# Usage (from the PC):
#   adb push clear-bootmode-flag.sh /tmp/
#   adb shell sh /tmp/clear-bootmode-flag.sh <data_offset_decimal> <sha256_of_your_PARAM_dump>
#
# Get both values with find-bootmode-flag.ps1 run on a PARAM dump taken just
# before. Nothing is written unless the partition is byte-identical to that
# dump (same SHA-256). Afterwards /tmp/param-after.bin is written so you can
# pull it and compare it with your backup.
#
# Note: BusyBox od in this TWRP has no -A option, hence the whole-partition
# hash check instead of reading the 4 bytes back.

OFF="$1"
EXPECTED="$2"
if [ -z "$OFF" ] || [ -z "$EXPECTED" ]; then
  echo "usage: sh clear-bootmode-flag.sh <data_offset_decimal> <sha256_of_PARAM_dump>"
  exit 1
fi

P=$(readlink -f /dev/block/platform/*/by-name/PARAM 2>/dev/null)
[ -b "$P" ] || P=/dev/block/mmcblk0p8
DEV=$(getprop ro.product.device)
echo "device=$DEV partition=$P offset=$OFF"

case "$DEV" in
  goya|goyawifi) ;;
  *) echo "Not an SM-T110 (goya/goyawifi): nothing written"; exit 1 ;;
esac

H=$(sha256sum "$P" | cut -d' ' -f1)
echo "before: sha256=$H"
if [ "$H" != "$EXPECTED" ]; then
  echo "PARAM differs from the analysed dump: nothing written"
  exit 1
fi

dd if=/dev/zero of="$P" bs=1 seek="$OFF" count=4 conv=notrunc 2>/dev/null && sync && echo "4 bytes zeroed at offset $OFF"
dd if="$P" of=/tmp/param-after.bin 2>/dev/null
echo "after: sha256=$(sha256sum /tmp/param-after.bin | cut -d' ' -f1)"
echo "Next: adb pull /tmp/param-after.bin, then compare it with your backup (compare-dumps.ps1)."
