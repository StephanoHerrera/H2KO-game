class GameConstants {
  GameConstants._();

  // XP rewards
  static const int xpPerIntake = 10;
  static const int xpDailyGoalComplete = 50;
  static const int xpMissionComplete = 25;
  static const int xpAchievementUnlock = 100;

  // XP streak multiplier: xp * (1 + streak/10), capped at x3
  static double streakMultiplier(int streak) {
    return (1.0 + streak / 10.0).clamp(1.0, 3.0);
  }

  // Level curve: level N requires N^2 * 100 total XP
  static int xpForLevel(int level) => level * level * 100;

  static int levelForXp(int xp) {
    int level = 1;
    while (xpForLevel(level + 1) <= xp) {
      level++;
    }
    return level;
  }

  // Coin rewards
  static const int coinsDailyGoal = 5;
  static const int coinsMissionComplete = 10;
  static const int coinsLevelUp = 50;
  static const int coinsAchievement = 20;

  // Water amounts
  static const List<int> quickAmounts = [355, 500, 1000];
  static const int maxDailyMl = 4000;

  // Streak
  static const int maxFreezes = 2;
  static const int freezeInterval = 7;

  // Missions
  static const int dailyMissionCount = 3;
}
