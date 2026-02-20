import 'package:flutter_test/flutter_test.dart';
import 'package:h2ko_game/core/services/streak_service.dart';
import 'package:h2ko_game/data/models/game_state.dart';
import 'package:h2ko_game/data/models/water_intake.dart';

WaterIntake _intake(DateTime day, int ml, {String userId = 'u'}) =>
    WaterIntake(id: '${day.toIso8601String()}_$ml', userId: userId, amountMl: ml, createdAt: day);

DateTime _day(int year, int month, int day, [int hour = 12]) =>
    DateTime(year, month, day, hour);

void main() {
  const goal = 2000;
  const userId = 'test-user';

  GameState _state({
    int streak = 0,
    int bestStreak = 0,
    int freezes = 0,
    DateTime? lastCompleted,
    List<DateTime>? freezeDates,
    int lastFreezeAwarded = 0,
  }) =>
      GameState(
        userId: userId,
        currentStreak: streak,
        bestStreak: bestStreak,
        freezesAvailable: freezes,
        lastCompletedDate: lastCompleted,
        freezeUsedDates: freezeDates ?? [],
        lastFreezeAwardedAt: lastFreezeAwarded,
      );

  group('StreakService.recalculate', () {
    test('returns 0 streak when no intakes', () {
      final result = StreakService.recalculate(
        allIntakes: [], dailyGoalMl: goal, current: _state(), now: _day(2026, 2, 20),
      );
      expect(result.currentStreak, 0);
      expect(result.todayCompleted, false);
    });

    test('returns 1 when today is completed', () {
      final now = _day(2026, 2, 20);
      final result = StreakService.recalculate(
        allIntakes: [_intake(now, 2000)], dailyGoalMl: goal, current: _state(), now: now,
      );
      expect(result.currentStreak, 1);
      expect(result.todayCompleted, true);
    });

    test('counts consecutive days', () {
      final now = _day(2026, 2, 20);
      final result = StreakService.recalculate(
        allIntakes: [
          _intake(_day(2026, 2, 18), 2500),
          _intake(_day(2026, 2, 19), 2000),
          _intake(now, 2100),
        ],
        dailyGoalMl: goal, current: _state(), now: now,
      );
      expect(result.currentStreak, 3);
    });

    test('streak breaks on missed day', () {
      final now = _day(2026, 2, 20);
      final result = StreakService.recalculate(
        allIntakes: [
          _intake(_day(2026, 2, 17), 2500),
          _intake(_day(2026, 2, 19), 2000),
          _intake(now, 2100),
        ],
        dailyGoalMl: goal, current: _state(), now: now,
      );
      expect(result.currentStreak, 2);
    });

    test('auto-freezes yesterday when streak alive and freeze available', () {
      final now = _day(2026, 2, 20);
      final result = StreakService.recalculate(
        allIntakes: [
          _intake(_day(2026, 2, 18), 2500),
          _intake(_day(2026, 2, 19, 8), 500),
          _intake(now, 2000),
        ],
        dailyGoalMl: goal,
        current: _state(streak: 1, freezes: 1, lastCompleted: _day(2026, 2, 18)),
        now: now,
      );
      expect(result.freezeUsedDates.length, 1);
      expect(result.freezesAvailable, 0);
      expect(result.currentStreak, 3);
    });

    test('awards freeze at streak 7', () {
      final now = _day(2026, 2, 20);
      final intakes = List.generate(7, (i) => _intake(_day(2026, 2, 20 - i), 2500));
      final result = StreakService.recalculate(
        allIntakes: intakes, dailyGoalMl: goal, current: _state(), now: now,
      );
      expect(result.currentStreak, 7);
      expect(result.freezesAvailable, 1);
    });

    test('updates bestStreak', () {
      final now = _day(2026, 2, 20);
      final result = StreakService.recalculate(
        allIntakes: [_intake(_day(2026, 2, 19), 2500), _intake(now, 2000)],
        dailyGoalMl: goal, current: _state(bestStreak: 1), now: now,
      );
      expect(result.bestStreak, 2);
    });
  });

  group('StreakService.useFreeze', () {
    test('decrements freeze count', () {
      final result = StreakService.useFreeze(current: _state(freezes: 2), date: _day(2026, 2, 19));
      expect(result.freezesAvailable, 1);
      expect(result.freezeUsedDates.length, 1);
    });

    test('no-op if no freezes available', () {
      final result = StreakService.useFreeze(current: _state(freezes: 0), date: _day(2026, 2, 19));
      expect(result.freezesAvailable, 0);
    });
  });
}
