#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

/// Procedural pixel art rendered with PXCanvas.
@interface PXArt : NSObject

/// 256x164 dithered dusk landscape: mountains, sun, water reflections.
+ (NSImage *)wallpaperImage NS_SWIFT_NAME(wallpaper());

/// 16x16 icons: zazen, sutra, koan, fish, karma, sand, about.
+ (NSImage *)icon:(NSString *)name;

/// 61x61 sand mandala. `erosion` from 0.0 (whole) to 1.0 (swept away).
+ (NSImage *)sandMandalaImageWithErosion:(double)erosion NS_SWIFT_NAME(sandMandala(erosion:));

@end

NS_ASSUME_NONNULL_END
