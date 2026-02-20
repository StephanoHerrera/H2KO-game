import 'package:h2ko_game/core/constants/game_constants.dart';
import 'package:h2ko_game/data/models/game_state.dart';
import 'package:h2ko_game/data/models/water_intake.dart';

class StreakService {
  StreakService._();

  static GameState recalculate({
    required List<WaterIntake> allIntakes,
    required int dailyGoalMl,
    required GameState current,
    required DateTime now,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    final todayTotal = _dayTotal(allIntakes, today);
    final todayCompleted = todayTotal >= dailyGoalMl;

    final yesterdayTotal = _dayTotal(allIntakes, yesterday);
    final yesterdayCompleted = yesterdayTotal >= dailyGoalMl;

    var freezesAvailable = current.freezesAvailable;
    var freezeUsedDates = List<DateTime>.from(current.freezeUsedDates);
    var lastFreezeAwardedAt = current.lastFreezeAwardedAt;

    final yesterdayFrozen = _isDayFrozen(freezeUsedDates, yesterday);

    if (!yesterdayCompleted &&
        !yesterdayFrozen &&
        freezesAvailable > 0 &&
        current.currentStreak > 0) {
      final lastCompleted = current.lastCompletedDate;
      if (lastCompleted != null) {
        final lastCompletedDay = DateTime(
          lastCompleted.year, lastCompleted.month, lastCompleted.day,
        );
        final dayBeforeYesterday = yesterday.subtract(const Duration(days: 1));
        if (lastCompletedDay == dayBeforeYesterday ||
            lastCompletedDay == yesterday ||
            _isDayFrozen(freezeUsedDates, dayBeforeYesterday)) {
          freezesAvailable--;
          freezeUsedDates.add(yesterday);
        }
      }
    }

    int streak = 0;
    if (todayCompleted) streak++;

    var checkDate = yesterday;
    while (true) {
      final dayTotal = _dayTotal(allIntakes, checkDate);
      final dayCompleted = dayTotal >= dailyGoalMl;
      final dayFrozen = _isDayFrozen(freezeUsedDates, checkDate);
      if (dayCompleted || dayFrozen) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }

    DateTime? lastCompletedDate = current.lastCompletedDate;
    if (todayCompleted) lastCompletedDate = today;

    while (streak >= lastFreezeAwardedAt + GameConstants.freezeInterval &&
        freezesAvailable < GameConstants.maxFreezes) {
      lastFreezeAwardedAt += GameConstants.freezeInterval;
      freezesAvailable++;
    }

    final bestStreak = streak > current.bestStreak ? streak : current.bestStreak;

    return current.copyWith(
      currentStreak: streak,
      bestStreak: bestStreak,
      freezesAvailable: freezesAvailable,
      lastCompletedDate: lastCompletedDate,
      freezeUsedDates: freezeUsedDates,
      todayCompleted: todayCompleted,
      lastFreezeAwardedAt: lastFreezeAwardedAt,
    );
  }

  static GameState useFreeze({required GameState current, required DateTime date}) {
    if (current.freezesAvailable <= 0) return current;
    final day = DateTime(date.year, date.month, date.day);
    if (_isDayFrozen(current.freezeUsedDates, day)) return current;
    final newDates = List<DateTime>.from(current.freezeUsedDates)..add(day);
    return current.copyWith(
      freezesAvailable: current.freezesAvailable - 1,
      freezeUsedDates: newDates,
    );
  }

  static bool wasStreakSaved(GameState data) => data.freezeUsedDates.isNotEmpty;

  static bool isPersonalRecord(GameState previous, GameState current) =>
      current.currentStreak > previous.bestStreak && previous.bestStreak > 0;

  static bool isComeback(GameState previous, GameState current) =>
      previous.currentStreak == 0 && current.currentStreak >= 7;

  static int _dayTotal(List<WaterIntake> intakes, DateTime day) {
    final start = DateTime(day.year, day.month, day.day);
    final end = start.add(const Duration(days: 1));
    return intakes
        .where((i) => !i.createdAt.isBefore(start) && i.createdAt.isBefore(end))
        .fold(0, (sum, i) => sum + i.amountMl);
  }

  static bool _isDayFrozen(List<DateTime> freezeDates, DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    return freezeDates.any((f) {
      final fd = DateTime(f.year, f.month, f.day);
      return fd == d;
    });
  }
}
