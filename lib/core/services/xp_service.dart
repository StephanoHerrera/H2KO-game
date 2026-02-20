import 'package:h2ko_game/core/constants/game_constants.dart';
import 'package:h2ko_game/data/models/game_state.dart';

class XpService {
  XpService._();

  static GameState awardIntakeXp(GameState state) {
    final multiplier = GameConstants.streakMultiplier(state.currentStreak);
    final xpGain = (GameConstants.xpPerIntake * multiplier).round();
    return state.copyWith(xp: state.xp + xpGain);
  }

  static GameState awardDailyGoalXp(GameState state) {
    final multiplier = GameConstants.streakMultiplier(state.currentStreak);
    final xpGain = (GameConstants.xpDailyGoalComplete * multiplier).round();
    return state.copyWith(
      xp: state.xp + xpGain,
      coins: state.coins + GameConstants.coinsDailyGoal,
    );
  }

  static GameState awardMissionXp(GameState state, {required int xpReward, required int coinReward}) {
    return state.copyWith(
      xp: state.xp + xpReward,
      coins: state.coins + coinReward,
    );
  }

  static GameState awardAchievementXp(GameState state, {required int xpReward, required int coinReward}) {
    return state.copyWith(
      xp: state.xp + xpReward,
      coins: state.coins + coinReward,
    );
  }

  static GameState checkLevelUp(GameState state) {
    final newLevel = GameConstants.levelForXp(state.xp);
    if (newLevel <= state.level) return state;
    final levelsGained = newLevel - state.level;
    return state.copyWith(
      level: newLevel,
      coins: state.coins + (GameConstants.coinsLevelUp * levelsGained),
    );
  }
}
