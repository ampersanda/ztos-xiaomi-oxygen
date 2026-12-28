#!/bin/bash
# Run on the phone as root. Brings the parts of this port to the newest state of the repository
# without flashing: the driver pack, the files in overlay/ and the shell with its apps. Only the
# parts that changed since the last run are built. The first run builds all of them.
#   update.sh          install what is new
#   update.sh check    only say what is new
# A copy of this script stays on the phone as oxygen-update. Packages are not touched, the
# Updates app does those.
set -euo pipefail
repo=${OXYGEN_UPDATE_REPO:-https://github.com/ampersanda/ztos-xiaomi-oxygen.git}
state=/var/lib/oxygen-update; src=$state/repo; z=$state/ztOS

[ "$(id -u)" = 0 ] || { echo "run as root" >&2; exit 1; }
case ${1:-} in ''|check) ;; *) echo "usage: oxygen-update [check]" >&2; exit 2;; esac
command -v git > /dev/null || pacman -S --noconfirm --needed git
mkdir -p $state
exec 9> $state/lock; flock -n 9 || { echo "an update is running already" >&2; exit 1; }

[ -d $src/.git ] || git clone -q "$repo" $src
git -C $src fetch -q origin main
new=$(git -C $src rev-parse FETCH_HEAD); old=$(cat $state/installed 2> /dev/null || true)
[ "$new" != "$old" ] || { echo "up to date"; exit 0; }
# a part changed when its files differ, and also when the last state is unknown
changed() { [ -z "$old" ] || ! git -C $src diff --quiet "$old" "$new" -- "$@" 2> /dev/null; }
parts=
# in the order of the image build: the shell, then the files of this phone, then the driver pack
! changed patches/ztos.patch setup.sh || parts="$parts shell"
! changed overlay patches/ztos.patch setup.sh || parts="$parts overlay"
! changed drivers || parts="$parts drivers"
# dictation is an extra: only a phone that has it gets the new one
[ ! -x /usr/local/bin/ztos-dictate ] || ! changed dictate || parts="$parts dictate"

if [ "${1:-}" = check ]; then
  [ -z "$old" ] || git -C $src log --format='  %s' "$old..$new" 2> /dev/null || true
  echo "new:${parts:- nothing for the phone}"
  exit 0
fi

git -C $src checkout -q --detach "$new"
install -m755 $src/update.sh /usr/local/sbin/oxygen-update
for part in $parts; do
  echo "== $part"
  case $part in
  dictate)
    $src/dictate/install.sh;;
  drivers)
    (cd $src/drivers && ./build.sh && ./install.sh install);;
  shell)
    # the same steps the image build takes, with the sources at the commit setup.sh names
    set -- $(sed -n 's/^get ztOS \(https[^ ]*\) \([0-9a-f]\{40\}\)$/\1 \2/p' $src/setup.sh)
    [ $# = 2 ] || { echo "setup.sh does not name the ztOS commit" >&2; exit 1; }
    # only that commit and only the three folders built here, the rest is about 250 MB
    if [ ! -d $z/.git ]; then
      git init -q $z; git -C $z remote add origin "$1"
      git -C $z sparse-checkout set ztmetro os/overlay android/push
    fi
    git -C $z cat-file -e "$2^{commit}" 2> /dev/null || git -C $z fetch -q --depth 1 --filter=blob:none origin "$2"
    git -C $z reset -q --hard "$2"; git -C $z clean -qfdx
    git -C $z apply $src/patches/ztos.patch
    make -C $z/ztmetro -j4
    make -C $z/ztmetro install
    make -C $z/android/push; make -C $z/android/push install
    # programs only: the files in os/overlay/etc may have been changed on this phone
    cp -r --remove-destination --no-preserve=ownership $z/os/overlay/usr/. /usr/;;
  overlay)
    cp -r --remove-destination --no-preserve=ownership $src/overlay/. /
    # overlay/ has the sound files of the image, an installed driver pack has newer ones
    [ ! -f /var/lib/oxygen-drivers/before.dtb ] || cp -r --remove-destination $src/drivers/ucm/. /usr/share/alsa/ucm2/
    systemctl daemon-reload;;
  esac
done
echo "$new" > $state/installed
[ -z "$parts" ] && echo "updated, nothing to restart" || echo "updated, restart the phone"
