import 'package:equatable/equatable.dart';
import 'package:h2ko_game/data/models/user_profile.dart';

class Friendship extends Equatable {
  final String id;
  final String userId;
  final String friendId;
  final String status;
  final DateTime createdAt;
  final UserProfile? friend;

  const Friendship({
    required this.id,
    required this.userId,
    required this.friendId,
    this.status = 'pending',
    required this.createdAt,
    this.friend,
  });

  factory Friendship.fromJson(Map<String, dynamic> json, {String? currentUserId}) {
    UserProfile? friend;
    final profilesData = json['profiles'];
    if (profilesData != null && profilesData is Map<String, dynamic>) {
      friend = UserProfile.fromJson(profilesData);
    }

    return Friendship(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      friendId: json['friend_id'] as String,
      status: json['status'] as String? ?? 'pending',
      createdAt: DateTime.parse(json['created_at'] as String),
      friend: friend,
    );
  }

  bool get isAccepted => status == 'accepted';

  @override
  List<Object?> get props => [id, userId, friendId, status, createdAt];
}
