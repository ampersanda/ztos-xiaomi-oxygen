#!/bin/bash
# Run on the phone as root: install.sh install or install.sh undo. Restart the phone after it.
set -euo pipefail
cd "$(dirname "$0")"
kernel=$(uname -r); saved=/var/lib/oxygen-drivers; dtb=/boot/msm8953-xiaomi-oxygen.dtb
updates=/usr/lib/modules/$kernel/updates; ucm=/usr/share/alsa/ucm2
tuning=/usr/share/qcom/msm8953/Xiaomi/oxygen/dsp/adsp
modules="tas2560 fastrpc imx386 s5k5e8 dw9768 qcom-camss leds-qcom-pmi8950-torch venus-core venus-enc venus-dec pmi8994_fg ir-spi"
boot=/boot/extlinux/extlinux.conf; skip=initcall_blacklist=pmi8994_fg_driver_init

case ${1:-} in
install)
  for f in tas2560_aac.bin tas2560_ssi.bin; do
    [ -s "fw/$f" ] || [ -s "$tuning/$f" ] || { echo "fw/$f is missing, see README.md" >&2; exit 1; }
  done
  for m in $modules; do
    [ "$(modinfo -F vermagic "out/$m.ko" | cut -d' ' -f1)" = "$kernel" ] || { echo "$m.ko is for another kernel" >&2; exit 1; }
  done
  grep -aq 'ti,tas2560' out/msm8953-xiaomi-oxygen.dtb
  if [ ! -f $saved/before.dtb ]; then
    mkdir -p $saved
    cp $ucm/Xiaomi/oxygen/HiFi.conf $ucm/conf.d/xiaomi-oxygen/xiaomi-oxygen.conf $saved/
    cp $dtb $saved/before.dtb
  fi
  for m in $modules; do install -Dm644 "out/$m.ko" "$updates/$m.ko"; done
  depmod -a "$kernel"
  id fastrpc > /dev/null 2>&1 || useradd -r -s /usr/bin/nologin fastrpc
  cp -r --remove-destination --no-preserve=ownership out/hexagonrpc/usr/. /usr/; ldconfig
  install -Dm755 touch/oxygen-touch-mode /usr/local/sbin/oxygen-touch-mode
  install -m644 udev/*.rules /etc/udev/rules.d/
  if [ -d fw ]; then install -Dm644 -t $tuning fw/*.bin; fi
  cp ucm/Xiaomi/oxygen/HiFi.conf $ucm/Xiaomi/oxygen/
  cp ucm/conf.d/xiaomi-oxygen/xiaomi-oxygen.conf $ucm/conf.d/xiaomi-oxygen/
  cp out/msm8953-xiaomi-oxygen.dtb $dtb.new; sync; mv $dtb.new $dtb; sync
  # The kernel's own fuel gauge driver must not start, the service loads the one from this pack
  install -m644 ztos-fuel-gauge.service /etc/systemd/system/
  systemctl enable ztos-fuel-gauge.service
  if ! grep -q "$skip" $boot; then
    [ -f $saved/extlinux.conf ] || cp $boot $saved/extlinux.conf
    sed -E "/^[[:space:]]*append /s/\$/ $skip/" $boot > $boot.new
    grep -q "$skip" $boot.new || { echo "no append line in $boot" >&2; exit 1; }
    sync; mv $boot.new $boot; sync
  fi
  echo "installed, restart the phone";;
undo)
  cp $saved/before.dtb $dtb.new; sync; mv $dtb.new $dtb
  cp $saved/HiFi.conf $ucm/Xiaomi/oxygen/; cp $saved/xiaomi-oxygen.conf $ucm/conf.d/xiaomi-oxygen/
  for m in $modules; do rm -f "$updates/$m.ko"; done
  systemctl disable ztos-fuel-gauge.service 2> /dev/null || true
  rm -f /etc/systemd/system/ztos-fuel-gauge.service
  sed "s/ $skip//" $boot > $boot.new; sync; mv $boot.new $boot
  for r in udev/*.rules; do rm -f "/etc/udev/rules.d/$(basename "$r")"; done
  rm -f /usr/local/sbin/oxygen-touch-mode
  depmod -a "$kernel"; sync
  echo "undone, restart the phone";;
*) echo "usage: install.sh install|undo" >&2; exit 2;;
esac
