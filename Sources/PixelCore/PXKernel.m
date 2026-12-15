#import "PXKernel.h"
#import <math.h>

static const double kPXDesktopWidth = 1024.0;
static const double kPXDesktopHeight = 652.0;

typedef struct {
    double x;
    double y;
    double w;
    double h;
} PXFrameSpec;

static PXFrameSpec PXFrameForApp(NSString *appId) {
    if ([appId isEqualToString:@"zazen"]) return (PXFrameSpec){ 64.0, 44.0, 360.0, 428.0};
    if ([appId isEqualToString:@"sutra"]) return (PXFrameSpec){108.0, 36.0, 480.0, 470.0};
    if ([appId isEqualToString:@"koan"])  return (PXFrameSpec){150.0, 44.0, 450.0, 456.0};
    if ([appId isEqualToString:@"fish"])  return (PXFrameSpec){230.0, 54.0, 360.0, 420.0};
    if ([appId isEqualToString:@"karma"]) return (PXFrameSpec){128.0, 46.0, 440.0, 466.0};
    if ([appId isEqualToString:@"sand"])  return (PXFrameSpec){238.0, 40.0, 408.0, 464.0};
    if ([appId isEqualToString:@"about"]) return (PXFrameSpec){160.0, 64.0, 430.0, 400.0};
    return (PXFrameSpec){160.0, 60.0, 380.0, 380.0};
}

@implementation PXWindow
@end

@implementation PXProcess

- (instancetype)initWithIdentifier:(NSString *)identifier
                              name:(NSString *)name
                         latinName:(NSString *)latinName
                           tagline:(NSString *)tagline
                          iconName:(NSString *)iconName {
    self = [super init];
    if (self) {
        _identifier = [identifier copy];
        _name = [name copy];
        _latinName = [latinName copy];
        _tagline = [tagline copy];
        _iconName = [iconName copy];
    }
    return self;
}

@end

@implementation PXKernel {
    NSMutableArray<PXWindow *> *_windows;
    NSArray<PXProcess *> *_processList;
    NSInteger _topZ;
    NSInteger _cascade;
}

+ (instancetype)sharedKernel {
    static PXKernel *kernel;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        kernel = [[PXKernel alloc] init];
    });
    return kernel;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _windows = [NSMutableArray array];
        _topZ = 0;
        _cascade = 0;
        _processList = @[
            [[PXProcess alloc] initWithIdentifier:@"zazen"
                                             name:@"禅坐"
                                        latinName:@"Zazen"
                                          tagline:@"观呼吸，知当下"
                                         iconName:@"zazen"],
            [[PXProcess alloc] initWithIdentifier:@"sutra"
                                             name:@"经藏"
                                        latinName:@"Sutra"
                                          tagline:@"般若心经，一字一莲花"
                                         iconName:@"sutra"],
            [[PXProcess alloc] initWithIdentifier:@"koan"
                                             name:@"公案"
                                        latinName:@"Koan"
                                          tagline:@"不立文字，直指人心"
                                         iconName:@"koan"],
            [[PXProcess alloc] initWithIdentifier:@"fish"
                                             name:@"木鱼"
                                        latinName:@"Muyu"
                                          tagline:@"一敲一功德，敲醒梦中人"
                                         iconName:@"fish"],
            [[PXProcess alloc] initWithIdentifier:@"karma"
                                             name:@"日课"
                                        latinName:@"Karma"
                                          tagline:@"众善奉行，自净其意"
                                         iconName:@"karma"],
            [[PXProcess alloc] initWithIdentifier:@"sand"
                                             name:@"沙坛城"
                                        latinName:@"Mandala"
                                          tagline:@"成住坏空，一沙一世界"
                                         iconName:@"sand"],
            [[PXProcess alloc] initWithIdentifier:@"about"
                                             name:@"关于"
                                        latinName:@"About"
                                          tagline:@"诸行无常，是生灭法"
                                         iconName:@"about"]
        ];
    }
    return self;
}

- (NSArray<PXProcess *> *)processes {
    return _processList;
}

- (NSArray<PXWindow *> *)openWindows {
    return [_windows sortedArrayUsingComparator:^NSComparisonResult(PXWindow *a, PXWindow *b) {
        if (a.zOrder < b.zOrder) return NSOrderedAscending;
        if (a.zOrder > b.zOrder) return NSOrderedDescending;
        return NSOrderedSame;
    }];
}

- (PXProcess *)processWithIdentifier:(NSString *)identifier {
    for (PXProcess *p in _processList) {
        if ([p.identifier isEqualToString:identifier]) return p;
    }
    return nil;
}

- (NSArray<NSString *> *)bootLog {
    return @[
        @"[PXKernel] 像素禅 OS 内核 PXKernel（Objective-C）启动",
        @"[PXKernel] 挂载无常文件系统 /impermanence ................ ok",
        @"[PXKernel] 自检五蕴驱动：色 · 受 · 想 · 行 · 识 ............ ok",
        @"[PXKernel] 启动慈悲调度器，一切进程平等运行 ................ ok",
        @"[PXKernel] 载入像素渲染器 PXCanvas：一花一世界，一像素一净土",
        @"[PXKernel] 注册进程：禅坐 经藏 公案 木鱼 日课 沙坛城 关于",
        @"[PXKernel] 诸行无常，是生灭法；生灭灭已，寂灭为乐。",
        @"[PXKernel] 启动完成。欢迎回到当下。"
    ];
}

- (void)openApplication:(NSString *)appIdentifier {
    for (PXWindow *w in _windows) {
        if ([w.appIdentifier isEqualToString:appIdentifier]) {
            [self focusWindow:w.identifier];
            return;
        }
    }
    PXProcess *proc = [self processWithIdentifier:appIdentifier];
    if (!proc) return;

    if (_windows.count == 0) {
        _cascade = 0;
    }

    PXFrameSpec f = PXFrameForApp(appIdentifier);
    PXWindow *win = [[PXWindow alloc] init];
    win.identifier = [@"win." stringByAppendingString:appIdentifier];
    win.appIdentifier = appIdentifier;
    win.title = proc.name;
    win.width = (NSInteger)f.w;
    win.height = (NSInteger)f.h;

    double off = (double)((_cascade % 5) * 18);
    double x = f.x + off;
    double y = f.y + off * 0.6;
    double maxX = kPXDesktopWidth - f.w;
    if (maxX < 0.0) maxX = 0.0;
    double maxY = kPXDesktopHeight - 48.0;
    if (maxY < 0.0) maxY = 0.0;
    win.x = fmin(fmax(x, 0.0), maxX);
    win.y = fmin(fmax(y, 0.0), maxY);
    win.zOrder = ++_topZ;

    _cascade += 1;
    [_windows addObject:win];
}

- (void)focusWindow:(NSString *)windowIdentifier {
    PXWindow *target = nil;
    for (PXWindow *w in _windows) {
        if ([w.identifier isEqualToString:windowIdentifier]) {
            target = w;
            break;
        }
    }
    if (!target) return;
    if (target.zOrder >= _topZ) return;
    target.zOrder = ++_topZ;
}

- (void)closeWindow:(NSString *)windowIdentifier {
    PXWindow *target = nil;
    for (PXWindow *w in _windows) {
        if ([w.identifier isEqualToString:windowIdentifier]) {
            target = w;
            break;
        }
    }
    if (target) {
        [_windows removeObject:target];
    }
}

- (void)moveWindow:(NSString *)windowIdentifier toX:(double)x y:(double)y {
    for (PXWindow *w in _windows) {
        if ([w.identifier isEqualToString:windowIdentifier]) {
            double maxX = kPXDesktopWidth - (double)w.width;
            if (maxX < 0.0) maxX = 0.0;
            double maxY = kPXDesktopHeight - 48.0;
            if (maxY < 0.0) maxY = 0.0;
            w.x = fmin(fmax(x, 0.0), maxX);
            w.y = fmin(fmax(y, 0.0), maxY);
            return;
        }
    }
}

@end
