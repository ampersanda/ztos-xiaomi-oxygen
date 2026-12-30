# Changelog

## Unreleased

- Caffeinate app in the app list that keeps the screen awake with one tap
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
- The phone can now be updated without a new image. The script `update.sh` runs on the phone and installs what changed in this repository since the last run
- The keyboard has a microphone key for dictation after `dictate/install.sh` has run on the phone. The speech is recognized on the phone by tinyasr. Indonesian was tested
- Sound capture now uses the second microphone input. The first input has three times the noise on this phone, and speech recognition failed on a human voice with that input
- Dictation no longer types "Terima kasih" after a pause. The recognizer invents that sentence from silence, so text without speech before it is dropped. The recording also starts before the model loads, so the first second of speech is kept
- The shell no longer waits 45 seconds at every start of the session. The lock screen now shows after 7 seconds and not after 52
- Video no longer stalls near second 11. ffmpeg kept the first 10 seconds of every video in memory and then encoded them in one burst, and the camera had to wait during that burst
- Front camera video no longer stops for a second at a time. The capture driver has a new patch
- The driver pack sets the charger mode of the touch chip while a USB cable is in and turns glove mode off
- Open apps come back after an update of the shell or a crash. The apps start from the first screen
- The first start asks for a new password while the phone still has the password of the image. The page is in Settings under system password
- Double tap on the dark screen wakes the phone. Off by default, the switch is in Settings under lock screen. Only two short taps of one finger at one place count, and the screen goes dark again after 8 seconds without a touch
- The screen stays on while the camera records. The shell offers the idle-inhibit protocol to the app in front

## 0.1.0 (24 December 2026)

First build that boots on the Mi Max 2.

- Device entry for `xiaomi-oxygen` based on the Mi A2 Lite port
- Headphone and microphone profile from msm8953-mainline
- 30 second wait for the SIM because the modem reads the SIM late
- Build fixes for slow mirrors and the new pmaports address
- Waydroid settings that let Android boot
