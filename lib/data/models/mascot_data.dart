import 'package:equatable/equatable.dart';

class MascotData extends Equatable {
  final String userId;
  final String skinId;
  final String? hatId;
  final String? bgId;
  final String? effectId;

  const MascotData({
    required this.userId,
    this.skinId = 'default_blue',
    this.hatId,
    this.bgId,
    this.effectId,
  });

  factory MascotData.fromJson(Map<String, dynamic> json) => MascotData(
        userId: json['user_id'] as String,
        skinId: json['skin_id'] as String? ?? 'default_blue',
        hatId: json['hat_id'] as String?,
        bgId: json['bg_id'] as String?,
        effectId: json['effect_id'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'skin_id': skinId,
        'hat_id': hatId,
        'bg_id': bgId,
        'effect_id': effectId,
      };

  MascotData copyWith({
    String? skinId,
    String? hatId,
    String? bgId,
    String? effectId,
  }) =>
      MascotData(
        userId: userId,
        skinId: skinId ?? this.skinId,
        hatId: hatId ?? this.hatId,
        bgId: bgId ?? this.bgId,
        effectId: effectId ?? this.effectId,
      );

  @override
  List<Object?> get props => [userId, skinId, hatId, bgId, effectId];
}
