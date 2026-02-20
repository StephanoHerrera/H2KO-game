import 'package:h2ko_game/data/models/mascot_visual_state.dart';
import 'package:h2ko_game/data/models/game_state.dart';
import 'package:h2ko_game/data/models/mascot_data.dart';

class MascotService {
  MascotService._();

  static const String powerUpWaterRipple = 'water_ripple';
  static const String powerUpWaterCrown = 'water_crown';
  static const String powerUpGoldenAura = 'golden_aura';
  static const String powerUpSparkle = 'sparkle';
  static const String powerUpSunriseBadge = 'sunrise_badge';
  static const String powerUpMoonBadge = 'moon_badge';
  static const String powerUpGoldenDrop = 'golden_drop';

  static MascotVisualState recalculate({
    required int todayTotal,
    required int dailyGoalMl,
    required GameState gameState,
    required MascotData mascotData,
    required Set<String> unlockedAchievementIds,
    required DateTime now,
    DateTime? lastIntakeTime,
  }) {
    final hydration = calculateHydrationPercent(todayTotal, dailyGoalMl);
    final mood = calculateMood(
      hydrationPercent: hydration,
      streak: gameState.currentStreak,
      hour: now.hour,
      goalCompletedToday: gameState.todayCompleted,
      yesterdayCompleted: _wasYesterdayCompleted(gameState, now),
    );
    final powerUps = calculatePowerUps(
      streak: gameState.currentStreak,
      unlockedAchievementIds: unlockedAchievementIds,
      goalCompletedToday: gameState.todayCompleted,
    );
    final powerLevel = calculatePowerLevel(
      streak: gameState.currentStreak,
      achievementCount: unlockedAchievementIds.length,
    );

    return MascotVisualState(
      hydrationPercent: hydration,
      mood: mood,
      activePowerUps: powerUps,
      powerLevel: powerLevel,
      skinId: mascotData.skinId,
      hatId: mascotData.hatId,
      bgId: mascotData.bgId,
      effectId: mascotData.effectId,
    );
  }

  static int calculateHydrationPercent(int todayTotal, int dailyGoalMl) {
    if (dailyGoalMl <= 0) return 0;
    return ((todayTotal / dailyGoalMl) * 100).round().clamp(0, 100);
  }

  static MascotMood calculateMood({
    required int hydrationPercent,
    required int streak,
    required int hour,
    required bool goalCompletedToday,
    required bool yesterdayCompleted,
  }) {
    if (hour >= 23 || hour < 6) return MascotMood.sleeping;
    if (goalCompletedToday) return MascotMood.celebrating;
    if (!yesterdayCompleted && streak == 0) return MascotMood.sad;
    if (hour >= 20 && hydrationPercent < 50) return MascotMood.worried;
    if (hydrationPercent >= 50) return MascotMood.happy;
    if (hydrationPercent >= 25) return MascotMood.neutral;
    return MascotMood.worried;
  }

  static List<String> calculatePowerUps({
    required int streak,
    required Set<String> unlockedAchievementIds,
    required bool goalCompletedToday,
  }) {
    final powerUps = <String>[];
    if (streak >= 3) powerUps.add(powerUpWaterRipple);
    if (streak >= 7) powerUps.add(powerUpWaterCrown);
    if (streak >= 30) powerUps.add(powerUpGoldenAura);
    if (goalCompletedToday) powerUps.add(powerUpSparkle);
    if (unlockedAchievementIds.contains('early_bird')) powerUps.add(powerUpSunriseBadge);
    if (unlockedAchievementIds.contains('night_owl')) powerUps.add(powerUpMoonBadge);
    if (unlockedAchievementIds.contains('golden_liter')) powerUps.add(powerUpGoldenDrop);
    return powerUps;
  }

  static int calculatePowerLevel({required int streak, required int achievementCount}) {
    int level = 1;
    if (streak >= 3) level++;
    if (streak >= 7) level++;
    if (streak >= 30) level++;
    if (achievementCount >= 5) level++;
    return level.clamp(1, 5);
  }

  static bool _wasYesterdayCompleted(GameState data, DateTime now) {
    if (data.lastCompletedDate == null) return false;
    final yesterday = DateTime(now.year, now.month, now.day)
        .subtract(const Duration(days: 1));
    final lastDay = DateTime(
      data.lastCompletedDate!.year,
      data.lastCompletedDate!.month,
      data.lastCompletedDate!.day,
    );
    if (lastDay == yesterday) return true;
    return data.freezeUsedDates.any((f) {
      final fd = DateTime(f.year, f.month, f.day);
      return fd == yesterday;
    });
  }
}
