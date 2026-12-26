// Minimal portable font fallback stub for non-macOS builds.
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

int32_t zoe_font_measure(
    const char *text, int32_t family, double size, int32_t weight, double tracking,
    double *out_metrics
) {
    (void)weight;
    if (!out_metrics) return -1;
    size_t n = text ? strlen(text) : 0;
    double advFactor = (family == 1) ? 0.60 : 0.56;
    out_metrics[0] = (double)n * (size * advFactor + tracking);
    out_metrics[1] = size * 0.80;
    out_metrics[2] = size * 0.22;
    return 0;
}

void *zoe_font_rasterize(
    const char *text, int32_t family, double size, int32_t weight, double tracking,
    int32_t *out_meta
) {
    (void)text; (void)family; (void)size; (void)weight; (void)tracking;
    if (out_meta) {
        out_meta[0] = 0;
        out_meta[1] = 0;
        out_meta[2] = 0;
        out_meta[3] = 0;
    }
    return NULL;
}

void zoe_font_free(void *ptr) {
    if (ptr) free(ptr);
}
