import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:h2ko_game/core/theme/app_theme.dart';
import 'package:h2ko_game/presentation/blocs/leaderboard/leaderboard_bloc.dart';
import 'package:h2ko_game/data/models/leaderboard_entry.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Text('Ranking semanal', style: TextStyle(
              fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary,
            )),
          ),
          Expanded(
            child: BlocBuilder<LeaderboardBloc, LeaderboardBlocState>(
              builder: (context, state) {
                if (state is LeaderboardLoading) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.primary));
                }
                if (state is! LeaderboardReady || state.entries.isEmpty) {
                  return const Center(child: Text('Agrega amigos para ver el ranking',
                      style: TextStyle(color: AppColors.textSecondary)));
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: state.entries.length,
                  itemBuilder: (context, index) {
                    final entry = state.entries[index];
                    return _LeaderboardTile(entry: entry, rank: index + 1);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaderboardTile extends StatelessWidget {
  final LeaderboardEntry entry;
  final int rank;
  const _LeaderboardTile({required this.entry, required this.rank});

  Color get _rankColor {
    switch (rank) {
      case 1: return AppColors.coinGold;
      case 2: return const Color(0xFFB0BEC5);
      case 3: return const Color(0xFFFF8A65);
      default: return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: _rankColor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Center(child: Text('#$rank', style: TextStyle(
                color: _rankColor, fontWeight: FontWeight.bold, fontSize: 14,
              ))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.displayName, style: const TextStyle(
                    fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  Text('@${entry.username}', style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${(entry.weeklyMl / 1000).toStringAsFixed(1)}L',
                    style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 16)),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.local_fire_department, color: Colors.orange, size: 14),
                  Text('${entry.currentStreak}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  const SizedBox(width: 6),
                  Text('Nv${entry.level}', style: const TextStyle(color: AppColors.xpBar, fontSize: 12)),
                ]),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
