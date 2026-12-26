# Fuel gauge driver that answers without waiting

The kernel's pmi8994 fuel gauge driver makes every reader wait behind one lock while another
reader waits for the gauge to open its memory. A read of the battery level took up to 0.6 s.
With `pmi8994-fg-kept.patch` the level is read without the lock and only one reader at a time
waits for the gauge. The others get the last value, which is at most 2 s old.

The driver is built into the kernel, so the patched copy is loaded as a module. Not applied by the build yet.

1. Build `drivers/power/supply/pmi8994_fg.c` with the patch as a module against the running kernel (7.1.3, tag v7.1.3-r0 of msm8953-mainline/linux).
2. Copy `pmi8994_fg.ko` to `/usr/lib/modules/$(uname -r)/updates/`.
3. Add `initcall_blacklist=pmi8994_fg_driver_init` to the `append` line of `/boot/extlinux/extlinux.conf`.
4. Install `ztos-fuel-gauge.service` in `/etc/systemd/system` and enable the service.
5. Restart the phone.

Do not unbind the built-in driver on a running phone. The driver leaves a notifier behind and the kernel fails at the next battery event.
