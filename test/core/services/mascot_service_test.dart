import 'package:flutter_test/flutter_test.dart';
import 'package:h2ko_game/core/services/mascot_service.dart';
import 'package:h2ko_game/data/models/mascot_visual_state.dart';
import 'package:h2ko_game/data/models/game_state.dart';
import 'package:h2ko_game/data/models/mascot_data.dart';

void main() {
  group('MascotService.calculateHydrationPercent', () {
    test('returns 0 with no intake', () {
      expect(MascotService.calculateHydrationPercent(0, 2000), 0);
    });

    test('returns 50 at half goal', () {
      expect(MascotService.calculateHydrationPercent(1000, 2000), 50);
    });

    test('caps at 100', () {
      expect(MascotService.calculateHydrationPercent(3000, 2000), 100);
    });

    test('returns 0 when goal is 0', () {
      expect(MascotService.calculateHydrationPercent(500, 0), 0);
    });
  });

  group('MascotService.calculateMood', () {
    test('sleeping at night', () {
      expect(
        MascotService.calculateMood(hydrationPercent: 80, streak: 5, hour: 23,
            goalCompletedToday: false, yesterdayCompleted: true),
        MascotMood.sleeping,
      );
    });

    test('celebrating when goal completed', () {
      expect(
        MascotService.calculateMood(hydrationPercent: 100, streak: 5, hour: 14,
            goalCompletedToday: true, yesterdayCompleted: true),
        MascotMood.celebrating,
      );
    });

    test('sad with no streak and missed yesterday', () {
      expect(
        MascotService.calculateMood(hydrationPercent: 0, streak: 0, hour: 10,
            goalCompletedToday: false, yesterdayCompleted: false),
        MascotMood.sad,
      );
    });

    test('happy at 50%+ hydration', () {
      expect(
        MascotService.calculateMood(hydrationPercent: 60, streak: 3, hour: 14,
            goalCompletedToday: false, yesterdayCompleted: true),
        MascotMood.happy,
      );
    });

    test('neutral at 25-49%', () {
      expect(
        MascotService.calculateMood(hydrationPercent: 30, streak: 3, hour: 14,
            goalCompletedToday: false, yesterdayCompleted: true),
        MascotMood.neutral,
      );
    });
  });

  group('MascotService.calculatePowerUps', () {
    test('empty with no streak', () {
      final result = MascotService.calculatePowerUps(streak: 0, unlockedAchievementIds: {}, goalCompletedToday: false);
      expect(result, isEmpty);
    });

    test('water_ripple at streak 3', () {
      final result = MascotService.calculatePowerUps(streak: 3, unlockedAchievementIds: {}, goalCompletedToday: false);
      expect(result, contains(MascotService.powerUpWaterRipple));
    });

    test('sparkle when goal completed', () {
      final result = MascotService.calculatePowerUps(streak: 0, unlockedAchievementIds: {}, goalCompletedToday: true);
      expect(result, contains(MascotService.powerUpSparkle));
    });
  });

  group('MascotService.calculatePowerLevel', () {
    test('level 1 at start', () {
      expect(MascotService.calculatePowerLevel(streak: 0, achievementCount: 0), 1);
    });

    test('level 5 at streak 30 with achievements', () {
      expect(MascotService.calculatePowerLevel(streak: 30, achievementCount: 5), 5);
    });
  });

  group('MascotService.recalculate', () {
    test('produces coherent state', () {
      final now = DateTime(2026, 2, 20, 14);
      final gameState = GameState(
        userId: 'u', currentStreak: 8, todayCompleted: true,
        lastCompletedDate: now,
      );
      final mascotData = MascotData(userId: 'u', skinId: 'default_blue');

      final result = MascotService.recalculate(
        todayTotal: 2500, dailyGoalMl: 2000,
        gameState: gameState, mascotData: mascotData,
        unlockedAchievementIds: {'early_bird'}, now: now,
      );

      expect(result.hydrationPercent, 100);
      expect(result.mood, MascotMood.celebrating);
      expect(result.skinId, 'default_blue');
    });
  });
}
