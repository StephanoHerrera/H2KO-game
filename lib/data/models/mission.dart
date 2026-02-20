import 'package:equatable/equatable.dart';

class Mission extends Equatable {
  final String id;
  final String title;
  final String description;
  final String type;
  final String targetType;
  final int targetValue;
  final int xpReward;
  final int coinReward;

  const Mission({
    required this.id,
    required this.title,
    required this.description,
    this.type = 'daily',
    required this.targetType,
    required this.targetValue,
    this.xpReward = 25,
    this.coinReward = 10,
  });

  factory Mission.fromJson(Map<String, dynamic> json) => Mission(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        type: json['type'] as String? ?? 'daily',
        targetType: json['target_type'] as String,
        targetValue: json['target_value'] as int,
        xpReward: json['xp_reward'] as int? ?? 25,
        coinReward: json['coin_reward'] as int? ?? 10,
      );

  @override
  List<Object?> get props =>
      [id, title, description, type, targetType, targetValue, xpReward, coinReward];
}

class UserMission extends Equatable {
  final String id;
  final String userId;
  final String missionId;
  final int progress;
  final bool completed;
  final bool xpClaimed;
  final DateTime assignedDate;
  final Mission? mission;

  const UserMission({
    required this.id,
    required this.userId,
    required this.missionId,
    this.progress = 0,
    this.completed = false,
    this.xpClaimed = false,
    required this.assignedDate,
    this.mission,
  });

  factory UserMission.fromJson(Map<String, dynamic> json) {
    final missionData = json['missions'] ?? json['mission'];
    return UserMission(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      missionId: json['mission_id'] as String,
      progress: json['progress'] as int? ?? 0,
      completed: json['completed'] as bool? ?? false,
      xpClaimed: json['xp_claimed'] as bool? ?? false,
      assignedDate: DateTime.parse(json['assigned_date'] as String),
      mission: missionData != null ? Mission.fromJson(missionData as Map<String, dynamic>) : null,
    );
  }

  Map<String, dynamic> toUpdateJson() => {
        'progress': progress,
        'completed': completed,
        'xp_claimed': xpClaimed,
      };

  UserMission copyWith({
    int? progress,
    bool? completed,
    bool? xpClaimed,
  }) =>
      UserMission(
        id: id,
        userId: userId,
        missionId: missionId,
        progress: progress ?? this.progress,
        completed: completed ?? this.completed,
        xpClaimed: xpClaimed ?? this.xpClaimed,
        assignedDate: assignedDate,
        mission: mission,
      );

  @override
  List<Object?> get props =>
      [id, userId, missionId, progress, completed, xpClaimed, assignedDate];
}
