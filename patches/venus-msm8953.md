# Hardware H.264 encoder (Venus)

The kernel has the Venus driver and the phone has the firmware on its own partition, but the driver stopped at startup with error -5. `venus-msm8953.patch` fixes two things for the VIDEO.VE.4.2 firmware of this chip.

1. The firmware ends its list of abilities with a cut-off entry. The driver now keeps what was read.
2. The firmware sends no SPS and PPS when asked to send them apart from the first frame. The driver now always joins them with the first frame.

With the patch the phone has `qcom-venus-encoder` and `qcom-venus-decoder` video devices. Measured with `v4l2-ctl` on empty frames: 73 frames per second at 720x960 and 39 at 1920x1080.

The camera uses the encoder when the device is present and falls back to libx264 when not. ffmpeg needs `-num_output_buffers 4 -num_capture_buffers 4` or the encode stalls. The picture has to be padded to a width that is a multiple of 128, and the padding is cropped in the stream headers.

The GPU hands the camera frames that are already upright, in NV12 and padded to that width (768x960 for a 720x960 video). ffmpeg only passes them to the encoder with no filter. Processor time of ffmpeg while recording went from 167% of a core with libx264 to 136% with the encoder and to 17% with frames from the GPU, at 23.5 frames per second.

Not applied by the build yet. By hand: build `drivers/media/platform/qcom/venus` with the patch as modules against the running kernel (7.1.3, tag v7.1.3-r0 of msm8953-mainline/linux), copy `venus-core.ko`, `venus-enc.ko` and `venus-dec.ko` to `/usr/lib/modules/$(uname -r)/updates/` and run `depmod -a`.
