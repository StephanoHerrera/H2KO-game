import 'package:equatable/equatable.dart';

class AchievementDefinition extends Equatable {
  final String id;
  final String name;
  final String description;
  final String icon;
  final int xpReward;
  final int coinReward;

  const AchievementDefinition({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    this.xpReward = 100,
    this.coinReward = 20,
  });

  factory AchievementDefinition.fromJson(Map<String, dynamic> json) =>
      AchievementDefinition(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String,
        icon: json['icon'] as String,
        xpReward: json['xp_reward'] as int? ?? 100,
        coinReward: json['coin_reward'] as int? ?? 20,
      );

  @override
  List<Object?> get props => [id, name, description, icon, xpReward, coinReward];
}

class UserAchievement extends Equatable {
  final String userId;
  final String achievementId;
  final DateTime unlockedAt;
  final AchievementDefinition? definition;

  const UserAchievement({
    required this.userId,
    required this.achievementId,
    required this.unlockedAt,
    this.definition,
  });

  factory UserAchievement.fromJson(Map<String, dynamic> json) {
    final defData = json['achievements'];
    return UserAchievement(
      userId: json['user_id'] as String,
      achievementId: json['achievement_id'] as String,
      unlockedAt: DateTime.parse(json['unlocked_at'] as String),
      definition: defData != null
          ? AchievementDefinition.fromJson(defData as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'achievement_id': achievementId,
      };

  @override
  List<Object?> get props => [userId, achievementId, unlockedAt];
}
