# Crash analysis

Moonlight Lab crashed while streaming 5.1-channel Opus audio. The core dump traced the fault to the Realtek hardware audio decoder’s “drop frame for direct media” branch in `gstomxaudiodec.c`. The audio thread received `SIGSEGV` in GLib’s type check, called by `g_object_unref`. The return address was at offset `0x3d4b0` in the [stock plugin](../target.conf).

## Why the decoder dropped a frame

During normal playback in direct-media mode, the decoder drops an incoming frame if more than 10 frames are still awaiting output. If playback stalls because of network jitter, contention for TV resources, or a debugger pause, the burst of audio that follows can push the decoder past that threshold and trigger the bug.

The dump showed 11 frames outstanding. A separate upstream queue held 260 ms of audio in 52 buffers whose submission timestamps spanned just 3 ms.

## Why the drop crashed

The stock decoder took this path before acquiring its own reference to the input buffer.

```c
gst_audio_decoder_finish_frame (decoder, NULL, -1);
gst_object_unref (inbuf);
```

The first call tells GStreamer to consume the pending input without producing output. It can invalidate `inbuf`. The second call then treats that borrowed `GstBuffer` as a `GObject`, triggering the type check where the crash occurred. Substituting `gst_buffer_unref` would still release a reference the decoder never acquired.

The [two-line patch](../patches/rtk-drop-frame.patch) removes the extra release here and in the compile-time “drop all” debug path. GStreamer still releases the input buffer, and frame-drop timing stays unchanged. The [regression test](../tests/dropcheck.c) forced 1,000 direct-media drops on the TV and observed all 1,000 buffers being freed.
