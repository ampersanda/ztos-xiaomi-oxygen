#!/bin/bash
# Fetches the sources at the commits this port was tested with and adds the Mi Max 2 entry.
set -euo pipefail
cd "$(dirname "$0")"
get() { # dir url commit
  [ -d "src/$1" ] || git clone -q --no-checkout "$2" "src/$1"
  git -C "src/$1" checkout -q "$3" && echo "$1 $3"
}
mkdir -p src
get ztOS https://github.com/Noxyntious/ztOS.git 6db0e0a85a691caca8a848737f4beee39f0050fd
get ztconflo https://github.com/Noxyntious/ztconflo.git e3a0caa5e92accb02b6d01a3212c7aad1a917612
get ztos-devices https://github.com/Noxyntious/ztos-devices.git e6a5957f00bf0d419c471ba6690f9de916c8081a
get pmaports https://gitlab.nura.eco/nura/pmaports.git bdab04d07fdc574fcf3a05d93cc65474fb1a8ecd
get pmbootstrap https://gitlab.nura.eco/nura/pmbootstrap.git 1766d7e3661764f159cc9d9dc01f9ea8747582e0
git -C src/ztconflo apply --reverse --check "$PWD/patches/ztconflo.patch" 2>/dev/null ||
  git -C src/ztconflo apply "$PWD/patches/ztconflo.patch"
git -C src/ztOS apply --reverse --check "$PWD/patches/ztos.patch" 2>/dev/null ||
  git -C src/ztOS apply "$PWD/patches/ztos.patch"
d=src/ztos-devices/devices
rm -rf "$d/xiaomi-oxygen"
cp -R "$d/xiaomi-daisy" "$d/xiaomi-oxygen"
rm -rf "$d/xiaomi-oxygen/README.md" "$d/xiaomi-oxygen/overlay/usr/share/alsa/ucm2/Xiaomi/daisy" \
  "$d/xiaomi-oxygen/overlay/usr/share/alsa/ucm2/conf.d/xiaomi-daisy"
patch -s -d "$d/xiaomi-oxygen" -p1 < patches/device.patch
cp -R overlay/. "$d/xiaomi-oxygen/overlay/"
echo "ready"
