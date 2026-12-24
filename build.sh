#!/bin/bash
# Builds the images into out/. Needs Podman on an ARM64 machine and setup.sh run first.
set -euo pipefail
cd "$(dirname "$0")"
[ -d src/ztos-devices/devices/xiaomi-oxygen ] || { echo "run ./setup.sh first" >&2; exit 1; }
base=dl/ArchLinuxARM-aarch64-latest.tar.gz
mkdir -p dl out keys
if ! podman image exists alarm-base; then
  [ -f "$base" ] || { echo "download $base and its .sig from http://os.archlinuxarm.org/os/ and check the signature" >&2; exit 1; }
  podman import "$base" alarm-base
fi
podman image exists ztos-build || podman build -t ztos-build -f Containerfile .
podman run --rm --privileged -v "$PWD:/work" -v ztos-home:/home/builder ztos-build bash /work/in-container.sh "$@"
