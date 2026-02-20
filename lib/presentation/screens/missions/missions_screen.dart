import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:h2ko_game/core/theme/app_theme.dart';
import 'package:h2ko_game/presentation/blocs/mission/mission_bloc.dart';
import 'package:h2ko_game/data/models/mission.dart';

class MissionsScreen extends StatelessWidget {
  const MissionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Text('Misiones del dia', style: TextStyle(
              fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary,
            )),
          ),
          Expanded(
            child: BlocBuilder<MissionBloc, MissionBlocState>(
              builder: (context, state) {
                if (state is MissionLoading) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.primary));
                }
                if (state is! MissionReady || state.missions.isEmpty) {
                  return const Center(child: Text('No hay misiones disponibles',
                      style: TextStyle(color: AppColors.textSecondary)));
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: state.missions.length,
                  itemBuilder: (context, index) => _MissionCard(mission: state.missions[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MissionCard extends StatelessWidget {
  final UserMission mission;
  const _MissionCard({required this.mission});

  @override
  Widget build(BuildContext context) {
    final m = mission.mission;
    final progress = m != null ? (mission.progress / m.targetValue).clamp(0.0, 1.0) : 0.0;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  mission.completed ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: mission.completed ? AppColors.success : AppColors.textSecondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    m?.title ?? 'Mision',
                    style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600,
                      color: mission.completed ? AppColors.textSecondary : AppColors.textPrimary,
                      decoration: mission.completed ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
                if (mission.completed && !mission.xpClaimed)
                  TextButton(
                    onPressed: () => context.read<MissionBloc>().add(MissionClaimReward(mission.id)),
                    child: const Text('Reclamar', style: TextStyle(color: AppColors.accent)),
                  ),
              ],
            ),
            if (m != null) ...[
              const SizedBox(height: 4),
              Text(m.description, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: AppColors.surfaceLight,
                  valueColor: AlwaysStoppedAnimation(mission.completed ? AppColors.success : AppColors.primary),
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text('${mission.progress}/${m.targetValue}',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  const Spacer(),
                  const Icon(Icons.star, color: AppColors.xpBar, size: 14),
                  Text(' +${m.xpReward}', style: const TextStyle(color: AppColors.xpBar, fontSize: 12)),
                  const SizedBox(width: 8),
                  const Icon(Icons.monetization_on, color: AppColors.coinGold, size: 14),
                  Text(' +${m.coinReward}', style: const TextStyle(color: AppColors.coinGold, fontSize: 12)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
