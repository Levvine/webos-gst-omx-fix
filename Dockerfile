FROM ubuntu:24.04 AS build
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl jq patch file
WORKDIR /w
RUN curl -fsSL --retry 3 https://github.com/openlgtv/buildroot-nc4/releases/download/webos-a38c582/arm-webos-linux-gnueabi_sdk-buildroot-x86_64.tar.gz -o sdk.gz && \
    echo "04ad3311b48b4557a7002aef56ae2e167478e8e129f37daac04649bddf813616  sdk.gz" | sha256sum -c - && \
    mkdir sdk && tar xzf sdk.gz -C sdk --strip-components=1 && rm sdk.gz
RUN curl -fsS --connect-timeout 15 --max-time 150 --retry 2 --retry-all-errors https://opensource.lge.com/download/releaseFileDownloadUrl \
      -d 'osSeq=512162&fileType=Op&fileIdx=3&modelName=85QNED91AUA' -o release.json && \
    curl -fsSL --connect-timeout 15 --max-time 150 --retry 2 --retry-all-errors --proto '=https' "$(jq -er '.data' release.json)" -o soc.gz && \
    echo "c88b16b2d6a7b0177a93b7997d9a121d20cf16d2d2e62e1dffc1e0b3e6e0d56a  soc.gz" | sha256sum -c - && \
    tar xOf soc.gz soc_HP/gstreamer-624.ptl4tv.2.tar.gz_v2 > gst.gz && \
    tar xzf gst.gz && rm soc.gz gst.gz release.json
COPY build-tools /fix/build-tools
COPY patches /fix/patches
COPY target.conf /fix/
COPY tests/dropcheck.c /fix/tests/
RUN --network=none bash /fix/build-tools/build.sh
FROM scratch
COPY --from=build /w/libgstomx.so /w/dropcheck /
