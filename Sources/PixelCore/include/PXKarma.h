#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Persistent practice ledger stored in NSUserDefaults ("功德" is playful, not a score).
@interface PXKarmaStore : NSObject

@property (nonatomic, readonly) NSInteger merit;
@property (nonatomic, readonly) NSInteger zazenMinutes;
@property (nonatomic, readonly) NSInteger sutraCount;
@property (nonatomic, readonly) NSInteger koanCount;
@property (nonatomic, readonly) NSInteger bellCount;
@property (nonatomic, readonly) NSInteger todayBellCount;
/// Consecutive days with at least one recorded practice.
@property (nonatomic, readonly) NSInteger streakDays;
/// How many of today's four practices (zazen, sutra, charity, gratitude) are checked.
@property (nonatomic, readonly) NSInteger todayCompleted;

+ (instancetype)sharedStore NS_SWIFT_NAME(shared());

- (void)addMerit:(NSInteger)amount NS_SWIFT_NAME(addMerit(_:));
- (void)recordZazenMinutes:(NSInteger)minutes NS_SWIFT_NAME(recordZazen(minutes:));
- (void)recordSutra NS_SWIFT_NAME(recordSutra());
/// Returns YES the first time this koan is recorded; records merit and count once.
- (BOOL)recordKoan:(NSString *)identifier NS_SWIFT_NAME(recordKoan(_:));
- (void)recordBell NS_SWIFT_NAME(recordBell());
- (BOOL)isKoanSeen:(NSString *)identifier NS_SWIFT_NAME(isKoanSeen(_:));

- (BOOL)isCheckedPractice:(NSString *)practiceId NS_SWIFT_NAME(isChecked(_:));
- (void)setChecked:(BOOL)checked practiceId:(NSString *)practiceId NS_SWIFT_NAME(setChecked(_:practice:));

@end

NS_ASSUME_NONNULL_END
