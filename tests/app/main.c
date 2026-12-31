#include <stdio.h>
#include <stdlib.h>
int main(void) {
    const char *path = getenv("GST_PLUGIN_PATH_1_0");
    puts(path ? path : "(default)");
    return 0;
}
