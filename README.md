# ztOS for Xiaomi Mi Max 2

This repo builds [ztOS](https://ztos.online) for the Xiaomi Mi Max 2 (`oxygen`). ztOS is Arch Linux ARM with a phone interface that looks like Windows Phone 8.1. The port is new and was tested on one phone on 24 December 2026.

> [!WARNING]
> **This port is experimental.** Do not install ztOS on a phone you need every day. Parts of the phone do not work yet and you may have to flash the phone again.
>
> **Flashing erases everything on the phone.** Back up your files and all partitions first. The bootloader must be unlocked. You do this at your own risk.

## Screenshots

![Start and the app list moving on the phone](docs/ztos.gif)

Taken on the phone on 24 December 2026.

| Start | Settings | F-Droid in ATL | Android in Waydroid |
|---|---|---|---|
| ![Start screen with tiles](docs/start.png) | ![Settings app](docs/settings.png) | ![F-Droid running on ztOS](docs/fdroid.png) | ![Android home screen in Waydroid](docs/waydroid.png) |

## What works

"Driver pack" means an add-on you install after flashing. See [drivers/README.md](drivers/README.md).

| Part | State | Issue |
|---|---|---|
| Screen, touch, battery and charging | Works | |
| Wi-Fi | Works | |
| Speaker | Works with the driver pack | [#10](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/10) |
| Microphone | Works | |
| Rear camera, 12 MP with autofocus | Works with the driver pack. Indoor exposure was fixed and still needs a check by eye | [#11](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/11) [#20](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/20) |
| Front camera, 5 MP | Works with the driver pack | [#11](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/11) |
| Video recording | MP4 with sound, 720x960 at 24 frames per second | [#16](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/16) |
| Flashlight | Works with the driver pack | [#11](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/11) |
| Vibration | Works with the driver pack | [#12](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/12) |
| Infrared transmitter | Works with the driver pack. `examples/daikin-remote` is a remote for a Daikin air conditioner | [#36](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/36) |
| Fingerprint reader | Does not work. The reader is wired to the secure side of the chip and Linux cannot reach the reader | [#36](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/36) |
| Bluetooth | Finds devices, pairing not tested | [#12](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/12) |
| Calls, SMS, mobile data and headphones | Not tested | [#12](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/12) |
| Calls and SMS after startup | Ready only after 61 seconds without a SIM | [#5](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/5) |
| Android apps with ATL | F-Droid opens. WhatsApp reaches the welcome screen with ATL build 48 | [#8](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/8) |
| Waydroid | Boots with the settings in `waydroid.cfg.example`. With the two CPU limits at the end of that file the phone stays usable during the first setup | [#9](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/9) |
| Dictation | Works after the install script has run. Indonesian was tested with played recordings. See [Dictation](#dictation) | [#45](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/45) |
| Flutter apps | Work, also with ClojureDart. See [Flutter apps](#flutter-apps) | |

## Performance

Measured on the phone on 24 December 2026.

| Change | Before | After | Issue |
|---|---|---|---|
| CPU limit raised from 1.42 to 2.02 GHz, time for the same work | 14.1 s | 10.8 s | [#3](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/3) |
| Compressed swap | none | 1.8 GB | [#2](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/2) |
| Power mode switches in 5 idle minutes | 34 | 0 | [#4](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/4) |
| Late frames while swiping | 13% | 2 to 3% | [#1](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/1) [#4](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/4) [#15](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/15) |
| First launch of WhatsApp | about 4.5 min | 70 s | [#6](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/6) |
| Memory in use when idle | 937 MB | 696 MB | [#7](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/7) |
| CPU used by the hidden camera app | 37% | 0% | [#7](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/7) |
| Saving a 12 MP photo, PNG before and JPEG after | about 15 s | 1.7 s | [#18](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/18) |
| Second launch of WhatsApp | 33 s | 12 s | [#14](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/14) |
| Late frames while swiping during the first setup of Waydroid | 8 to 39% | 7 to 8% | [#9](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/9) |
| Slowest read of the battery level | 628 ms | 2 ms | [#23](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/23) |
| Startup with no SIM | 62 s | 22 s | [#5](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/5) |
| Frames drawn by an idle Start screen in 10 s with no SIM | 67 | 23 to 32 | |
| Video recording, frames per second | 11 | 24 | [#16](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/16) |
| Processor time of ffmpeg while recording, software encoder before and hardware encoder with frames from the GPU after | 167% of a core | 17% | [#22](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/22) |
| WebGL test page in Brave, software drawing before and GPU after | 6 fps | 17 fps | [#17](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/17) |

Chrome and Brave draw on the GPU when started with `FD_MESA_DEBUG=sysmem` in the environment ([#17](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/17)).

With the screen off and the cable out, the phone drew about 40 mA in a test of one hour on 30 December 2026 ([#13](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/13)). That is close to 1% of the battery per hour. The Wi-Fi radio turns off after 5 minutes with the screen off. The phone does not reach deep sleep yet ([#34](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/34)).

The camera app now saves JPEG. You can switch back to PNG in the "..." menu. The same menu turns on the flash for rear photos, which needs the driver pack.

## Build

You need a computer with an ARM64 processor, Podman and about 40 GB of free space. The tested build ran in a Podman machine on an Apple Silicon Mac with a slightly different script. Put your public SSH key in `keys/id_ed25519.pub` if you want to log in with a key.

```sh
./setup.sh
./build.sh
```

`setup.sh` downloads the sources at the commits used for this port and adds the Mi Max 2 files. `build.sh` makes the images in `out/`.

The fixes to the camera app and the power service are in `patches/ztos.patch`. They were built and tested on the phone. An image with this patch has not been built yet.

WhatsApp needs a newer Android runtime than the image has. `build-atl.sh` builds the newer runtime and prints the install steps.

## Flash

Hold Volume Down and Power to open fastboot then run:

```sh
./flash.sh SERIAL
```

`lk2nd` goes to `boot` and ztOS goes to `userdata`. The recovery partition is not changed.

## After the first boot

The image has the user `alarm` with the password `alarm` and SSH is on. At the first start Settings opens a page that asks for a new password. The page comes back at every start until you set a password or choose to keep the old one. You find the same page in Settings under system password. You can also run `lock-ssh.sh` as root on the phone so only your SSH key can log in.

`caffeinate on` keeps the screen awake and `caffeinate off` puts the timeout back. The Caffeinate app in the app list does the same with one tap and shows the new state as a notification.

## Update

Fixes reach a flashed phone without a new image. Run this on the phone the first time.

```sh
curl -fsSLO https://raw.githubusercontent.com/ampersanda/ztos-xiaomi-oxygen/main/update.sh
sudo bash update.sh
```

After that the phone has the command `oxygen-update`. `sudo oxygen-update check` says what is new and `sudo oxygen-update` installs it. The script fetches this repository and builds only the parts that changed since the last run, which are the driver pack, the files in `overlay/` and the shell with its apps. The first run builds all of them and takes about an hour. Restart the phone when the script says so. The script runs as root what this repository holds, so use a fork you trust if you changed the address. Packages are left to the Updates app.

## Dictation

The keyboard gets a microphone key once dictation is installed. Update the phone first, then run the install script on the phone.

```sh
sudo oxygen-update
sudo /var/lib/oxygen-update/repo/dictate/install.sh
```

The script builds the program `ztos-dictate` with the recognizer [tinyasr](https://github.com/dkaraush/tinyasr) and fetches the model for Indonesian, which takes 37 MB. The script takes other languages as codes after the script name, such as `install.sh id en`. The keyboard page of Settings has a row that picks the language among the installed models. The speech is recognized on the phone and no sound leaves the phone. A tap on the key starts the microphone and a second tap stops the microphone. The key takes the accent color while the phone listens. Apps with text input support show the words while you speak. The apps of ztOS get the words as key presses after a pause in the speech or after the second tap. Dictation also works in the search boxes of the shell. The prompt for the password takes no dictation, because a password is not for saying aloud. The text follows the speech by a few seconds on this phone. The build needs the Rust compiler, so the script installs that package and removes the package again after the build. The script downloads about 120 MB, and the build takes about four minutes. `install.sh remove` takes dictation off the phone. Like the driver pack, dictation is installed on the phone after flashing and is not part of the image.

![Indonesian text in a terminal that came from the microphone key of the keyboard](docs/dictation.png)

Dictation was tested with recordings that the speaker of the phone played, one of a synthetic voice and one of a person reading an Indonesian Wikipedia article. Both came out right. The owner has spoken to the phone in Indonesian. Most words came out right, and some came out wrong.

## Flutter apps

Flutter apps run on ztOS as normal Linux apps. `examples/hello-cljd` is a small one in [ClojureDart](https://github.com/tensegritics/ClojureDart) with a counter and a button. The app takes 22 MB of storage and about 160 MB of memory.

Install Flutter on the phone once. Flutter takes 1.1 GB.

```sh
sudo pacman -S --needed git clang cmake ninja pkgconf gtk3
git clone -b 3.44.8 --depth 1 https://github.com/flutter/flutter.git ~/flutter
```

Then run this on a computer with Flutter and the Clojure CLI:

```sh
cd examples/hello-cljd
./run.sh alarm@172.16.42.1
```

`examples/daikin-remote` is a second one with the keys of a Daikin ARC480A33 remote: power, temperature, mode, fan, swing, Powerful, Econo and Comfort. The app sends through the infrared LED and needs the driver pack. The timer keys are left out.

| Off | On |
| --- | --- |
| ![Daikin remote app with the air conditioner off](docs/daikin-off.png) | ![Daikin remote app at 26 degrees with swing on](docs/daikin-on.png) |
 Build that app the same way from the `examples/daikin-remote` folder.

ClojureDart is compiled on the computer and the app is built on the phone in about 3 minutes. The app then shows up in the app list. The window has no title bar because ztOS gives every app the whole screen.

## Credits

- [ztOS and ztConflo](https://github.com/Zerone-Laboratories) by Zerone Laboratories
- The [Xiaomi Mi A2 Lite port](https://github.com/Noxyntious/ztos-devices) by Noxyntious which this port is based on
- [msm8953-mainline](https://github.com/msm8953-mainline) and postmarketOS (now Nura) for the kernel, lk2nd and device tree
- [sv1sjp's Mi Max 2 drivers](https://github.com/sv1sjp/mi-max2-oxygen-msm8953-nura-drivers) for the camera and speaker drivers, their device tree files and the SIM wait setting
- [postmarketos-xiaomi-vince](https://github.com/kotXio/postmarketos-xiaomi-vince) by Kostiantyn Andriiuk for the flashlight driver
- [hexagonrpc](https://github.com/linux-msm/hexagonrpc) for the service the speaker needs

The Mi A2 Lite device files have no license so `setup.sh` downloads them instead of copying them here.

## License

GPL-3.0. The files in `overlay/usr/share/alsa/ucm2` keep the BSD license next to them. The SIM wait file is GPL-2.0-or-later. The drivers and `patches/ztos.patch` keep the license of the code they come from, which is written in each file.
