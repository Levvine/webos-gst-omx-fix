#include <glib.h>
#include <string.h>

static gboolean matches(const char *file, const char *expected) {
    g_autoptr(GMappedFile) map = g_mapped_file_new(file, FALSE, NULL);
    if (!map) return FALSE;
    g_autofree char *hash = g_compute_checksum_for_data(G_CHECKSUM_SHA256,
        (const guchar *)g_mapped_file_get_contents(map), g_mapped_file_get_length(map));
    return g_strcmp0(hash, expected) == 0;
}

// Run before main and gst_init. An unknown or already corrected OS wins.
__attribute__((constructor))
static void select_decoder(void) {
    if (!matches("/usr/lib/gstreamer-1.0/libgstomx.so", STOCK)) return;
    g_autofree char *exe = g_file_read_link("/proc/self/exe", NULL);
    if (!exe) return;
    g_autofree char *bin = g_path_get_dirname(exe);
    g_autofree char *dir = g_build_filename(bin, "..", "omx-fix", NULL);
    g_autofree char *file = g_build_filename(dir, "libgstomx.so", NULL);
    if (!matches(file, FIXED)) return;

    const char *old = g_getenv("GST_PLUGIN_PATH_1_0");
    if (!old) old = g_getenv("GST_PLUGIN_PATH");
    g_autofree char *path = old && *old ? g_strconcat(dir, ":", old, NULL) : g_strdup(dir);
    g_autofree char *registry = g_build_filename(g_get_user_cache_dir(),
        "gstreamer-1.0", "omx-fix-" FIXED ".bin", NULL);
    if (g_setenv("GST_REGISTRY_1_0", registry, TRUE) &&
        g_setenv("GST_REGISTRY_UPDATE", "yes", TRUE))
        g_setenv("GST_PLUGIN_PATH_1_0", path, TRUE);
}
