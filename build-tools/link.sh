set -euo pipefail
mkdir -p link-only
# Link-only import libraries. The TV supplies all implementations at runtime.
for list in /fix/build-tools/imports/*.sym; do
    name=$(basename "$list" .sym)
    so=lib$name.so.0
    {
        sed 's/.*/void &(void){}/' "$list"
        if [[ $name != gstrtk* ]]; then
            # LG extends these standard GStreamer libraries. Keep their SONAMEs.
            arm-linux-nm -D --defined-only "sdk/arm-webos-linux-gnueabi/sysroot/usr/lib/$so" |
            awk '$3 != "_init" && $3 != "_fini" && $3 ~ /^[a-zA-Z_][a-zA-Z_0-9]*$/ {
                if ($2 == "T") print "void " $3 "(void){}"
                if ($2 == "B" || $2 == "D") print "int " $3 ";"
            }'
        fi
    } | arm-linux-gcc -shared -nostdlib -x c - -Wl,-soname,"$so" -o "link-only/$so"
done
printf 'void kadp_mem_mmap(void){}\nvoid pli_flushMemory(void){}\n' | arm-linux-gcc -shared -nostdlib -x c - -Wl,-soname,libkadaptor.so -o link-only/libkadaptor.so
arm-linux-gcc -shared -Wl,-soname,libgstomx.so,-z,defs,-z,relro,-z,now,--as-needed -o libgstomx.full.so obj/*.o \
    link-only/libgstvideo-1.0.so.0 -lgstbase-1.0 link-only/libgstreamer-1.0.so.0 \
    -lgobject-2.0 -lglib-2.0 link-only/libgstaudio-1.0.so.0 -lm -lgmodule-2.0 -lgstallocators-1.0 \
    link-only/libgstrtk{audio,utils,codec,dvo,dmaheap}-1.0.so.0 link-only/libkadaptor.so -lgcc -lgcc_s
arm-linux-strip --strip-unneeded -o libgstomx.so libgstomx.full.so
