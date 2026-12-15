#import "PXCanvas.h"
#import <math.h>

PXColor PXColorMake(uint8_t r, uint8_t g, uint8_t b, uint8_t a) {
    PXColor c;
    c.r = r;
    c.g = g;
    c.b = b;
    c.a = a;
    return c;
}

PXColor PXColorFromHex(uint32_t hex) {
    return PXColorMake((uint8_t)((hex >> 16) & 0xFF),
                       (uint8_t)((hex >> 8) & 0xFF),
                       (uint8_t)(hex & 0xFF),
                       0xFF);
}

static const int kPXBayer[4][4] = {
    { 0,  8,  2, 10},
    {12,  4, 14,  6},
    { 3, 11,  1,  9},
    {15,  7, 13,  5}
};

@implementation PXCanvas {
    NSMutableData *_buffer;
}

- (instancetype)initWithWidth:(NSInteger)width height:(NSInteger)height {
    self = [super init];
    if (self) {
        _width = MAX(1, width);
        _height = MAX(1, height);
        _buffer = [NSMutableData dataWithLength:(NSUInteger)(_width * _height * 4)];
    }
    return self;
}

- (uint8_t *)bytes {
    return (uint8_t *)_buffer.mutableBytes;
}

- (void)clear:(PXColor)color {
    uint8_t *p = [self bytes];
    NSInteger count = _width * _height;
    uint8_t pr = (uint8_t)((color.r * color.a) / 255);
    uint8_t pg = (uint8_t)((color.g * color.a) / 255);
    uint8_t pb = (uint8_t)((color.b * color.a) / 255);
    for (NSInteger i = 0; i < count; i++) {
        p[i * 4 + 0] = pr;
        p[i * 4 + 1] = pg;
        p[i * 4 + 2] = pb;
        p[i * 4 + 3] = color.a;
    }
}

- (void)setPixel:(NSInteger)x y:(NSInteger)y color:(PXColor)color {
    if (x < 0 || y < 0 || x >= _width || y >= _height) return;
    if (color.a == 0) return;
    uint8_t *p = [self bytes] + ((y * _width + x) * 4);
    if (color.a == 255) {
        p[0] = color.r;
        p[1] = color.g;
        p[2] = color.b;
        p[3] = 255;
        return;
    }
    NSInteger sa = color.a;
    NSInteger ia = 255 - sa;
    p[0] = (uint8_t)((color.r * sa + p[0] * ia) / 255);
    p[1] = (uint8_t)((color.g * sa + p[1] * ia) / 255);
    p[2] = (uint8_t)((color.b * sa + p[2] * ia) / 255);
    p[3] = (uint8_t)(sa + (p[3] * ia) / 255);
}

- (void)erasePixel:(NSInteger)x y:(NSInteger)y {
    if (x < 0 || y < 0 || x >= _width || y >= _height) return;
    uint8_t *p = [self bytes] + ((y * _width + x) * 4);
    p[0] = 0;
    p[1] = 0;
    p[2] = 0;
    p[3] = 0;
}

- (PXColor)pixelAtX:(NSInteger)x y:(NSInteger)y {
    if (x < 0 || y < 0 || x >= _width || y >= _height) return PXColorMake(0, 0, 0, 0);
    uint8_t *p = [self bytes] + ((y * _width + x) * 4);
    return PXColorMake(p[0], p[1], p[2], p[3]);
}

- (void)fillRectX:(NSInteger)x y:(NSInteger)y width:(NSInteger)w height:(NSInteger)h color:(PXColor)color {
    if (w <= 0 || h <= 0) return;
    NSInteger x0 = MAX(0, x);
    NSInteger y0 = MAX(0, y);
    NSInteger x1 = MIN(_width - 1, x + w - 1);
    NSInteger y1 = MIN(_height - 1, y + h - 1);
    for (NSInteger py = y0; py <= y1; py++) {
        for (NSInteger px = x0; px <= x1; px++) {
            [self setPixel:px y:py color:color];
        }
    }
}

- (void)strokeRectX:(NSInteger)x y:(NSInteger)y width:(NSInteger)w height:(NSInteger)h color:(PXColor)color {
    if (w <= 0 || h <= 0) return;
    [self fillRectX:x y:y width:w height:1 color:color];
    [self fillRectX:x y:y + h - 1 width:w height:1 color:color];
    [self fillRectX:x y:y width:1 height:h color:color];
    [self fillRectX:x + w - 1 y:y width:1 height:h color:color];
}

- (void)lineFromX:(NSInteger)x0 y:(NSInteger)y0 toX:(NSInteger)x1 y:(NSInteger)y1 color:(PXColor)color {
    NSInteger dx = labs(x1 - x0);
    NSInteger sx = x0 < x1 ? 1 : -1;
    NSInteger dy = -labs(y1 - y0);
    NSInteger sy = y0 < y1 ? 1 : -1;
    NSInteger err = dx + dy;
    for (;;) {
        [self setPixel:x0 y:y0 color:color];
        if (x0 == x1 && y0 == y1) break;
        NSInteger e2 = 2 * err;
        if (e2 >= dy) {
            err += dy;
            x0 += sx;
        }
        if (e2 <= dx) {
            err += dx;
            y0 += sy;
        }
    }
}

- (void)fillCircleAtX:(NSInteger)cx y:(NSInteger)cy radius:(double)radius color:(PXColor)color {
    NSInteger r = (NSInteger)ceil(radius);
    double r2 = radius * radius + 0.3;
    for (NSInteger dy = -r; dy <= r; dy++) {
        for (NSInteger dx = -r; dx <= r; dx++) {
            if ((double)(dx * dx + dy * dy) <= r2) {
                [self setPixel:cx + dx y:cy + dy color:color];
            }
        }
    }
}

- (void)ringCircleAtX:(NSInteger)cx y:(NSInteger)cy radius:(double)radius thickness:(double)thickness color:(PXColor)color {
    NSInteger r = (NSInteger)ceil(radius + 1.0);
    double outer = radius + 0.35;
    double inner = radius - thickness - 0.35;
    for (NSInteger dy = -r; dy <= r; dy++) {
        for (NSInteger dx = -r; dx <= r; dx++) {
            double d = sqrt((double)(dx * dx + dy * dy));
            if (d <= outer && d >= inner) {
                [self setPixel:cx + dx y:cy + dy color:color];
            }
        }
    }
}

- (void)eraseCircleAtX:(NSInteger)cx y:(NSInteger)cy radius:(double)radius {
    NSInteger r = (NSInteger)ceil(radius);
    double r2 = radius * radius + 0.3;
    for (NSInteger dy = -r; dy <= r; dy++) {
        for (NSInteger dx = -r; dx <= r; dx++) {
            if ((double)(dx * dx + dy * dy) <= r2) {
                [self erasePixel:cx + dx y:cy + dy];
            }
        }
    }
}

- (void)ditherRectX:(NSInteger)x y:(NSInteger)y width:(NSInteger)w height:(NSInteger)h colorA:(PXColor)a colorB:(PXColor)b amount:(double)amount {
    if (w <= 0 || h <= 0) return;
    for (NSInteger py = 0; py < h; py++) {
        for (NSInteger px = 0; px < w; px++) {
            double threshold = (kPXBayer[(y + py) & 3][(x + px) & 3] + 0.5) / 16.0;
            [self setPixel:x + px y:y + py color:(threshold < amount ? a : b)];
        }
    }
}

- (void)drawSpriteRows:(NSArray<NSString *> *)rows palette:(NSDictionary<NSString *, NSNumber *> *)palette x:(NSInteger)x y:(NSInteger)y {
    for (NSInteger r = 0; r < (NSInteger)rows.count; r++) {
        NSString *row = rows[r];
        NSUInteger len = row.length;
        for (NSUInteger c = 0; c < len; c++) {
            unichar ch = [row characterAtIndex:c];
            if (ch == '.' || ch == ' ') continue;
            NSString *key = [NSString stringWithCharacters:&ch length:1];
            NSNumber *hex = palette[key];
            if (!hex) continue;
            [self setPixel:x + (NSInteger)c y:y + r color:PXColorFromHex((uint32_t)hex.unsignedIntValue)];
        }
    }
}

- (void)blit:(PXCanvas *)other x:(NSInteger)x y:(NSInteger)y {
    if (!other) return;
    for (NSInteger py = 0; py < other.height; py++) {
        for (NSInteger px = 0; px < other.width; px++) {
            PXColor c = [other pixelAtX:px y:py];
            if (c.a > 0) {
                [self setPixel:x + px y:y + py color:c];
            }
        }
    }
}

- (NSImage *)image {
    CGDataProviderRef provider = CGDataProviderCreateWithCFData((__bridge CFDataRef)_buffer);
    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    CGImageRef cg = CGImageCreate((size_t)_width,
                                  (size_t)_height,
                                  8,
                                  32,
                                  (size_t)(_width * 4),
                                  space,
                                  kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big,
                                  provider,
                                  NULL,
                                  false,
                                  kCGRenderingIntentDefault);
    NSImage *img = [[NSImage alloc] initWithCGImage:cg size:NSMakeSize((CGFloat)_width, (CGFloat)_height)];
    CGImageRelease(cg);
    CGColorSpaceRelease(space);
    CGDataProviderRelease(provider);
    return img;
}

@end
