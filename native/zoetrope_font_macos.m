// Razor-thin macOS CoreText font measurement & alpha-mask rasterizer for zoetrope.sdr.
// Contains zero scene, layout, animation, or shape-drawing logic (all pure Sidra).
#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>
#import <CoreGraphics/CoreGraphics.h>
#import <CoreText/CoreText.h>
#include <math.h>
#include <pthread.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

static pthread_mutex_t g_font_mu = PTHREAD_MUTEX_INITIALIZER;
static NSMutableDictionary<NSString *, id> *g_font_cache = nil;

static NSFontWeight map_ns_weight(int32_t weight) {
    if (weight <= 250) return NSFontWeightUltraLight;
    if (weight <= 350) return NSFontWeightLight;
    if (weight <= 450) return NSFontWeightRegular;
    if (weight <= 550) return NSFontWeightMedium;
    if (weight <= 650) return NSFontWeightSemibold;
    if (weight <= 750) return NSFontWeightBold;
    if (weight <= 850) return NSFontWeightHeavy;
    return NSFontWeightBlack;
}

// family: 0 = Sans (SF Pro / System UI + PingFang SC fallback)
//         1 = Mono (SF Mono / Menlo)
//         2 = Display (SF Pro Display / System UI tight)
static CTFontRef get_cached_ctfont(int32_t family, double size, int32_t weight) {
    if (size < 4.0) size = 4.0;
    if (size > 512.0) size = 512.0;
    int32_t size10 = (int32_t)llround(size * 10.0);
    int32_t wBucket = ((weight + 50) / 100) * 100;
    if (wBucket < 100) wBucket = 100;
    if (wBucket > 900) wBucket = 900;

    pthread_mutex_lock(&g_font_mu);
    if (!g_font_cache) {
        g_font_cache = [[NSMutableDictionary alloc] init];
    }
    NSString *key = [NSString stringWithFormat:@"%d:%d:%d", family, size10, wBucket];
    id existing = g_font_cache[key];
    if (existing) {
        CTFontRef retained = (CTFontRef)CFRetain((__bridge CFTypeRef)existing);
        pthread_mutex_unlock(&g_font_mu);
        return retained;
    }

    NSFontWeight nsw = map_ns_weight(wBucket);
    NSFont *nsFont = nil;
    if (family == 1) {
        nsFont = [NSFont monospacedSystemFontOfSize:(CGFloat)size weight:nsw];
        if (!nsFont) {
            nsFont = [NSFont fontWithName:@"Menlo" size:(CGFloat)size];
        }
    } else {
        nsFont = [NSFont systemFontOfSize:(CGFloat)size weight:nsw];
    }
    if (!nsFont) {
        nsFont = [NSFont systemFontOfSize:(CGFloat)size];
    }
    CTFontRef ctFont = (CTFontRef)CFRetain((__bridge CTFontRef)nsFont);
    g_font_cache[key] = (__bridge id)ctFont;
    CTFontRef outFont = (CTFontRef)CFRetain(ctFont);
    CFRelease(ctFont);
    pthread_mutex_unlock(&g_font_mu);
    return outFont;
}

static CTLineRef create_ctline(const char *text, CTFontRef font, double tracking) {
    NSString *nsStr = [NSString stringWithUTF8String:text];
    if (!nsStr) {
        nsStr = [[NSString alloc] initWithBytes:text length:strlen(text) encoding:NSISOLatin1StringEncoding];
    }
    if (!nsStr) nsStr = @"";
    NSMutableDictionary *attrs = [NSMutableDictionary dictionaryWithCapacity:3];
    attrs[(__bridge id)kCTFontAttributeName] = (__bridge id)font;
    CGFloat white[2] = {1.0, 1.0};
    CGColorSpaceRef grayCs = CGColorSpaceCreateDeviceGray();
    CGColorRef whiteCol = CGColorCreate(grayCs, white);
    attrs[(__bridge id)kCTForegroundColorAttributeName] = (__bridge id)whiteCol;
    if (fabs(tracking) > 0.001) {
        attrs[(__bridge id)kCTKernAttributeName] = @(tracking);
    }
    NSAttributedString *as = [[NSAttributedString alloc] initWithString:nsStr attributes:attrs];
    CTLineRef line = CTLineCreateWithAttributedString((__bridge CFAttributedStringRef)as);
    CGColorRelease(whiteCol);
    CGColorSpaceRelease(grayCs);
    return line;
}

// Measure UTF-8 single-line text. Writes [width, ascent, descent] to out_metrics[0..2].
int32_t zoe_font_measure(
    const char *text, int32_t family, double size, int32_t weight, double tracking,
    double *out_metrics
) {
    if (!out_metrics) return -1;
    out_metrics[0] = 0.0;
    out_metrics[1] = size * 0.8;
    out_metrics[2] = size * 0.2;
    if (!text || text[0] == '\0') return 0;
    @autoreleasepool {
        CTFontRef font = get_cached_ctfont(family, size, weight);
        CTLineRef line = create_ctline(text, font, tracking);
        CGFloat ascent = 0.0, descent = 0.0, leading = 0.0;
        double w = CTLineGetTypographicBounds(line, &ascent, &descent, &leading);
        if (ascent < size * 0.72) ascent = size * 0.72;
        if (descent < size * 0.18) descent = size * 0.18;
        out_metrics[0] = w;
        out_metrics[1] = (double)ascent;
        out_metrics[2] = (double)descent;
        CFRelease(line);
        CFRelease(font);
    }
    return 0;
}

// Rasterize UTF-8 single-line text into an 8-bit grayscale alpha mask (0..255).
// Writes [bitmap_w, bitmap_h, pad_x, baseline_y_from_top] into out_meta[0..3].
// Caller must free returned pointer via zoe_font_free.
void *zoe_font_rasterize(
    const char *text, int32_t family, double size, int32_t weight, double tracking,
    int32_t *out_meta
) {
    if (!out_meta) return NULL;
    out_meta[0] = 0;
    out_meta[1] = 0;
    out_meta[2] = 0;
    out_meta[3] = 0;
    if (!text || text[0] == '\0') return NULL;

    void *result_buf = NULL;
    @autoreleasepool {
        CTFontRef font = get_cached_ctfont(family, size, weight);
        CTLineRef line = create_ctline(text, font, tracking);
        CGFloat ascent = 0.0, descent = 0.0, leading = 0.0;
        double adv = CTLineGetTypographicBounds(line, &ascent, &descent, &leading);
        CGRect imgBounds = CTLineGetBoundsWithOptions(line, kCTLineBoundsUseGlyphPathBounds);

        double minX = fmin(0.0, (double)imgBounds.origin.x);
        double maxX = fmax(adv, (double)(imgBounds.origin.x + imgBounds.size.width));
        double maxTop = fmax((double)ascent, (double)(imgBounds.origin.y + imgBounds.size.height));
        double maxBot = fmax((double)descent, (double)(-imgBounds.origin.y));

        int32_t pad = 2;
        int32_t leftPad = (int32_t)ceil(fmax(0.0, -minX)) + pad;
        int32_t bw = (int32_t)ceil(maxX - minX) + pad * 2;
        int32_t ascPx = (int32_t)ceil(maxTop) + pad;
        int32_t descPx = (int32_t)ceil(maxBot) + pad;
        int32_t bh = ascPx + descPx;

        if (bw < 1) bw = 1;
        if (bh < 1) bh = 1;
        if (bw > 8192) bw = 8192;
        if (bh > 2048) bh = 2048;

        size_t totalBytes = (size_t)bw * (size_t)bh;
        uint8_t *buf = (uint8_t *)calloc(totalBytes, 1);
        if (buf) {
            CGColorSpaceRef cs = CGColorSpaceCreateDeviceGray();
            CGContextRef cg = CGBitmapContextCreate(
                buf, (size_t)bw, (size_t)bh, 8, (size_t)bw, cs,
                (CGBitmapInfo)kCGImageAlphaNone
            );
            if (cg) {
                CGContextSetShouldAntialias(cg, true);
                CGContextSetAllowsAntialiasing(cg, true);
                CGContextSetShouldSmoothFonts(cg, false);
                CGContextSetAllowsFontSubpixelPositioning(cg, true);
                CGContextSetShouldSubpixelPositionFonts(cg, true);
                CGContextSetAllowsFontSubpixelQuantization(cg, true);
                CGContextSetShouldSubpixelQuantizeFonts(cg, true);
                // CoreGraphics bitmap origin is bottom-left; baseline sits at y = descPx.
                CGContextSetTextPosition(cg, (CGFloat)leftPad, (CGFloat)descPx);
                CTLineDraw(line, cg);
                CGContextRelease(cg);

                out_meta[0] = bw;
                out_meta[1] = bh;
                out_meta[2] = leftPad;
                out_meta[3] = ascPx;
                result_buf = buf;
            } else {
                free(buf);
            }
            CGColorSpaceRelease(cs);
        }

        CFRelease(line);
        CFRelease(font);
    }
    return result_buf;
}

void zoe_font_free(void *ptr) {
    if (ptr) free(ptr);
}
