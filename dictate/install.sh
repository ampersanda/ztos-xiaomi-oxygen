#!/bin/bash
# Run on the phone as root. Builds and installs dictation: the program ztos-dictate, which the
# keyboard of the shell starts from its microphone key, and the model for one language.
#   install.sh [LANGUAGE]    LANGUAGE is a code that tinyasr has a model for, id when left out
#   install.sh remove
# The build needs the Rust compiler. The script installs the package and takes it off again
# when the package was not there before.
set -euo pipefail
cd "$(dirname "$0")"
# the recognizer, at the commit this was tested with
url=https://github.com/dkaraush/tinyasr.git
commit=39021c5372df3d311c9968583c60331e03ab097b
share=/usr/local/share/ztos-dictate; conf=/etc/ztos-dictate.conf; t=/var/tmp/ztos-dictate-build

[ "$(id -u)" = 0 ] || { echo "run as root" >&2; exit 1; }
if [ "${1:-}" = remove ]; then
  rm -rf /usr/local/bin/ztos-dictate $share $conf $t
  echo "removed, the key goes away when the keyboard opens the next time"
  exit 0
fi
lang=${1:-$(cut -d' ' -f1 $conf 2> /dev/null || true)}; lang=${lang:-id}

# the sources without the models, which are 1.3 GB for all languages
if [ ! -d $t/.git ]; then
  git init -q $t; git -C $t remote add origin $url
  git -C $t sparse-checkout set src include
fi
git -C $t cat-file -e "$commit^{commit}" 2> /dev/null || git -C $t fetch -q --depth 1 --filter=blob:none origin $commit
git -C $t reset -q --hard $commit
# a model file is named after its languages, as in id-ms.tzf.gz
model=$(git -C $t ls-tree --name-only $commit models/ | sed 's|^models/||' | grep -E "(^|-)$lang(-[^.]*)?\.tzf\.gz$" | head -1 || true)
[ -n "$model" ] || { echo "tinyasr has no model for the language $lang" >&2; exit 1; }

had_rust=1; command -v cargo > /dev/null || { had_rust=0; pacman -S --noconfirm --needed rust; }
(cd $t && RUSTFLAGS="-C target-cpu=native" cargo build --release --features c-api)
cc -O2 -Wall -I$t/include -o $t/ztos-dictate ztos-dictate.c $t/target/release/libtinyasr.a -lpthread -ldl -lm
[ $had_rust = 1 ] || pacman -Rns --noconfirm rust

mkdir -p $share
rm -f $share/*.tzf
git -C $t show $commit:models/$model | gunzip > $share/${model%.gz}
git -C $t show $commit:models/silero_vad.onnx.gz | gunzip > $share/silero_vad.onnx
echo "$lang $share/${model%.gz}" > $conf
install -m755 $t/ztos-dictate /usr/local/bin/ztos-dictate
rm -rf $t/target
echo "installed for the language $lang, the keyboard has a microphone key when it opens the next time"
