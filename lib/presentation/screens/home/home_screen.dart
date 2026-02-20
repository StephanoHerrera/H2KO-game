import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:h2ko_game/core/theme/app_theme.dart';
import 'package:h2ko_game/core/constants/game_constants.dart';
import 'package:h2ko_game/presentation/blocs/game/game_bloc.dart';
import 'package:h2ko_game/presentation/blocs/mascot/mascot_bloc.dart';
import 'package:h2ko_game/presentation/screens/missions/missions_screen.dart';
import 'package:h2ko_game/presentation/screens/leaderboard/leaderboard_screen.dart';
import 'package:h2ko_game/presentation/screens/shop/shop_screen.dart';
import 'package:h2ko_game/presentation/screens/profile/profile_screen.dart';
import 'package:h2ko_game/widgets/common/game_header.dart';
import 'package:h2ko_game/widgets/mascot/mascot_widget.dart';
import 'package:h2ko_game/data/models/mascot_visual_state.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          _GameTab(),
          MissionsScreen(),
          LeaderboardScreen(),
          ShopScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.water_drop), label: 'H2KO'),
          BottomNavigationBarItem(icon: Icon(Icons.task_alt), label: 'Misiones'),
          BottomNavigationBarItem(icon: Icon(Icons.leaderboard), label: 'Ranking'),
          BottomNavigationBarItem(icon: Icon(Icons.store), label: 'Tienda'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}

class _GameTab extends StatelessWidget {
  const _GameTab();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GameBloc, GameBlocState>(
      listener: (context, state) {
        if (state is GameReady) {
          context.read<MascotBloc>().add(MascotRefreshRequested(
            todayTotal: state.todayTotal,
            dailyGoalMl: state.dailyGoalMl,
            gameState: state.gameState,
            unlockedAchievementIds: state.unlockedAchievementIds,
          ));
          if (state.justLeveledUp) {
            _showLevelUpDialog(context, state.gameState.level);
          }
        }
      },
      builder: (context, gameState) {
        if (gameState is! GameReady) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        }

        final gs = gameState.gameState;
        return Column(
          children: [
            GameHeader(xp: gs.xp, level: gs.level, coins: gs.coins),
            Expanded(
              child: BlocBuilder<MascotBloc, MascotBlocState>(
                builder: (context, mascotState) {
                  final vs = mascotState is MascotReady
                      ? mascotState.visualState
                      : const MascotVisualState();
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: MascotWidget(visualState: vs, gameState: gs),
                  );
                },
              ),
            ),
            _IntakeButtons(
              todayTotal: gameState.todayTotal,
              onIntake: (amount) {
                HapticFeedback.mediumImpact();
                context.read<GameBloc>().add(GameIntakeRecorded(amount));
              },
            ),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  void _showLevelUpDialog(BuildContext context, int newLevel) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Subiste de nivel!', textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Nivel $newLevel', style: const TextStyle(
              fontSize: 48, fontWeight: FontWeight.w900, color: AppColors.xpBar)),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.monetization_on, color: AppColors.coinGold, size: 20),
              const SizedBox(width: 4),
              Text('+${GameConstants.coinsLevelUp}',
                  style: const TextStyle(color: AppColors.coinGold, fontWeight: FontWeight.bold)),
            ]),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Genial!', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }
}

class _IntakeButtons extends StatelessWidget {
  final int todayTotal;
  final ValueChanged<int> onIntake;

  const _IntakeButtons({required this.todayTotal, required this.onIntake});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: GameConstants.quickAmounts.map((amount) {
          final label = amount >= 1000 ? '${amount ~/ 1000}L' : '${amount}ml';
          final disabled = todayTotal + amount > GameConstants.maxDailyMl;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ElevatedButton(
                onPressed: disabled ? null : () => onIntake(amount),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary.withValues(alpha: disabled ? 0.3 : 1.0),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.water_drop, size: 28),
                    const SizedBox(height: 4),
                    Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
