#!/bin/bash
# ERASES the phone. Writes lk2nd to boot and ztOS to userdata. Usage: ./flash.sh SERIAL
set -euo pipefail
cd "$(dirname "$0")/out"
s=${1:?usage: flash.sh SERIAL (see fastboot devices)}
grep -q '"codename": "xiaomi-oxygen"' build.json
[ -s lk2nd.img ] && [ -s rootfs.img ]
p=$(fastboot -s "$s" getvar product 2>&1 | head -1)
[ "$p" = "product: oxygen" ] || { echo "not a Mi Max 2 in Xiaomi's fastboot: $p" >&2; exit 1; }
read -rp "This erases everything on $s. Type erase to go on: " a
[ "$a" = erase ]
fastboot -s "$s" -S 256M flash userdata rootfs.img
fastboot -s "$s" flash boot lk2nd.img
fastboot -s "$s" reboot
