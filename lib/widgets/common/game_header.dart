import 'package:flutter/material.dart';
import 'package:h2ko_game/core/theme/app_theme.dart';
import 'package:h2ko_game/widgets/common/xp_bar.dart';
import 'package:h2ko_game/widgets/common/coin_counter.dart';

class GameHeader extends StatelessWidget {
  final int xp;
  final int level;
  final int coins;

  const GameHeader({super.key, required this.xp, required this.level, required this.coins});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Text('H2KO', style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w900,
                  color: AppColors.primary, letterSpacing: 2,
                )),
                const Spacer(),
                CoinCounter(coins: coins),
              ],
            ),
            const SizedBox(height: 8),
            XpBar(xp: xp, level: level),
          ],
        ),
      ),
    );
  }
}
