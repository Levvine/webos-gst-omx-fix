#!/usr/bin/env bash
# Linux amd64. /w is a disposable workspace containing target inputs.
set -euo pipefail
cd /w
export PATH=/w/sdk/bin:$PATH
. /fix/target.conf
test ! -e obj
cp /fix/build-tools/{compile.sh,link.sh,config.h,sources} .
src=gstreamer/subprojects/gst-omx-rtk/omx/gstomxaudiodec.c
(cd gstreamer/subprojects/gst-omx-rtk && patch -F0 -p1 < /fix/patches/rtk-drop-frame.patch)
echo "98ef5e9f459ce1529a5a63846b3f3ac6395df2f021222a6e6e5b27cde22622e3  $src" | sha256sum -c -
xargs -P 4 -n 5 bash compile.sh < sources
bash link.sh
echo "$FIXED  libgstomx.so" | sha256sum -c -
bash compile.sh -I/w/gstreamer/subprojects/gst-omx-rtk/omx /fix/tests/dropcheck.c
arm-linux-gcc -o dropcheck -s obj/dropcheck.o -lgstaudio-1.0 -lgstbase-1.0 -lgstreamer-1.0 -lgobject-2.0 -lglib-2.0 -Wl,--allow-shlib-undefined
