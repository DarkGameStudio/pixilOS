#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Synthesizes wooden-fish and temple-bell sounds in memory and plays them via NSSound.
@interface PXChime : NSObject

+ (instancetype)sharedChime NS_SWIFT_NAME(shared());

- (void)playWoodenFish;
- (void)playBell;

@end

NS_ASSUME_NONNULL_END
