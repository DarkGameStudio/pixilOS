#import "PXChime.h"
#import <AppKit/AppKit.h>
#import <math.h>

@interface PXChime () <NSSoundDelegate>
@end

@implementation PXChime {
    NSData *_fishData;
    NSData *_bellData;
    NSMutableArray<NSSound *> *_active;
}

+ (instancetype)sharedChime {
    static PXChime *chime;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        chime = [[PXChime alloc] init];
    });
    return chime;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _active = [NSMutableArray array];
    }
    return self;
}

static NSData *PXBuildWAV(NSInteger sampleRate, const int16_t *samples, NSInteger count) {
    NSMutableData *out = [NSMutableData data];
    uint32_t riffSize = (uint32_t)(36 + count * 2);
    uint32_t fmtSize = 16;
    uint16_t format = 1;
    uint16_t channels = 1;
    uint32_t sr = (uint32_t)sampleRate;
    uint32_t byteRate = sr * 2;
    uint16_t blockAlign = 2;
    uint16_t bitsPerSample = 16;
    uint32_t dataSize = (uint32_t)(count * 2);

    [out appendBytes:"RIFF" length:4];
    [out appendBytes:&riffSize length:4];
    [out appendBytes:"WAVE" length:4];
    [out appendBytes:"fmt " length:4];
    [out appendBytes:&fmtSize length:4];
    [out appendBytes:&format length:2];
    [out appendBytes:&channels length:2];
    [out appendBytes:&sr length:4];
    [out appendBytes:&byteRate length:4];
    [out appendBytes:&blockAlign length:2];
    [out appendBytes:&bitsPerSample length:2];
    [out appendBytes:"data" length:4];
    [out appendBytes:&dataSize length:4];
    [out appendBytes:samples length:(NSUInteger)(count * 2)];
    return [out copy];
}

/// A short hollow "tok": downward-sweeping pitch with fast decay plus a noise click.
static NSData *PXMakeFishData(void) {
    NSInteger sr = 44100;
    NSInteger n = (NSInteger)(0.22 * (double)sr);
    int16_t *buf = calloc((size_t)n, sizeof(int16_t));
    uint32_t seed = 20240517u;
    for (NSInteger i = 0; i < n; i++) {
        double t = (double)i / (double)sr;
        double env = exp(-t * 26.0);
        // frequency f(t) = 260 + 170 * exp(-55 t); phase is its integral.
        double phase = 2.0 * M_PI * (260.0 * t + 170.0 * (1.0 - exp(-t * 55.0)) / 55.0);
        double tone = sin(phase) * 0.78 + sin(phase * 2.0) * 0.22;
        seed = seed * 1664525u + 1013904223u;
        double noise = ((double)((seed >> 8) & 0xFFFF) / 32768.0) - 1.0;
        double click = noise * exp(-t * 420.0) * 0.65;
        double v = (tone * env + click) * 0.52;
        if (v > 0.98) v = 0.98;
        if (v < -0.98) v = -0.98;
        buf[i] = (int16_t)lrint(v * 32767.0);
    }
    NSData *data = PXBuildWAV(sr, buf, n);
    free(buf);
    return data;
}

/// A temple bell: five inharmonic partials with independent decays.
static NSData *PXMakeBellData(void) {
    NSInteger sr = 44100;
    NSInteger n = (NSInteger)(3.2 * (double)sr);
    int16_t *buf = calloc((size_t)n, sizeof(int16_t));
    double base = 220.0;
    double mult[5] = {1.0, 2.01, 2.76, 4.07, 5.43};
    double amp[5] = {1.0, 0.5, 0.32, 0.2, 0.12};
    double dec[5] = {0.85, 1.3, 1.9, 2.6, 3.4};
    double norm = 0.0;
    for (int k = 0; k < 5; k++) norm += amp[k];
    double total = (double)n / (double)sr;
    for (NSInteger i = 0; i < n; i++) {
        double t = (double)i / (double)sr;
        double attack = t < 0.006 ? t / 0.006 : 1.0;
        double remaining = total - t;
        double tail = remaining < 0.25 ? remaining / 0.25 : 1.0;
        double v = 0.0;
        for (int k = 0; k < 5; k++) {
            v += amp[k] * exp(-t * dec[k]) * sin(2.0 * M_PI * base * mult[k] * t);
        }
        v = v / norm * 0.62 * attack * tail;
        buf[i] = (int16_t)lrint(v * 32767.0);
    }
    NSData *data = PXBuildWAV(sr, buf, n);
    free(buf);
    return data;
}

- (void)playData:(NSData *)data volume:(float)volume {
    if (!data) return;
    NSSound *sound = [[NSSound alloc] initWithData:data];
    if (!sound) return;
    sound.volume = volume;
    sound.delegate = self;
    [_active addObject:sound];
    if (![sound play]) {
        [_active removeObject:sound];
    }
}

- (void)playWoodenFish {
    if (!_fishData) _fishData = PXMakeFishData();
    [self playData:_fishData volume:0.75f];
}

- (void)playBell {
    if (!_bellData) _bellData = PXMakeBellData();
    [self playData:_bellData volume:0.6f];
}

- (void)sound:(NSSound *)sound didFinishPlaying:(BOOL)finished {
    [_active removeObject:sound];
}

@end
