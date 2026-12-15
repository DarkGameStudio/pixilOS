#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface PXWindow : NSObject
@property (nonatomic, copy) NSString *identifier;
@property (nonatomic, copy) NSString *appIdentifier;
@property (nonatomic, copy) NSString *title;
@property (nonatomic) double x;
@property (nonatomic) double y;
@property (nonatomic) NSInteger width;
@property (nonatomic) NSInteger height;
@property (nonatomic) NSInteger zOrder;
@end

@interface PXProcess : NSObject
@property (nonatomic, copy, readonly) NSString *identifier;
@property (nonatomic, copy, readonly) NSString *name;
@property (nonatomic, copy, readonly) NSString *latinName;
@property (nonatomic, copy, readonly) NSString *tagline;
@property (nonatomic, copy, readonly) NSString *iconName;
@end

/// The Pixel Zen OS kernel: process registry and a small stacking window manager.
/// Lives in Objective-C; the SwiftUI shell only observes and forwards intents.
@interface PXKernel : NSObject

@property (nonatomic, copy, readonly) NSArray<PXProcess *> *processes;
/// Open windows sorted by zOrder ascending (last = frontmost).
@property (nonatomic, copy, readonly) NSArray<PXWindow *> *openWindows;

+ (instancetype)sharedKernel NS_SWIFT_NAME(shared());

- (NSArray<NSString *> *)bootLog;

/// Opens the app's window, or focuses it if already open.
- (void)openApplication:(NSString *)appIdentifier NS_SWIFT_NAME(open(_:));
- (void)closeWindow:(NSString *)windowIdentifier NS_SWIFT_NAME(closeWindow(_:));
- (void)focusWindow:(NSString *)windowIdentifier NS_SWIFT_NAME(focusWindow(_:));
- (void)moveWindow:(NSString *)windowIdentifier toX:(double)x y:(double)y NS_SWIFT_NAME(moveWindow(_:toX:y:));

@end

NS_ASSUME_NONNULL_END
