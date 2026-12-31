#define USE_OMX_TARGET_RTK 1
#define HAVE_VP8 1
#define HAVE_HEVC 1
#define HAVE_COMPONENT_EXT 1
#define HAVE_CORE_EXT 1
#define HAVE_INDEX_EXT 1
#define HAVE_VIDEO_EXT 1
#define HAVE_IMAGE_EXT 1
#define VERSION "1.18.2"
#define PACKAGE "gst-omx"
#define GST_PACKAGE_NAME "GStreamer OpenMAX Plug-ins"
#define GST_PACKAGE_ORIGIN "Unknown package origin"
#define GST_LICENSE "LGPL"
#define GST_OMX_CONFIG_DIR "/usr/local/gstreamer/etc/xdg"
#define LIBDIR "/usr/lib"
#define GETTEXT_PACKAGE "gst-omx-1.0"
#define PACKAGE_VERSION VERSION
typedef struct _GstAudioDecoder GstAudioDecoder;
typedef struct _GstVideoDecoder GstVideoDecoder;
extern void gst_audio_decoder_set_use_decoded_timestamp(GstAudioDecoder *, int);
extern void gst_video_decoder_set_reverse_decode_keyframe(GstVideoDecoder *, int);
