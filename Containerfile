# Arch Linux ARM, native on Apple Silicon: ztConflo's host
FROM localhost/alarm-base
COPY mirrorlist /etc/pacman.d/mirrorlist
RUN sed -i -e '/^#*DisableSandbox/d' -e '/^#*DisableDownloadTimeout/d' -e 's/^CheckSpace/#CheckSpace/' \
      -e '/^\[options\]/a DisableSandbox\nDisableDownloadTimeout' /etc/pacman.conf && \
    pacman-key --init && pacman-key --populate archlinuxarm && \
    pacman -Rdd --noconfirm $(pacman -Qq | grep -E '^linux-(aarch64|firmware)')
RUN --mount=type=cache,target=/var/cache/pacman/pkg \
    for t in 1 2 3 4 5; do \
      pacman -Syu --noconfirm --needed pmbootstrap arch-install-scripts android-tools e2fsprogs dtc rsync git \
        python sudo base-devel pkgconf dbus mtools dosfstools util-linux && exit 0; \
      echo "retry $t"; sleep 5; done; exit 1
RUN useradd -m builder && echo 'builder ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/builder
USER builder
WORKDIR /home/builder
