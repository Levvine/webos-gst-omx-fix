set -e
S=/w/sdk/arm-webos-linux-gnueabi/sysroot/usr
P=/w/gstreamer/subprojects
O=$P/omx-il-rtk/include
mkdir -p obj
cd obj
arm-linux-gcc -O2 -funwind-tables -D_FILE_OFFSET_BITS=64 -DGLIB_VERSION_MIN_REQUIRED=GLIB_VERSION_2_72 -DGLIB_VERSION_MAX_ALLOWED=GLIB_VERSION_2_72 -g -fPIC -mthumb -DHAVE_CONFIG_H -I/w -I$P/gstreamer -I$S/include/gstreamer-1.0 -I$S/include/glib-2.0 -I$S/lib/glib-2.0/include -I$P/gst-plugins-rtk/gst-libs -I$O/openmax -I$O/omx/vdec -I/fix/build-tools/imports -c "$@"
