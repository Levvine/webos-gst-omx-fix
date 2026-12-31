# Compatibility and testing

| Component | Verification |
| --- | --- |
| Hardware audio decoder | Moonlight Lab streamed 5.1-channel Opus audio. A separate on-TV test forced 1,000 direct-media frame drops and confirmed all 1,000 buffers were released. |
| [Application loader](../app/loader.c) | Cross-compiled and packaged a [sample app](../tests/app). The standalone loader still needs verification in the TV sandbox. |
| [System controller](../system/control.sh) | Tested with simulated mounts. System-wide playback and rollback still need testing on a TV. |

## Regression tests

- Run `python3 tests/control.py` from the repository root to test the controller without root.
- Build and install [tests/app](../tests/app) with the webOS toolchain to check application packaging.
- The [build](build.md) produces `dist/dropcheck` for ARM. Run it in a separate process with a private GStreamer registry and pass the absolute path to the verified patched plugin. [The test](../tests/dropcheck.c) accesses private decoder fields and is specific to this build.
