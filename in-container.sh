#!/bin/bash
# Runs inside the container as builder. /work is this repo.
set -euo pipefail
sudo chown builder: ~
mkdir -p ~/src ~/.ssh
for d in pmaports pmbootstrap ztconflo ztos-devices ztOS; do
  rsync -a --delete "/work/src/$d/" ~/src/"$d"/
done
rm -f ~/.ssh/id_ed25519.pub
[ ! -f /work/keys/id_ed25519.pub ] || cp /work/keys/id_ed25519.pub ~/.ssh/
# Arch ARM's pmbootstrap 3.13.0 cannot read the current package index
sudo ln -sfn ~/src/pmbootstrap/pmbootstrap.py /usr/local/bin/pmbootstrap
make -C ~/src/ztos-devices/devices/xiaomi-oxygen/userspace clean install
cd ~/src/ztconflo
python -m ztconflo build xiaomi-oxygen --registry ~/src/ztos-devices --pmaports ~/src/pmaports \
  --ztos-src ~/src/ztOS --out ~/out --jobs "${JOBS:-4}" "$@"
[ ! -d ~/out/xiaomi-oxygen ] || cp -v ~/out/xiaomi-oxygen/* /work/out/
