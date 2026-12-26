# Changelog

## Unreleased

- Driver pack for the speaker, both cameras, the flashlight and vibration
- Camera app: front camera, live view at 22 to 24 frames per second, JPEG photos, a flash for rear photos and MP4 video with sound
- The camera app no longer uses the CPU when hidden
- The power service no longer switches modes on an idle phone
- Lighter compile on the first launch of Android apps
- Script that builds ATL 48, which WhatsApp needs
- Example app in Flutter and ClojureDart
- CPU limits for this phone in place of the Galaxy S9 limits. With an app open the same work took 10.8 seconds and not 14.1
- The heat limit now reads this phone's CPU and GPU sensors
- 1.8 GB of compressed swap
- Video is encoded by the hardware H.264 encoder from frames the GPU has already turned and converted
- Infrared transmitter as `/dev/lirc0` with the driver pack
- Example app with the keys of a Daikin ARC480A33 remote
- The driver pack builds and installs the hardware encoder modules and the fuel gauge module
- The volume buttons work with the screen off while sound plays
- Double tap on the dark screen wakes the phone. Off by default, turned on with `double_tap_wake = on` in `~/.config/ztmetro/config`
- The screen stays on while the camera records. The shell offers the idle-inhibit protocol to the app in front

## 0.1.0 (24 December 2026)

First build that boots on the Mi Max 2.

- Device entry for `xiaomi-oxygen` based on the Mi A2 Lite port
- Headphone and microphone profile from msm8953-mainline
- 30 second wait for the SIM because the modem reads the SIM late
- Build fixes for slow mirrors and the new pmaports address
- Waydroid settings that let Android boot
