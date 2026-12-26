# Driver pack

Adds the speaker, both cameras, the flashlight, vibration, the infrared transmitter, the hardware video encoder and a faster fuel gauge driver to ztOS on the Mi Max 2. The pack is built on the phone for kernel 7.1.3-msm8953 and does not work with another kernel.

> [!WARNING]
> The installer replaces the device tree in `/boot`. If the phone does not start afterwards, you need fastboot and a recovery image to put the old file back from `/var/lib/oxygen-drivers/before.dtb`. The installer also adds `initcall_blacklist=pmi8994_fg_driver_init` to the kernel command line in `/boot/extlinux/extlinux.conf` and keeps the old file as `/var/lib/oxygen-drivers/extlinux.conf`.

## Speaker files

The speaker needs `tas2560_aac.bin` and `tas2560_ssi.bin` from Xiaomi. They are not in this repo because Xiaomi owns them. Take them from `/vendor/lib/rfsa/adsp` in the official MIUI V11.0.2.0.NDDMIXM firmware and put them in `drivers/fw/`.

## Install

Copy this folder to the phone and run there:

```sh
sudo ./build.sh
sudo ./install.sh install
```

The build downloads about 260 MB and needs about 4 GB of free space. Restart the phone after installing. `sudo ./install.sh undo` puts the old files back.

## Video encoder and fuel gauge

`patches/0003` makes the Venus video driver start with the firmware of this chip. The camera app then records through the hardware H.264 encoder. See [venus-msm8953.md](../patches/venus-msm8953.md).

`patches/0004` makes the fuel gauge driver answer without waiting. The kernel image has the unpatched driver built in, so the installer keeps that copy from starting and `ztos-fuel-gauge.service` loads the patched module. See [pmi8994-fg-kept.md](../patches/pmi8994-fg-kept.md).

## Front camera video

`patches/0006` removes gaps of one second from front camera video. The capture hardware starts a new frame drop pattern when the period changes, and the driver flipped the period between two values. Two updates between two frames put the old period back, so the old pattern ran on to its end. See [#32](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/32).

## Infrared transmitter

The infrared LED hangs on the data line of SPI bus 8, as in Xiaomi's kernel. `dts/msm8953-xiaomi-oxygen-ir.dtsi` adds that bus and the pack builds the kernel's `ir-spi` driver. The transmitter shows up as `/dev/lirc0` and users in the `video` group may send. `ir-ctl` from v4l-utils sends a code, for example `ir-ctl -d /dev/lirc0 -S nec:0x0408`. There is no receiver. The SPI clock of this chip cannot go below 960 kHz and rests for two clock periods after each word, so `patches/0005` makes the driver draw the 38 kHz signal for that clock. The stock driver expects a clock of sixteen times the carrier and sent a 60 kHz carrier with wrong times.

## Touch screen

The touch chip is a FocalTech FT5x46. Kernels from the phone makers turn the charger mode of the chip on while a USB cable is in, and the mainline driver does not. The chip also starts with glove mode on, which makes the screen more sensitive. The script `touch/oxygen-touch-mode` sets the charger mode from the state of the cable and turns glove mode off. A udev rule runs the script when the cable changes and when the touch screen appears. The change is meant to stop touches that nobody made ([#28](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/28)). The cause of those touches is not proven yet.

## Vibration motor

The motor is an LRA like in Xiaomi's own kernel and not an ERM like in the other Xiaomi phones with this chip. The voltage is set to 2088 mV as in the stock kernel. Without that value the driver uses 3596 mV.

## Sources

| Files | From |
|---|---|
| `imx386`, `s5k5e8`, `tas2560`, `patches`, `ucm`, `torch` and `dts` without the haptics file | [sv1sjp's Mi Max 2 drivers](https://github.com/sv1sjp/mi-max2-oxygen-msm8953-nura-drivers), changed for kernel 7.1.3 |
| Flashlight driver, downloaded by `build.sh` | [postmarketos-xiaomi-vince](https://github.com/kotXio/postmarketos-xiaomi-vince) by Kostiantyn Andriiuk |
| Kernel, downloaded by `build.sh` | [msm8953-mainline](https://github.com/msm8953-mainline/linux) |
| hexagonrpc, downloaded by `build.sh` | [linux-msm](https://github.com/linux-msm/hexagonrpc) |
