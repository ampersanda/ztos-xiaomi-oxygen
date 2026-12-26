#!/bin/bash
# Run on the phone as root. Builds the drivers and the device tree into out/. Needs about 4 GB of free space.
set -euo pipefail
cd "$(dirname "$0")"; here=$PWD; work=/var/tmp/oxygen-build
kernel=7213855948c70fd165356526f1de1c3b6bf4d554 # msm8953-mainline v7.1.3-r0
hexagon=435ed1cd68e20f8a9fe4871233ed1f8ce7ccf9e8
vince=https://raw.githubusercontent.com/kotXio/postmarketos-xiaomi-vince/8632bfaa7f0dfdb35e720bb736beda19aafdfb46/patches/kernel/0014-pmi8950-dual-color-torch.patch

[ "$(uname -r)" = 7.1.3-msm8953 ] || { echo "these drivers are for kernel 7.1.3-msm8953" >&2; exit 1; }
pacman -S --noconfirm --needed --asdeps clang lld llvm make bison flex perl python bc openssl pahole patch gcc meson ninja pkgconf cpio dtc
mkdir -p "$work/obj" out; cd "$work"

if [ ! -f linux/.ready ]; then
  rm -rf linux; mkdir linux
  # GitHub sometimes answers 429 to a download this large so it waits a minute between tries
  [ -f linux.tar.gz ] || { curl -fL --retry 10 --retry-delay 60 -o linux.part "https://github.com/msm8953-mainline/linux/archive/$kernel.tar.gz"; mv linux.part linux.tar.gz; }
  tar -xzf linux.tar.gz --strip-components=1 -C linux
  # resolve_btfids does not compile against Arch's headers and modules do not need it
  sed -i -E '/^[a-z]*prepare: .*resolve_btfids/d' linux/Makefile
  touch linux/.ready
fi
# every run, so a tree from an older pack gets the newer patches too
for p in "$here"/patches/*.patch; do
  patch -d linux -p1 -R -s -f --dry-run < "$p" > /dev/null 2>&1 || patch -d linux -p1 -N < "$p"
done

# The torch driver is a new file inside a kernel patch of the Redmi 5 Plus project
curl -fsSL --retry 5 -o torch.patch "$vince"
echo "cf426d4239d62f5991a0ff35f85938c19426e7e9cc17c34faf6f02d1674b7275  torch.patch" | sha256sum -c --quiet
mkdir -p t/drivers/leds
awk '/^diff --git a\/drivers\/leds\/leds-qcom-pmi8950-torch.c/ { f = 1; next }
     f && /^diff --git/ { exit }
     f && /^\+\+\+/ { p = 1; next }
     f && p && /^\+/ { print substr($0, 2) }' torch.patch > t/drivers/leds/leds-qcom-pmi8950-torch.c
patch -d t -p1 < "$here/torch/0001-leds-pmi8950-torch-optional-label.patch"

cd linux; cp "$here"/dts/* arch/arm64/boot/dts/qcom/
zcat /proc/config.gz > "$work/obj/.config"
m="make ARCH=arm64 LLVM=1 O=$work/obj -j$(nproc)"
$m -s olddefconfig
[ "$($m -s kernelrelease)" = "$(uname -r)" ] || { echo "the source does not match the running kernel" >&2; exit 1; }
$m -s modules_prepare scripts_dtc
# There is no Module.symvers for the image's kernel so modpost only warns about symbols
export KBUILD_MODPOST_WARN=1

rm -rf "$work/m"; mkdir -p "$work"/m/{fastrpc,dw9768,camss,venus,fg,ir}
cp -r "$here"/{tas2560,imx386,s5k5e8,torch} "$work/m/"
cp "$work/t/drivers/leds/leds-qcom-pmi8950-torch.c" "$work/m/torch/"
cp drivers/misc/fastrpc.c "$work/m/fastrpc/"; echo 'obj-m += fastrpc.o' > "$work/m/fastrpc/Makefile"
cp drivers/media/i2c/dw9768.c "$work/m/dw9768/"; echo 'obj-m += dw9768.o' > "$work/m/dw9768/Makefile"
cp drivers/media/platform/qcom/camss/* "$work/m/camss/"; sed -i 's/obj-$(CONFIG_VIDEO_QCOM_CAMSS)/obj-m/' "$work/m/camss/Makefile"
cp drivers/media/platform/qcom/venus/* "$work/m/venus/"; sed -i 's/obj-$(CONFIG_VIDEO_QCOM_VENUS)/obj-m/' "$work/m/venus/Makefile"
# The fuel gauge driver is part of the kernel image. install.sh keeps that copy from starting
cp drivers/power/supply/pmi8994_fg.c "$work/m/fg/"; echo 'obj-m += pmi8994_fg.o' > "$work/m/fg/Makefile"
cp drivers/media/rc/ir-spi.c "$work/m/ir/"; echo 'obj-m += ir-spi.o' > "$work/m/ir/Makefile"
for d in tas2560 fastrpc imx386 s5k5e8 dw9768 camss torch venus fg ir; do
  $m M="$work/m/$d" modules 2>&1 | { grep -vE 'undefined!|WARNING: modpost' || true; } | tail -5
  cp "$work/m/$d"/*.ko "$here/out/"
done

cpp -nostdinc -I include -I arch/arm64/boot/dts -I arch/arm64/boot/dts/qcom -I scripts/dtc/include-prefixes \
  -undef -D__DTS__ -x assembler-with-cpp arch/arm64/boot/dts/qcom/msm8953-xiaomi-oxygen-full.dts |
  "$work/obj/scripts/dtc/dtc" -q -I dts -O dtb -o "$here/out/msm8953-xiaomi-oxygen.dtb" -

cd "$work"; rm -rf hexagonrpc; mkdir hexagonrpc
curl -fL --retry 10 --retry-delay 60 -o hexagonrpc.tar.gz "https://github.com/linux-msm/hexagonrpc/archive/$hexagon.tar.gz"
tar -xzf hexagonrpc.tar.gz --strip-components=1 -C hexagonrpc
meson setup hexagonrpc/b hexagonrpc --prefix=/usr --buildtype=release
ninja -C hexagonrpc/b; rm -rf "$here/out/hexagonrpc"; DESTDIR=$here/out/hexagonrpc ninja -C hexagonrpc/b install
ls -l "$here/out"
echo "built, now run install.sh install. $work can be deleted"
