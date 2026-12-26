#!/bin/bash
# Compiles ClojureDart here, builds for Linux on the phone and adds the app to the app list.
# Usage: ./run.sh alarm@172.16.42.1
set -euo pipefail
cd "$(dirname "$0")"; phone=${1:?usage: ./run.sh USER@PHONE}
flutter pub get
clojure -M:cljd compile
COPYFILE_DISABLE=1 tar --exclude .dart_tool --exclude .cpcache --exclude build --exclude linux/flutter/ephemeral -cf - . |
  ssh "$phone" 'mkdir -p ~/daikin-remote; tar -xmf - -C ~/daikin-remote'
ssh "$phone" 'set -e; cd ~/daikin-remote; export PATH=~/flutter/bin:$PATH; flutter build linux --release
app=~/.local/share/ztos/daikin-remote; mkdir -p ~/.local/share/ztos ~/.local/share/applications; rm -rf $app
cp -r build/linux/arm64/release/bundle $app
printf "%s\n" "[Desktop Entry]" Type=Application "Name=Daikin Remote" "Exec=$app/daikin_remote" Icon=preferences-system "Categories=Utility;" > ~/.local/share/applications/dev.ampersanda.daikin_remote.desktop'
