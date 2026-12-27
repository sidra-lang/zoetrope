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
    double asciiAdv = (family == 1) ? 0.60 : 0.56;
    double width = 0.0;
    if (text) {
        const unsigned char *p = (const unsigned char *)text;
        while (*p) {
            unsigned char b = *p;
            if (b < 0x80) {
                width += size * asciiAdv + tracking;
                p += 1;
            } else if ((b & 0xE0) == 0xC0 && p[1]) {
                width += size * 0.60 + tracking;
                p += 2;
            } else if ((b & 0xF0) == 0xE0 && p[1] && p[2]) {
                width += size * 1.00 + tracking;
                p += 3;
            } else if ((b & 0xF8) == 0xF0 && p[1] && p[2] && p[3]) {
                width += size * 1.00 + tracking;
                p += 4;
            } else {
                p += 1;
            }
        }
    }
    out_metrics[0] = width;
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
