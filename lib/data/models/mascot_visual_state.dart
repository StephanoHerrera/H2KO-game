import 'package:equatable/equatable.dart';

enum MascotMood { happy, neutral, worried, sad, celebrating, sleeping }

class MascotVisualState extends Equatable {
  final int hydrationPercent;
  final MascotMood mood;
  final List<String> activePowerUps;
  final int powerLevel;
  final String skinId;
  final String? hatId;
  final String? bgId;
  final String? effectId;

  const MascotVisualState({
    this.hydrationPercent = 0,
    this.mood = MascotMood.neutral,
    this.activePowerUps = const [],
    this.powerLevel = 1,
    this.skinId = 'default_blue',
    this.hatId,
    this.bgId,
    this.effectId,
  });

  MascotVisualState copyWith({
    int? hydrationPercent,
    MascotMood? mood,
    List<String>? activePowerUps,
    int? powerLevel,
    String? skinId,
    String? hatId,
    String? bgId,
    String? effectId,
  }) =>
      MascotVisualState(
        hydrationPercent: hydrationPercent ?? this.hydrationPercent,
        mood: mood ?? this.mood,
        activePowerUps: activePowerUps ?? this.activePowerUps,
        powerLevel: powerLevel ?? this.powerLevel,
        skinId: skinId ?? this.skinId,
        hatId: hatId ?? this.hatId,
        bgId: bgId ?? this.bgId,
        effectId: effectId ?? this.effectId,
      );

  @override
  List<Object?> get props => [
        hydrationPercent, mood, activePowerUps, powerLevel,
        skinId, hatId, bgId, effectId,
      ];
}
