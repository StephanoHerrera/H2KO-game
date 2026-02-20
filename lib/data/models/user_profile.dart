import 'package:equatable/equatable.dart';

class UserProfile extends Equatable {
  final String id;
  final String username;
  final String displayName;
  final String? avatarUrl;
  final int dailyGoalMl;
  final DateTime createdAt;

  const UserProfile({
    required this.id,
    required this.username,
    required this.displayName,
    this.avatarUrl,
    this.dailyGoalMl = 2000,
    required this.createdAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: json['id'] as String,
        username: json['username'] as String,
        displayName: json['display_name'] as String,
        avatarUrl: json['avatar_url'] as String?,
        dailyGoalMl: json['daily_goal_ml'] as int? ?? 2000,
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'display_name': displayName,
        'avatar_url': avatarUrl,
        'daily_goal_ml': dailyGoalMl,
      };

  UserProfile copyWith({
    String? username,
    String? displayName,
    String? avatarUrl,
    int? dailyGoalMl,
  }) =>
      UserProfile(
        id: id,
        username: username ?? this.username,
        displayName: displayName ?? this.displayName,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        dailyGoalMl: dailyGoalMl ?? this.dailyGoalMl,
        createdAt: createdAt,
      );

  @override
  List<Object?> get props =>
      [id, username, displayName, avatarUrl, dailyGoalMl, createdAt];
}
