import 'package:equatable/equatable.dart';

class GameState extends Equatable {
  final String userId;
  final int xp;
  final int level;
  final int coins;
  final int currentStreak;
  final int bestStreak;
  final int freezesAvailable;
  final DateTime? lastCompletedDate;
  final bool todayCompleted;
  final List<DateTime> freezeUsedDates;
  final int lastFreezeAwardedAt;

  const GameState({
    required this.userId,
    this.xp = 0,
    this.level = 1,
    this.coins = 0,
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.freezesAvailable = 0,
    this.lastCompletedDate,
    this.todayCompleted = false,
    this.freezeUsedDates = const [],
    this.lastFreezeAwardedAt = 0,
  });

  factory GameState.fromJson(Map<String, dynamic> json) {
    final freezeDates = (json['freeze_used_dates'] as List<dynamic>?)
            ?.map((d) => DateTime.parse(d.toString()))
            .toList() ??
        [];

    return GameState(
      userId: json['user_id'] as String,
      xp: json['xp'] as int? ?? 0,
      level: json['level'] as int? ?? 1,
      coins: json['coins'] as int? ?? 0,
      currentStreak: json['current_streak'] as int? ?? 0,
      bestStreak: json['best_streak'] as int? ?? 0,
      freezesAvailable: json['freezes_available'] as int? ?? 0,
      lastCompletedDate: json['last_completed_date'] != null
          ? DateTime.parse(json['last_completed_date'] as String)
          : null,
      todayCompleted: json['today_completed'] as bool? ?? false,
      freezeUsedDates: freezeDates,
      lastFreezeAwardedAt: json['last_freeze_awarded_at'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'xp': xp,
        'level': level,
        'coins': coins,
        'current_streak': currentStreak,
        'best_streak': bestStreak,
        'freezes_available': freezesAvailable,
        'last_completed_date': lastCompletedDate?.toIso8601String().split('T').first,
        'today_completed': todayCompleted,
        'freeze_used_dates':
            freezeUsedDates.map((d) => d.toIso8601String().split('T').first).toList(),
        'last_freeze_awarded_at': lastFreezeAwardedAt,
      };

  GameState copyWith({
    int? xp,
    int? level,
    int? coins,
    int? currentStreak,
    int? bestStreak,
    int? freezesAvailable,
    DateTime? lastCompletedDate,
    bool? todayCompleted,
    List<DateTime>? freezeUsedDates,
    int? lastFreezeAwardedAt,
  }) =>
      GameState(
        userId: userId,
        xp: xp ?? this.xp,
        level: level ?? this.level,
        coins: coins ?? this.coins,
        currentStreak: currentStreak ?? this.currentStreak,
        bestStreak: bestStreak ?? this.bestStreak,
        freezesAvailable: freezesAvailable ?? this.freezesAvailable,
        lastCompletedDate: lastCompletedDate ?? this.lastCompletedDate,
        todayCompleted: todayCompleted ?? this.todayCompleted,
        freezeUsedDates: freezeUsedDates ?? this.freezeUsedDates,
        lastFreezeAwardedAt: lastFreezeAwardedAt ?? this.lastFreezeAwardedAt,
      );

  @override
  List<Object?> get props => [
        userId, xp, level, coins, currentStreak, bestStreak,
        freezesAvailable, lastCompletedDate, todayCompleted,
        freezeUsedDates, lastFreezeAwardedAt,
      ];
}
