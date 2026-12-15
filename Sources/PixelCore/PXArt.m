#import "PXArt.h"
#import "PXCanvas.h"
#import <math.h>

static const int kArtBayer[4][4] = {
    { 0,  8,  2, 10},
    {12,  4, 14,  6},
    { 3, 11,  1,  9},
    {15,  7, 13,  5}
};

static double PXArtHash01(uint32_t x, uint32_t y) {
    uint32_t h = x * 374761393u + y * 668265263u + 0x9E3779B9u;
    h = (h ^ (h >> 13)) * 1274126177u;
    h ^= (h >> 16);
    return (double)(h & 0xFFFFFFu) / (double)0xFFFFFFu;
}

static void PXArtRidge(PXCanvas *c, NSInteger w, NSInteger h,
                       double baseY, double amplitude,
                       double f1, double f2, double phase, uint32_t hex) {
    PXColor col = PXColorFromHex(hex);
    for (NSInteger x = 0; x < w; x++) {
        double v = 0.55 * sin((double)x * f1 + phase)
                 + 0.30 * sin((double)x * f2 + phase * 2.1)
                 + 0.15 * sin((double)x * f1 * 2.7 + phase * 0.7);
        double yTop = baseY - amplitude * v;
        NSInteger top = (NSInteger)llround(yTop);
        for (NSInteger y = MAX(0, top); y < h; y++) {
            [c setPixel:x y:y color:col];
        }
    }
}

// MARK: - Wallpaper

static NSImage *PXBuildWallpaper(void) {
    const NSInteger W = 256;
    const NSInteger H = 164;
    const NSInteger horizon = 118;
    const NSInteger sunX = 178;
    const NSInteger sunY = 58;

    PXCanvas *c = [[PXCanvas alloc] initWithWidth:W height:H];

    // Dithered dusk sky: deep indigo -> dusty rose -> pale gold.
    uint32_t skyHex[7] = {0x18213A, 0x2B3F5C, 0x5E6484, 0xB57A88, 0xE3A56E, 0xF4CE8B, 0xFBE6B4};
    for (NSInteger y = 0; y < horizon; y++) {
        double t = (double)y / (double)(horizon - 1);
        double s = t * 6.0;
        NSInteger idx = (NSInteger)floor(s);
        if (idx < 0) idx = 0;
        if (idx > 5) idx = 5;
        double f = s - (double)idx;
        if (f > 1.0) f = 1.0;
        PXColor a = PXColorFromHex(skyHex[idx]);
        PXColor b = PXColorFromHex(skyHex[idx + 1]);
        for (NSInteger x = 0; x < W; x++) {
            double th = (kArtBayer[y & 3][x & 3] + 0.5) / 16.0;
            [c setPixel:x y:y color:(f > th ? b : a)];
        }
    }

    // Stars in the upper sky.
    for (int i = 0; i < 46; i++) {
        NSInteger sx = (NSInteger)(PXArtHash01((uint32_t)i, 17u) * (double)W);
        NSInteger sy = (NSInteger)(PXArtHash01((uint32_t)i, 91u) * 60.0);
        double dxs = (double)(sx - sunX);
        double dys = (double)(sy - sunY);
        if (sqrt(dxs * dxs + dys * dys) < 27.0) continue;
        double bright = PXArtHash01((uint32_t)i, 33u);
        double tw = PXArtHash01((uint32_t)i, 57u);
        if (bright > 0.70) {
            [c setPixel:sx y:sy color:PXColorFromHex(0xF6E3B8)];
            if (bright > 0.93) {
                [c setPixel:sx - 1 y:sy color:PXColorFromHex(0x9AA5C0)];
                [c setPixel:sx + 1 y:sy color:PXColorFromHex(0x9AA5C0)];
            }
        } else if (tw > 0.42) {
            [c setPixel:sx y:sy color:PXColorFromHex(0xB9C2D6)];
        }
    }

    // Sun: bright core, warm rim and a dithered halo.
    for (NSInteger dy = -28; dy <= 28; dy++) {
        for (NSInteger dx = -28; dx <= 28; dx++) {
            NSInteger x = sunX + dx;
            NSInteger y = sunY + dy;
            if (x < 0 || y < 0 || x >= W || y >= horizon) continue;
            double d = sqrt((double)(dx * dx + dy * dy));
            if (d <= 12.0) {
                [c setPixel:x y:y color:PXColorFromHex(0xFDEBBE)];
            } else if (d <= 15.5) {
                [c setPixel:x y:y color:PXColorFromHex(0xF7D698)];
            } else if (d <= 25.5) {
                double amt = 1.0 - (d - 15.5) / 10.0;
                double th = (kArtBayer[y & 3][x & 3] + 0.5) / 16.0;
                if (th < amt * 0.55) {
                    [c setPixel:x y:y color:PXColorFromHex(0xF3C98C)];
                }
            }
        }
    }

    // Thin rose clouds near the horizon.
    for (int i = 0; i < 4; i++) {
        NSInteger cx0 = 8 + i * 58 + (NSInteger)(PXArtHash01((uint32_t)i, 7u) * 18.0);
        NSInteger cy = 82 + (i % 2) * 12 + (NSInteger)(PXArtHash01((uint32_t)i, 5u) * 5.0);
        NSInteger cw = 36 + i * 6;
        for (NSInteger dx = 0; dx < cw; dx++) {
            NSInteger x = cx0 + dx;
            if (x < 0 || x >= W) continue;
            double env = sin(M_PI * (double)dx / (double)cw);
            for (NSInteger dy = -2; dy <= 2; dy++) {
                NSInteger y = cy + dy;
                if (y < 0 || y >= horizon) continue;
                double dd = 1.0 - fabs((double)dy) / 2.7;
                double th = (kArtBayer[y & 3][x & 3] + 0.5) / 16.0;
                if (th < env * dd * 0.55) {
                    [c setPixel:x y:y color:PXColorFromHex(0xE7B6A0)];
                }
            }
        }
    }

    // Three mountain ridges, far to near.
    PXArtRidge(c, W, H, 99.0, 14.0, 0.042, 0.105, 1.2, 0x4B5A7A);
    PXArtRidge(c, W, H, 107.0, 11.0, 0.055, 0.130, 2.4, 0x32445F);
    PXArtRidge(c, W, H, 116.0, 9.0, 0.038, 0.095, 4.0, 0x1E2B3E);

    // Mist band along the horizon.
    for (NSInteger y = horizon; y < horizon + 8; y++) {
        double t = (double)(y - horizon) / 7.0;
        PXColor mist = PXColorFromHex(0xF0D6A6);
        PXColor cool = PXColorFromHex(0x8A8FA8);
        for (NSInteger x = 0; x < W; x++) {
            double th = (kArtBayer[y & 3][x & 3] + 0.5) / 16.0;
            [c setPixel:x y:y color:(t * 0.82 > th ? cool : mist)];
        }
    }

    // Water: warm reflection near the horizon cooling to deep indigo.
    const NSInteger waterTop = 126;
    uint32_t waterHex[5] = {0xE3B583, 0xC98C7C, 0x86798C, 0x3E4A63, 0x222E45};
    for (NSInteger y = waterTop; y < H; y++) {
        double t = (double)(y - waterTop) / (double)(H - 1 - waterTop);
        double s = t * 4.0;
        NSInteger idx = (NSInteger)floor(s);
        if (idx < 0) idx = 0;
        if (idx > 3) idx = 3;
        double f = s - (double)idx;
        if (f > 1.0) f = 1.0;
        PXColor a = PXColorFromHex(waterHex[idx]);
        PXColor b = PXColorFromHex(waterHex[idx + 1]);
        for (NSInteger x = 0; x < W; x++) {
            double th = (kArtBayer[y & 3][x & 3] + 0.5) / 16.0;
            [c setPixel:x y:y color:(f > th ? b : a)];
        }
    }

    // Broken sun reflection on the water.
    for (NSInteger y = waterTop + 2; y < H - 5; y += 2) {
        double depth = (double)(y - waterTop) / (double)(H - waterTop);
        double half = 13.0 * (1.0 - depth * 0.72);
        double jitter = (PXArtHash01((uint32_t)y, 77u) - 0.5) * 8.0;
        NSInteger x0 = sunX - (NSInteger)half + (NSInteger)jitter;
        NSInteger x1 = sunX + (NSInteger)half + (NSInteger)jitter;
        PXColor col = depth < 0.5 ? PXColorFromHex(0xFBE2AC) : PXColorFromHex(0xE9BE8A);
        for (NSInteger x = MAX(0, x0); x <= MIN(W - 1, x1); x++) {
            double th = (kArtBayer[y & 3][x & 3] + 0.5) / 16.0;
            if (th < 0.72) {
                [c setPixel:x y:y color:col];
            }
        }
    }

    // Scattered ripple highlights.
    for (int i = 0; i < 22; i++) {
        NSInteger ry = waterTop + 4 + (NSInteger)(PXArtHash01((uint32_t)i, 301u) * (double)(H - waterTop - 8));
        NSInteger rx = (NSInteger)(PXArtHash01((uint32_t)i, 17u) * (double)W);
        NSInteger len = 4 + (NSInteger)(PXArtHash01((uint32_t)i, 53u) * 12.0);
        PXColor col = (i % 3 == 0) ? PXColorFromHex(0x9AA5BC) : PXColorFromHex(0xF3D6A8);
        for (NSInteger x = rx; x < MIN(W, rx + len); x++) {
            [c setPixel:x y:ry color:col];
        }
    }

    return [c image];
}

// MARK: - Icons (16x16, transparent background)

static PXCanvas *PXIconCanvas(void) {
    return [[PXCanvas alloc] initWithWidth:16 height:16];
}

static PXCanvas *PXLotusCanvas(void) {
    PXCanvas *c = PXIconCanvas();
    NSArray<NSString *> *rows = @[
        @"......pppp......",
        @".....pPPPPp.....",
        @"....pPPwPPPp....",
        @"..p.pPPPPPPp.p..",
        @".pPpPPPPPPPPpPp.",
        @".pPPpPPPPPPpPPp.",
        @"..pPPPPPPPPPPp..",
        @"...pPPPwPPPPp...",
        @"....pPPPPPPp....",
        @"....pPPPPPPp....",
        @"...KkpPPPPpkK...",
        @"..KKkkppppppkk..",
        @".KKKKKkkkkKKKKK.",
        @"..KKKKkkkkKKKK..",
        @"...kkkkkkkkkk...",
        @"................"
    ];
    NSDictionary<NSString *, NSNumber *> *palette = @{
        @"p": @0xF3A6B4,
        @"P": @0xD46E88,
        @"w": @0xFFF3E2,
        @"k": @0x2F5240,
        @"K": @0x5E8C69
    };
    [c drawSpriteRows:rows palette:palette x:0 y:0];
    return c;
}

static PXCanvas *PXSutraCanvas(void) {
    PXCanvas *c = PXIconCanvas();
    PXColor wood = PXColorFromHex(0xB06A3E);
    PXColor woodDark = PXColorFromHex(0x7E4828);
    PXColor cap = PXColorFromHex(0x2A211C);
    PXColor paper = PXColorFromHex(0xF6E8C9);
    PXColor shade = PXColorFromHex(0xE2CEA4);
    PXColor ink = PXColorFromHex(0x241C16);

    // Rollers with dark caps.
    [c fillRectX:1 y:1 width:2 height:14 color:wood];
    [c fillRectX:13 y:1 width:2 height:14 color:wood];
    [c fillRectX:2 y:1 width:1 height:14 color:woodDark];
    [c fillRectX:13 y:1 width:1 height:14 color:woodDark];
    [c fillRectX:1 y:0 width:2 height:1 color:cap];
    [c fillRectX:13 y:0 width:2 height:1 color:cap];
    [c fillRectX:1 y:15 width:2 height:1 color:cap];
    [c fillRectX:13 y:15 width:2 height:1 color:cap];

    // Paper sheet.
    [c fillRectX:3 y:2 width:10 height:12 color:paper];
    [c fillRectX:3 y:2 width:10 height:1 color:shade];
    [c fillRectX:3 y:13 width:10 height:1 color:shade];

    // Ink lines.
    [c fillRectX:5 y:4 width:6 height:1 color:ink];
    [c fillRectX:4 y:6 width:7 height:1 color:ink];
    [c fillRectX:5 y:8 width:5 height:1 color:ink];
    [c fillRectX:4 y:10 width:7 height:1 color:ink];
    [c fillRectX:6 y:12 width:4 height:1 color:ink];
    return c;
}

static PXCanvas *PXKoanCanvas(void) {
    PXCanvas *c = PXIconCanvas();
    PXColor ink = PXColorFromHex(0x241C16);
    PXColor seal = PXColorFromHex(0xC54A33);
    double cx = 7.5;
    double cy = 8.0;
    for (NSInteger y = 0; y < 16; y++) {
        for (NSInteger x = 0; x < 16; x++) {
            double dx = (double)x - cx;
            double dy = (double)y - cy;
            double d = sqrt(dx * dx + dy * dy);
            if (d > 6.0 || d < 4.0) continue;
            double a = atan2(dy, dx);
            if (a < 0) a += 2.0 * M_PI;
            // Gap at the lower right of the enso.
            if (a > 0.55 && a < 1.05) continue;
            // Dry-brush flecks along the outer edge.
            if (d > 4.9 && PXArtHash01((uint32_t)x, (uint32_t)y) < 0.28) continue;
            [c setPixel:x y:y color:ink];
        }
    }
    // Small vermilion seal beside the gap.
    [c fillRectX:11 y:11 width:2 height:2 color:seal];
    return c;
}

static PXCanvas *PXFishCanvas(void) {
    PXCanvas *c = PXIconCanvas();
    PXColor ink = PXColorFromHex(0x241C16);
    PXColor wood = PXColorFromHex(0xBD7C3F);
    PXColor light = PXColorFromHex(0xE0A763);
    PXColor gold = PXColorFromHex(0xE3B04B);

    // Mallet behind the body.
    [c lineFromX:10 y:6 toX:13 y:3 color:ink];
    [c fillCircleAtX:13 y:3 radius:2.2 color:ink];
    [c fillCircleAtX:13 y:3 radius:1.2 color:gold];

    // Rounded wooden body.
    [c fillCircleAtX:7 y:9 radius:6.2 color:ink];
    [c fillCircleAtX:7 y:9 radius:5.2 color:wood];
    [c fillCircleAtX:5 y:7 radius:1.4 color:light];

    // Mouth slit.
    [c lineFromX:3 y:10 toX:10 y:12 color:ink];
    [c fillRectX:5 y:11 width:4 height:1 color:ink];
    [c setPixel:4 y:12 color:ink];
    return c;
}

static PXCanvas *PXKarmaCanvas(void) {
    PXCanvas *c = PXIconCanvas();
    PXColor ink = PXColorFromHex(0x241C16);
    PXColor wood = PXColorFromHex(0x9A6B43);
    PXColor gold = PXColorFromHex(0xE3B04B);
    PXColor red = PXColorFromHex(0xC54A33);
    double cx = 7.5;
    double cy = 7.5;
    double R = 5.0;
    for (int i = 0; i < 10; i++) {
        double a = -M_PI / 2.0 + (double)i * (2.0 * M_PI / 10.0);
        NSInteger bx = (NSInteger)llround(cx + R * cos(a));
        NSInteger by = (NSInteger)llround(cy + R * sin(a));
        PXColor bead = (i == 5) ? red : ((i % 2 == 0) ? gold : wood);
        [c fillCircleAtX:bx y:by radius:2.0 color:ink];
        [c fillCircleAtX:bx y:by radius:1.15 color:bead];
    }
    // Tassel under the guru bead.
    [c fillRectX:7 y:15 width:2 height:1 color:red];
    return c;
}

static PXCanvas *PXSandIconCanvas(void) {
    PXCanvas *c = PXIconCanvas();
    uint32_t ringHex[8] = {
        0xF7EEDB, 0xE3B04B, 0xD14B3C, 0x3E6A94,
        0x4F8A6B, 0xC66F86, 0xE3B04B, 0x241C16
    };
    double cx = 7.5;
    double cy = 7.5;
    for (NSInteger y = 0; y < 16; y++) {
        for (NSInteger x = 0; x < 16; x++) {
            double dx = (double)x - cx;
            double dy = (double)y - cy;
            double r = sqrt(dx * dx + dy * dy);
            if (r > 7.4) continue;
            NSInteger ring = (NSInteger)floor(r);
            if (ring < 0) ring = 0;
            if (ring > 7) ring = 7;
            // Alternate a few sectors for a woven, kaleidoscopic feel.
            double a = atan2(dy, dx);
            if (a < 0) a += 2.0 * M_PI;
            int sector = (int)(a / (M_PI / 4.0)) % 8;
            uint32_t hex = ringHex[ring];
            if ((ring == 3 || ring == 5) && (sector % 2 == 0)) {
                hex = (ring == 3) ? 0x4F8A6B : 0xE3B04B;
            }
            [c setPixel:x y:y color:PXColorFromHex(hex)];
        }
    }
    return c;
}

static PXCanvas *PXWheelCanvas(void) {
    PXCanvas *c = PXIconCanvas();
    PXColor ink = PXColorFromHex(0x241C16);
    PXColor gold = PXColorFromHex(0xE3B04B);
    PXColor red = PXColorFromHex(0xC54A33);

    [c fillCircleAtX:8 y:8 radius:7.2 color:ink];
    [c fillCircleAtX:8 y:8 radius:6.2 color:gold];
    [c eraseCircleAtX:8 y:8 radius:5.1];

    for (int i = 0; i < 8; i++) {
        double a = (double)i * M_PI / 4.0;
        NSInteger ex = (NSInteger)llround(8.0 + 5.1 * cos(a));
        NSInteger ey = (NSInteger)llround(8.0 + 5.1 * sin(a));
        [c lineFromX:8 y:8 toX:ex y:ey color:ink];
        NSInteger rx = (NSInteger)llround(8.0 + 5.65 * cos(a));
        NSInteger ry = (NSInteger)llround(8.0 + 5.65 * sin(a));
        [c setPixel:rx y:ry color:red];
    }

    [c fillCircleAtX:8 y:8 radius:2.3 color:ink];
    [c fillCircleAtX:8 y:8 radius:1.2 color:red];
    return c;
}

static NSImage *PXBuildIcon(NSString *name) {
    PXCanvas *c = nil;
    if ([name isEqualToString:@"sutra"]) c = PXSutraCanvas();
    else if ([name isEqualToString:@"koan"]) c = PXKoanCanvas();
    else if ([name isEqualToString:@"fish"]) c = PXFishCanvas();
    else if ([name isEqualToString:@"karma"]) c = PXKarmaCanvas();
    else if ([name isEqualToString:@"sand"]) c = PXSandIconCanvas();
    else if ([name isEqualToString:@"about"]) c = PXWheelCanvas();
    else c = PXLotusCanvas();
    return [c image];
}

// MARK: - Sand mandala

static NSImage *PXBuildMandala(double erosion) {
    const NSInteger S = 61;
    const double cx = 30.0;
    const double cy = 30.0;
    double e = fmin(fmax(erosion, 0.0), 1.0);

    PXColor ink = PXColorFromHex(0x2A211C);
    PXColor gold = PXColorFromHex(0xE3B04B);
    PXColor goldLight = PXColorFromHex(0xF3D488);
    PXColor red = PXColorFromHex(0xD14B3C);
    PXColor jade = PXColorFromHex(0x4F8A6B);
    PXColor lapis = PXColorFromHex(0x3E6A94);
    PXColor white = PXColorFromHex(0xF7EEDB);
    PXColor rose = PXColorFromHex(0xC66F86);

    PXCanvas *c = [[PXCanvas alloc] initWithWidth:S height:S];

    for (NSInteger y = 0; y < S; y++) {
        for (NSInteger x = 0; x < S; x++) {
            double dx = (double)x - cx;
            double dy = (double)y - cy;
            double r = sqrt(dx * dx + dy * dy);
            if (r > 29.6) continue;

            double a = atan2(dy, dx);
            if (a < 0) a += 2.0 * M_PI;
            int sector = (int)(a / (M_PI / 4.0)) % 8;
            double local = fmod(a, M_PI / 4.0) / (M_PI / 4.0);

            PXColor col = ink;
            BOOL hasColor = YES;

            if (r > 28.2) {
                // Speckled outer ring, broken into eight arcs.
                if ((sector % 2) == 0 && local > 0.18 && local < 0.82) {
                    col = (r > 29.0) ? ink : gold;
                } else {
                    hasColor = NO;
                }
            } else if (r > 25.6) {
                col = (sector % 2 == 0) ? red : gold;
            } else if (r > 24.6) {
                col = ink;
            } else if (r > 18.6) {
                // Outer lotus petals.
                double petal = sin((r - 18.6) / (24.6 - 18.6) * M_PI);
                BOOL inPetal = fabs(local - 0.5) < 0.12 + 0.30 * petal;
                if (inPetal) {
                    col = (sector % 2 == 0) ? white : rose;
                } else {
                    col = (sector % 2 == 0) ? jade : lapis;
                }
            } else if (r > 17.6) {
                col = ink;
            } else if (r > 11.2) {
                // Spoked wheel band.
                BOOL spoke = (local < 0.16 || local > 0.84);
                if (spoke) {
                    col = ink;
                } else if (r > 14.0 && r < 15.2) {
                    col = white;
                } else {
                    col = (sector % 2 == 0) ? gold : red;
                }
            } else if (r > 10.2) {
                col = ink;
            } else if (r > 4.4) {
                // Inner petal ring.
                double petal = sin((r - 4.4) / (10.2 - 4.4) * M_PI);
                BOOL inPetal = fabs(local - 0.5) < 0.10 + 0.32 * petal;
                col = inPetal ? rose : ((sector % 2 == 0) ? lapis : jade);
            } else {
                col = (r < 1.8) ? gold : white;
            }
            if (!hasColor) continue;

            // Deterministic, progressive erosion.
            double h = PXArtHash01((uint32_t)x, (uint32_t)y);
            if (h < e) continue;
            [c setPixel:x y:y color:col];
        }
    }

    // Wind-blown grains once erosion has begun.
    if (e > 0.02) {
        for (int i = 0; i < 70; i++) {
            double h1 = PXArtHash01((uint32_t)i, 9001u);
            double h2 = PXArtHash01((uint32_t)i, 4242u);
            double h3 = PXArtHash01((uint32_t)i, 777u);
            NSInteger gx = (NSInteger)(cx + (h1 - 0.5) * 72.0 + e * (10.0 + h3 * 14.0));
            NSInteger gy = (NSInteger)(cy + (h2 - 0.5) * 72.0 + e * (6.0 + h3 * 10.0));
            if (gx < 0 || gy < 0 || gx >= S || gy >= S) continue;
            double h4 = PXArtHash01((uint32_t)gx, (uint32_t)gy + 5150u);
            if (h4 < e * 0.8) {
                NSInteger pick = (int)(h3 * 5.0);
                PXColor gc = white;
                if (pick == 0) gc = white;
                else if (pick == 1) gc = gold;
                else if (pick == 2) gc = red;
                else if (pick == 3) gc = jade;
                else gc = goldLight;
                [c setPixel:gx y:gy color:gc];
            }
        }
    }

    return [c image];
}

@implementation PXArt

+ (NSImage *)wallpaperImage {
    static NSImage *cached;
    @synchronized (self) {
        if (!cached) {
            cached = PXBuildWallpaper();
        }
    }
    return cached;
}

+ (NSImage *)icon:(NSString *)name {
    static NSMutableDictionary<NSString *, NSImage *> *cache;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        cache = [NSMutableDictionary dictionary];
    });
    if (name.length == 0) name = @"zazen";
    @synchronized (cache) {
        NSImage *img = cache[name];
        if (!img) {
            img = PXBuildIcon(name);
            cache[name] = img;
        }
        return img;
    }
}

+ (NSImage *)sandMandalaImageWithErosion:(double)erosion {
    return PXBuildMandala(erosion);
}

@end
