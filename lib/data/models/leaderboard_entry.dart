import 'package:equatable/equatable.dart';

class LeaderboardEntry extends Equatable {
  final String userId;
  final String username;
  final String displayName;
  final int xp;
  final int level;
  final int currentStreak;
  final int weeklyMl;

  const LeaderboardEntry({
    required this.userId,
    required this.username,
    required this.displayName,
    this.xp = 0,
    this.level = 1,
    this.currentStreak = 0,
    this.weeklyMl = 0,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) => LeaderboardEntry(
        userId: json['user_id'] as String,
        username: json['username'] as String,
        displayName: json['display_name'] as String,
        xp: json['xp'] as int? ?? 0,
        level: json['level'] as int? ?? 1,
        currentStreak: json['current_streak'] as int? ?? 0,
        weeklyMl: json['weekly_ml'] as int? ?? 0,
      );

  @override
  List<Object?> get props => [userId, username, displayName, xp, level, currentStreak, weeklyMl];
}
