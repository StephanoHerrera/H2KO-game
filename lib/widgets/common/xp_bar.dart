import 'package:flutter/material.dart';
import 'package:h2ko_game/core/constants/game_constants.dart';
import 'package:h2ko_game/core/theme/app_theme.dart';

class XpBar extends StatelessWidget {
  final int xp;
  final int level;

  const XpBar({super.key, required this.xp, required this.level});

  @override
  Widget build(BuildContext context) {
    final currentLevelXp = GameConstants.xpForLevel(level);
    final nextLevelXp = GameConstants.xpForLevel(level + 1);
    final progress = (xp - currentLevelXp) / (nextLevelXp - currentLevelXp);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.xpBar,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Nv $level',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: SizedBox(
                  height: 12,
                  child: LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    backgroundColor: AppColors.xpBar.withValues(alpha: 0.15),
                    valueColor: const AlwaysStoppedAnimation(AppColors.xpBar),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$xp / $nextLevelXp',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
            ),
          ],
        ),
      ],
    );
  }
}
