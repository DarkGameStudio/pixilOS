#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

/// Straight-alpha RGBA color. Opaque colors are the common case; blending is
/// performed in premultiplied space inside the canvas buffer.
typedef struct {
    uint8_t r;
    uint8_t g;
    uint8_t b;
    uint8_t a;
} PXColor;

PXColor PXColorMake(uint8_t r, uint8_t g, uint8_t b, uint8_t a);
PXColor PXColorFromHex(uint32_t hex);

/// A tiny software rasterizer. Coordinates are in pixels; (0, 0) is the top-left.
@interface PXCanvas : NSObject

@property (nonatomic, readonly) NSInteger width;
@property (nonatomic, readonly) NSInteger height;

- (instancetype)initWithWidth:(NSInteger)width height:(NSInteger)height;

- (void)clear:(PXColor)color;
- (void)setPixel:(NSInteger)x y:(NSInteger)y color:(PXColor)color;
- (void)erasePixel:(NSInteger)x y:(NSInteger)y;
- (PXColor)pixelAtX:(NSInteger)x y:(NSInteger)y;

- (void)fillRectX:(NSInteger)x y:(NSInteger)y width:(NSInteger)w height:(NSInteger)h color:(PXColor)color;
- (void)strokeRectX:(NSInteger)x y:(NSInteger)y width:(NSInteger)w height:(NSInteger)h color:(PXColor)color;
- (void)lineFromX:(NSInteger)x0 y:(NSInteger)y0 toX:(NSInteger)x1 y:(NSInteger)y1 color:(PXColor)color;
- (void)fillCircleAtX:(NSInteger)cx y:(NSInteger)cy radius:(double)radius color:(PXColor)color;
- (void)ringCircleAtX:(NSInteger)cx y:(NSInteger)cy radius:(double)radius thickness:(double)thickness color:(PXColor)color;
- (void)eraseCircleAtX:(NSInteger)cx y:(NSInteger)cy radius:(double)radius;

/// Ordered (Bayer 4x4) dithering between colorB and colorA. `amount` is the
/// fraction of colorA, from 0.0 (all colorB) to 1.0 (all colorA).
- (void)ditherRectX:(NSInteger)x y:(NSInteger)y width:(NSInteger)w height:(NSInteger)h colorA:(PXColor)a colorB:(PXColor)b amount:(double)amount;

/// Draws ASCII pixel-art rows. '.' means transparent; every other character is
/// looked up in `palette` (single-character string -> NSNumber hex 0xRRGGBB).
- (void)drawSpriteRows:(NSArray<NSString *> *)rows palette:(NSDictionary<NSString *, NSNumber *> *)palette x:(NSInteger)x y:(NSInteger)y;
- (void)blit:(PXCanvas *)other x:(NSInteger)x y:(NSInteger)y;

/// Returns an NSImage whose point size equals the pixel size of the canvas.
- (NSImage *)image;

@end

NS_ASSUME_NONNULL_END
