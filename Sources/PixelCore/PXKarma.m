#import "PXKarma.h"

static NSString * const kPXMeritKey = @"px.karma.merit";
static NSString * const kPXZazenKey = @"px.karma.zazenMinutes";
static NSString * const kPXSutraKey = @"px.karma.sutraCount";
static NSString * const kPXKoanKey = @"px.karma.koanCount";
static NSString * const kPXBellKey = @"px.karma.bellCount";
static NSString * const kPXSeenKoansKey = @"px.karma.seenKoans";
static NSString * const kPXLastDayKey = @"px.karma.lastDay";
static NSString * const kPXStreakKey = @"px.karma.streak";

static NSString *PXDayString(NSDate *date) {
    static NSDateFormatter *fmt;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        fmt = [[NSDateFormatter alloc] init];
        fmt.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
        fmt.dateFormat = @"yyyy-MM-dd";
    });
    return [fmt stringFromDate:date];
}

static NSString *PXTodayString(void) {
    return PXDayString([NSDate date]);
}

static NSString *PXCheckKey(NSString *practiceId) {
    return [NSString stringWithFormat:@"px.karma.checked.%@.%@", PXTodayString(), practiceId];
}

static NSString *PXBellDayKey(void) {
    return [NSString stringWithFormat:@"px.karma.bells.%@", PXTodayString()];
}

@implementation PXKarmaStore

+ (instancetype)sharedStore {
    static PXKarmaStore *store;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        store = [[PXKarmaStore alloc] init];
    });
    return store;
}

- (NSUserDefaults *)defaults {
    return [NSUserDefaults standardUserDefaults];
}

- (NSInteger)merit {
    return [[self defaults] integerForKey:kPXMeritKey];
}

- (NSInteger)zazenMinutes {
    return [[self defaults] integerForKey:kPXZazenKey];
}

- (NSInteger)sutraCount {
    return [[self defaults] integerForKey:kPXSutraKey];
}

- (NSInteger)koanCount {
    return [[self defaults] integerForKey:kPXKoanKey];
}

- (NSInteger)bellCount {
    return [[self defaults] integerForKey:kPXBellKey];
}

- (NSInteger)todayBellCount {
    return [[self defaults] integerForKey:PXBellDayKey()];
}

- (NSInteger)streakDays {
    NSUserDefaults *d = [self defaults];
    NSInteger streak = [d integerForKey:kPXStreakKey];
    NSString *last = [d stringForKey:kPXLastDayKey];
    if (last.length == 0 || streak <= 0) return 0;
    NSString *today = PXTodayString();
    if ([last isEqualToString:today]) return streak;
    NSDate *yesterday = [NSDate dateWithTimeIntervalSinceNow:-86400.0];
    if ([last isEqualToString:PXDayString(yesterday)]) return streak;
    return 0;
}

- (NSInteger)todayCompleted {
    NSInteger n = 0;
    NSArray<NSString *> *practices = @[@"zazen", @"sutra", @"charity", @"gratitude"];
    for (NSString *p in practices) {
        if ([self isCheckedPractice:p]) n += 1;
    }
    return n;
}

- (void)touchPracticeDay {
    NSUserDefaults *d = [self defaults];
    NSDate *now = [NSDate date];
    NSString *today = PXDayString(now);
    NSString *last = [d stringForKey:kPXLastDayKey];
    if ([last isEqualToString:today]) return;
    NSInteger streak = [d integerForKey:kPXStreakKey];
    NSString *yesterday = PXDayString([now dateByAddingTimeInterval:-86400.0]);
    if (last.length > 0 && [last isEqualToString:yesterday]) {
        streak += 1;
    } else {
        streak = 1;
    }
    [d setInteger:streak forKey:kPXStreakKey];
    [d setObject:today forKey:kPXLastDayKey];
}

- (void)addMerit:(NSInteger)amount {
    NSInteger m = self.merit + amount;
    if (m < 0) m = 0;
    [[self defaults] setInteger:m forKey:kPXMeritKey];
}

- (void)recordZazenMinutes:(NSInteger)minutes {
    if (minutes <= 0) return;
    NSUserDefaults *d = [self defaults];
    [d setInteger:[d integerForKey:kPXZazenKey] + minutes forKey:kPXZazenKey];
    [self addMerit:minutes * 2];
    [self touchPracticeDay];
}

- (void)recordSutra {
    NSUserDefaults *d = [self defaults];
    [d setInteger:[d integerForKey:kPXSutraKey] + 1 forKey:kPXSutraKey];
    [self addMerit:3];
    [self touchPracticeDay];
}

- (BOOL)isKoanSeen:(NSString *)identifier {
    NSArray *seen = [[self defaults] arrayForKey:kPXSeenKoansKey];
    return [seen containsObject:identifier];
}

- (BOOL)recordKoan:(NSString *)identifier {
    if ([self isKoanSeen:identifier]) return NO;
    NSArray *seen = [[self defaults] arrayForKey:kPXSeenKoansKey];
    if (!seen) seen = @[];
    NSMutableArray *updated = [seen mutableCopy];
    [updated addObject:identifier];
    NSUserDefaults *d = [self defaults];
    [d setObject:[updated copy] forKey:kPXSeenKoansKey];
    [d setInteger:[d integerForKey:kPXKoanKey] + 1 forKey:kPXKoanKey];
    [self addMerit:5];
    [self touchPracticeDay];
    return YES;
}

- (void)recordBell {
    NSUserDefaults *d = [self defaults];
    [d setInteger:[d integerForKey:kPXBellKey] + 1 forKey:kPXBellKey];
    NSString *dayKey = PXBellDayKey();
    [d setInteger:[d integerForKey:dayKey] + 1 forKey:dayKey];
    [self addMerit:1];
    [self touchPracticeDay];
}

- (BOOL)isCheckedPractice:(NSString *)practiceId {
    return [[self defaults] boolForKey:PXCheckKey(practiceId)];
}

- (void)setChecked:(BOOL)checked practiceId:(NSString *)practiceId {
    BOOL old = [self isCheckedPractice:practiceId];
    if (old == checked) return;
    [[self defaults] setBool:checked forKey:PXCheckKey(practiceId)];
    if (checked) {
        [self addMerit:10];
        [self touchPracticeDay];
    } else {
        [self addMerit:-10];
    }
}

@end
