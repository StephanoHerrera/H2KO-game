import 'package:flutter/material.dart';
import 'package:h2ko_game/core/theme/app_theme.dart';

class CoinCounter extends StatelessWidget {
  final int coins;
  const CoinCounter({super.key, required this.coins});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.coinGold.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.monetization_on, color: AppColors.coinGold, size: 18),
          const SizedBox(width: 4),
          Text(
            '$coins',
            style: const TextStyle(color: AppColors.coinGold, fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
