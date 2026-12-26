# Fuel gauge driver that answers without waiting

The kernel's pmi8994 fuel gauge driver makes every reader wait behind one lock while another
reader waits for the gauge to open its memory. A read of the battery level took up to 0.6 s.
With `drivers/patches/0004-power-pmi8994-fg-answer-without-waiting.patch` the level is read without the lock and only one reader at a time
waits for the gauge. The others get the last value, which is at most 2 s old.

The driver is built into the kernel, so the patched copy is loaded as a module. The driver pack does all of this (see [drivers/README.md](../drivers/README.md)):

1. Builds `drivers/power/supply/pmi8994_fg.c` with the patch as a module and copies `pmi8994_fg.ko` to `/usr/lib/modules/$(uname -r)/updates/`.
2. Adds `initcall_blacklist=pmi8994_fg_driver_init` to the `append` line of `/boot/extlinux/extlinux.conf`.
3. Installs and enables `ztos-fuel-gauge.service`, which loads the module at startup.

Do not unbind the built-in driver on a running phone. The driver leaves a notifier behind and the kernel fails at the next battery event.
