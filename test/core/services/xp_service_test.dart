import 'package:flutter_test/flutter_test.dart';
import 'package:h2ko_game/core/services/xp_service.dart';
import 'package:h2ko_game/data/models/game_state.dart';

void main() {
  const userId = 'test-user';

  GameState _state({int xp = 0, int level = 1, int coins = 0, int streak = 0}) =>
      GameState(userId: userId, xp: xp, level: level, coins: coins, currentStreak: streak);

  group('XpService.awardIntakeXp', () {
    test('awards base XP for intake with no streak', () {
      final result = XpService.awardIntakeXp(_state());
      expect(result.xp, 10);
    });

    test('applies streak multiplier', () {
      final result = XpService.awardIntakeXp(_state(streak: 10));
      // multiplier = 1 + 10/10 = 2.0, so 10 * 2 = 20
      expect(result.xp, 20);
    });

    test('caps streak multiplier at 3x', () {
      final result = XpService.awardIntakeXp(_state(streak: 50));
      // multiplier capped at 3.0, so 10 * 3 = 30
      expect(result.xp, 30);
    });
  });

  group('XpService.awardDailyGoalXp', () {
    test('awards XP and coins for daily goal', () {
      final result = XpService.awardDailyGoalXp(_state());
      expect(result.xp, 50);
      expect(result.coins, 5);
    });

    test('applies streak multiplier to daily goal XP', () {
      final result = XpService.awardDailyGoalXp(_state(streak: 10));
      expect(result.xp, 100); // 50 * 2.0
      expect(result.coins, 5);
    });
  });

  group('XpService.awardMissionXp', () {
    test('awards mission XP and coins', () {
      final result = XpService.awardMissionXp(_state(), xpReward: 25, coinReward: 10);
      expect(result.xp, 25);
      expect(result.coins, 10);
    });
  });

  group('XpService.awardAchievementXp', () {
    test('awards achievement XP and coins', () {
      final result = XpService.awardAchievementXp(_state(), xpReward: 100, coinReward: 20);
      expect(result.xp, 100);
      expect(result.coins, 20);
    });
  });

  group('XpService level calculation', () {
    test('level 1 at 0 XP', () {
      final result = XpService.checkLevelUp(_state(xp: 0));
      expect(result.level, 1);
    });

    test('level 2 at 400 XP', () {
      final result = XpService.checkLevelUp(_state(xp: 400, level: 1));
      expect(result.level, 2);
    });

    test('awards coins on level up', () {
      final result = XpService.checkLevelUp(_state(xp: 400, level: 1, coins: 10));
      expect(result.level, 2);
      expect(result.coins, 60); // 10 + 50
    });

    test('no coins if already at correct level', () {
      final result = XpService.checkLevelUp(_state(xp: 400, level: 2, coins: 10));
      expect(result.coins, 10);
    });

    test('handles multiple level ups', () {
      // Level 3 requires 900 XP
      final result = XpService.checkLevelUp(_state(xp: 1000, level: 1, coins: 0));
      expect(result.level, 3);
      expect(result.coins, 100); // 50 * 2 level ups
    });
  });
}
