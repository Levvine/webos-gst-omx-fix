#!/bin/sh
# Install these files under a root-owned, non-user-writable directory.
set -eu
PATH=/usr/sbin:/usr/bin:/sbin:/bin
base=/var/lib/webos-gst-omx-fix
. "$base/target.conf"
target=/usr/lib/gstreamer-1.0/libgstomx.so
plugin=$base/libgstomx.so
lock=/run/webos-gst-omx-fix.lock
hash() {
    result=$(sha256sum "$1") || return 1
    printf '%s\n' "${result%% *}"
}
state() {
    [ -r /proc/self/mountinfo ] || { echo unavailable; return; }
    if awk -v path="$target" '$5 == path {seen++} END {exit !seen}' /proc/self/mountinfo; then
        if [ "$target" -ef "$plugin" ]; then echo active; else echo conflict; fi
    elif [ "$(hash "$target")" != "$STOCK" ]; then echo unsupported
    elif [ "$(hash "$plugin")" != "$FIXED" ]; then echo invalid
    else echo ready
    fi
}
case "${1:-}" in
    status) state; exit 0 ;;
    enable|disable) ;;
    *) echo "usage: $0 status|enable|disable" >&2; exit 2 ;;
esac
[ "$(id -u)" = 0 ] || exit 1
mkdir "$lock"
trap 'rmdir "$lock"' EXIT
case "$1:$(state)" in
    enable:ready)
        mount -o bind "$plugin" "$target"
        if [ "$(state)" != active ] || [ "$(hash "$target")" != "$FIXED" ]; then
            if [ "$target" -ef "$plugin" ]; then umount "$target"; fi
            exit 1
        fi ;;
    disable:active)
        umount "$target"
        [ "$(hash "$target")" = "$STOCK" ] ;;
    enable:active|disable:ready) ;;
    *) echo "Refusing operation in state $(state)" >&2; exit 1 ;;
esac
state
