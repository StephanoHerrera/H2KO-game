import 'package:flutter/material.dart';
import 'package:h2ko_game/core/theme/app_theme.dart';
import 'package:h2ko_game/data/models/achievement.dart';

class AchievementsScreen extends StatelessWidget {
  final List<AchievementDefinition> allAchievements;
  final Set<String> unlockedIds;

  const AchievementsScreen({super.key, required this.allAchievements, required this.unlockedIds});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(title: const Text('Logros')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3, mainAxisSpacing: 12, crossAxisSpacing: 12,
        ),
        itemCount: allAchievements.length,
        itemBuilder: (context, index) {
          final a = allAchievements[index];
          final unlocked = unlockedIds.contains(a.id);
          return Container(
            decoration: BoxDecoration(
              color: unlocked ? AppColors.primary.withValues(alpha: 0.15) : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(16),
              border: unlocked ? Border.all(color: AppColors.primary.withValues(alpha: 0.5)) : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  unlocked ? Icons.emoji_events : Icons.lock,
                  color: unlocked ? AppColors.accent : AppColors.textSecondary.withValues(alpha: 0.3),
                  size: 32,
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    a.name,
                    style: TextStyle(
                      fontSize: 10,
                      color: unlocked ? AppColors.textPrimary : AppColors.textSecondary.withValues(alpha: 0.5),
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
