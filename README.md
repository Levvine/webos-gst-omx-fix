# webos-gst-omx-fix

Prevents a crash in the Realtek hardware audio decoder on affected LG webOS TVs. When the TV is busy and playback falls behind, the decoder can safely skip audio frames to catch up.

Tested on an LG 85QNED91AUA running webOS 10.1.0. The original library must match the exact build listed in `target.conf`.

[Build the plugin](docs/build.md)

## Application integration

Requires CMake 3.19+, pkg-config and GLib.

```cmake
if(TARGET_WEBOS)
    include(third_party/webos-gst-omx-fix/WebOSGstOmxFix.cmake)
    webos_gst_omx_fix(moonlight)
endif()
```

Package `bin/moonlight` and `omx-fix/libgstomx.so` in the same app. Verify the loaded library path in the target sandbox.

## System-wide integration

**Experimental. Requires root.**

Stage `system/control.sh`, `target.conf` and `dist/libgstomx.so` together in `/var/lib/webos-gst-omx-fix/`. Use root-owned files and directories with no symlinks or untrusted writers. Keep them unchanged while mounted.

Stop playback and close affected clients before switching. Run the controller in the mount namespace used by the intended clients.

| Command | Effect |
| --- | --- |
| `sh control.sh status` | Reports `ready`, `active`, `unsupported`, `invalid`, `conflict` or `unavailable`. |
| `sh control.sh enable` | From `ready`, bind-mounts the verified plugin over the original without overwriting it. |
| `sh control.sh disable` | Removes this controller's mount and verifies the original library. |

Restart affected clients and verify which plugin they load. Running processes can retain the previous library. If the mount is busy, close the remaining clients and retry. A full reboot clears the mount.

[Testing](docs/testing.md) · [Technical details](docs/technical.md)
