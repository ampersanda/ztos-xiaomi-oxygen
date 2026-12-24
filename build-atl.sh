#!/bin/bash
# Builds the Android runtime (ATL build 48) from the ztOS source into out/atl/. Run setup.sh and build.sh first.
set -euo pipefail
cd "$(dirname "$0")"; mkdir -p out/atl
podman run --rm --privileged --user root -v ztos-atl:/work -v "$PWD/out/atl:/out" \
  -v "$PWD/src/ztOS/android/atl:/atl:ro" -v "$PWD/src/ztOS/android/atl/packages:/recipes:ro" \
  -v "$PWD/src/ztOS/prebuilts/ztOSAndroidRuntimeV1/packages:/prebuilt:ro" ztos-build bash -c '
    sed -e "s/-j8/-j4/" -e "s/env PKGDEST/env _JAVA_OPTIONS=-Xmx3g PKGDEST/" /atl/build-container.sh > /tmp/b.sh
    mkdir -p /work/packages; cp -n /prebuilt/*.pkg.tar.xz /work/packages/
    bash /tmp/b.sh; rc=$?; cp -r /work/logs /out/; [ $rc = 0 ] && cp /work/packages/* /out/; exit $rc'
echo "copy out/atl and src/ztOS/android/atl/install-runtime.sh to the phone then run install-runtime.sh DIRECTORY as root"
