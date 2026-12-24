# ztOS for Xiaomi Mi Max 2

This repo builds [ztOS](https://ztos.online) for the Xiaomi Mi Max 2 (`oxygen`). ztOS is Arch Linux ARM with a phone interface that looks like Windows Phone 8.1. The port is new and was tested on one phone on 24 December 2026.

> [!WARNING]
> **This port is experimental.** Do not use it on a phone you need every day. Parts of the phone do not work yet and you may have to flash it again.
>
> **Flashing erases everything on the phone.** Back up your files and all partitions first. The bootloader must be unlocked. You do this at your own risk.

## Screenshots

![Start and the app list moving on the phone](docs/ztos.gif)

Taken on the phone on 24 December 2026.

| Start | Settings | F-Droid in ATL | Android in Waydroid |
|---|---|---|---|
| ![Start screen with tiles](docs/start.png) | ![Settings app](docs/settings.png) | ![F-Droid running on ztOS](docs/fdroid.png) | ![Android home screen in Waydroid](docs/waydroid.png) |

## What works

| Part | State |
|---|---|
| Screen, touch, battery and charging | Works |
| Wi-Fi | Works |
| ATL for Android apps | F-Droid opens. WhatsApp 2.27.1.71 needs a newer ATL than the image has |
| CPU speed and heat limit | Up to 2.02 GHz, slows down from 70 °C |
| Compressed swap | 1.8 GB |
| Waydroid | Boots with the settings in `waydroid.cfg.example` but is slow |
| Bluetooth | Turns on, pairing not tested |
| Calls, SMS and mobile data | Not tested |
| Headphones and vibration | Not tested |
| Speaker and earpiece | Does not work yet |
| Cameras and flashlight | Does not work yet |

## Build

You need a computer with an ARM64 processor, Podman and about 40 GB of free space. The tested build ran in a Podman machine on an Apple Silicon Mac with a slightly different script. Put your public SSH key in `keys/id_ed25519.pub` if you want to log in with a key.

```sh
./setup.sh
./build.sh
```

`setup.sh` downloads the sources at the commits used for this port and adds the Mi Max 2 files. `build.sh` makes the images in `out/`.

## Flash

Hold Volume Down and Power to open fastboot then run:

```sh
./flash.sh SERIAL
```

`lk2nd` goes to `boot` and ztOS goes to `userdata`. The recovery partition is not changed.

## After the first boot

The image has the user `alarm` with the password `alarm` and SSH is on. Change the password with `passwd` before you join Wi-Fi. You can also run `lock-ssh.sh` as root on the phone so only your SSH key can log in.

`caffeinate on` keeps the screen awake and `caffeinate off` puts the timeout back.

## Credits

- [ztOS and ztConflo](https://github.com/Zerone-Laboratories) by Zerone Laboratories
- The [Xiaomi Mi A2 Lite port](https://github.com/Noxyntious/ztos-devices) by Noxyntious which this port is based on
- [msm8953-mainline](https://github.com/msm8953-mainline) and postmarketOS (now Nura) for the kernel, lk2nd and device tree
- The SIM wait setting from sv1sjp's Mi Max 2 drivers

The Mi A2 Lite device files have no license so `setup.sh` downloads them instead of copying them here.

## License

GPL-3.0. The files in `overlay/usr/share/alsa/ucm2` keep the BSD license next to them. The SIM wait file is GPL-2.0-or-later.
